extends Control

signal chosen(index)
const Powers = preload("res://powers.gd")
const GOLD = Color("ffda83")
var offers = []
var buttons = []
var confirm = Button.new()
var selected = -1
var sheet

func caption(parent,title,rect,pixels,tint,center=false):
	var label = Label.new()
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = title
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",tint)
	parent.add_child(label)
	return label

func style(tint,active):
	var box = StyleBoxFlat.new()
	box.bg_color = Color("101931").lerp(tint,0.18 if active else 0.035)
	box.set_corner_radius_all(18)
	box.border_color = tint if active else Color(tint,0.48)
	box.set_border_width_all(3 if active else 1)
	return box

func icon(id):
	return preload("res://skill_icons.gd").icon(sheet,id)

func setup(book,level,speed,rate):
	size = Vector2(540,960)
	sheet = preload("res://skill_icons.gd").texture()
	offers = book.options()
	caption(self,"NÍVEL %d    ✦    ARCANUM" % level,Rect2(0,43,540,35),18,GOLD,true)
	caption(self,"Escolha uma habilidade",Rect2(0,82,540,55),32,Color.WHITE,true)
	caption(self,"Dano %d   •   %.2f m/s   •   %.2f tiros/s" % [book.base(level),speed,rate],Rect2(0,138,540,34),17,Color("b3c6dd"),true)
	for id in offers:
		var btn = Button.new()
		var card = book.spells.card(id) if id>=6 else []
		var school = id if id<6 else card[1]
		var tint = Color(Powers.COLORS[school])
		var title = Powers.NAMES[id] if id<6 else card[0]
		var description = book.describe(id,level).split("\n",true,1)[1] if id<6 else card[2]
		var tag = "GRAU %d → %d" % [book.ranks[id],book.ranks[id]+1] if id<6 else ("RUNA  •  Colete o losango" if id>=35 else "NOVA HABILIDADE")
		if id>=15 and book.spells.learned.has(id):
			var rank = book.spells.learned[id]
			tag = "APRIMORAR   •   GRAU %d → %d" % [rank,rank+1]
			if id in range(30,35):
				description = "+3 de barreira máxima e atual. " + book.spells.TRAITS[school]+"."
			else:
				description = "Redução da recarga base: %d%% → %d%%." % [(rank-1)*15,rank*15]
				if id>=35:
					description += " Colete a runa para ativar."
		btn.position = Vector2(20,193+buttons.size()*190)
		btn.size = Vector2(500,176)
		btn.toggle_mode = true
		btn.add_theme_stylebox_override("normal",style(tint,false))
		for state in ["pressed","hover","hover_pressed"]:
			btn.add_theme_stylebox_override(state,style(tint,true))
		var art = TextureRect.new()
		art.texture = icon(id)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.position = Vector2(14,29)
		art.size = Vector2(118,118)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(art)
		caption(btn,tag,Rect2(149,13,338,24),14,tint)
		caption(btn,title,Rect2(149,37,338,34),22,Color.WHITE)
		caption(btn,description,Rect2(149,73,336,98),16,Color("d5e2f4"))
		btn.pressed.connect(select.bind(id,btn,title,tint,book.spells.learned.has(id) or (id<6 and book.ranks[id]>0)))
		buttons.append(btn)
		add_child(btn)
	confirm.position = Vector2(32,800)
	confirm.size = Vector2(476,80)
	confirm.add_theme_font_size_override("font_size",20)
	confirm.text = "Selecione uma das cartas"
	confirm.disabled = true
	confirm.pressed.connect(commit)
	add_child(confirm)

func select(id,btn,title,tint,upgrade):
	for other in buttons:
		other.set_pressed_no_signal(other==btn)
	selected = id
	confirm.text = ("Aprimorar " if upgrade else "Aprender ") + title
	confirm.add_theme_stylebox_override("normal",style(tint,true))
	confirm.disabled = false

func commit():
	if selected in offers and not confirm.disabled:
		confirm.disabled = true
		chosen.emit(selected)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("050c20f5"))
