extends Control

signal chosen(index)
const Powers = preload("res://powers.gd")
const CENTER = Vector2(270,414)
const GOLD = Color("ffda83")
var tabs = []
var category
var points = PackedVector2Array()
var buttons = []
var confirm = Button.new()
var detail: Label
var book
var hero_level
var selected = -1
var elapsed = 0.0

func caption(title, y, pixels, tint):
	var label = Label.new()
	label.position = Vector2(0,y)
	label.size.x = 540
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = title
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	add_child(label)
	return label

func style(tint, active):
	var box = StyleBoxFlat.new()
	box.bg_color = Color("101931").lerp(tint,0.26 if active else 0.04)
	box.set_corner_radius_all(18)
	box.border_color = tint
	box.set_border_width_all(3 if active else 1)
	return box

func setup(powers, level, speed, rate):
	book = powers
	hero_level = level
	size = Vector2(540,960)
	caption("HERÓI   •   NV. %d" % level,48,34,GOLD)
	caption("Dano %d  •  %.2f m/s  •  %.2f tiros/s" % [powers.base(level),speed,rate],103,19,Color.WHITE)
	category = caption("Escolas",396,20,GOLD)
	for i in 5:
		points.append(CENTER + Vector2.UP.rotated(i*TAU/5)*190)
	detail = caption("Toque em uma runa para ver o efeito",642,16,Color.WHITE)
	confirm.position = Vector2(70,755)
	confirm.size = Vector2(400,72)
	confirm.add_theme_font_size_override("font_size",21)
	confirm.text = "Confirmar escolha"
	confirm.disabled = true
	confirm.pressed.connect(commit)
	add_child(confirm)

	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.position.x = 18
	detail.size.x = 504
	for i in 10:
		var tab = Button.new()
		tab.text = book.spells.PAGES[i]
		tab.position = Vector2(8+i%5*105,846+floori(i/5.0)*54)
		tab.size = Vector2(102,50)
		tab.add_theme_font_size_override("font_size",14)
		tab.pressed.connect(show_page.bind(i))
		tabs.append(tab)
		add_child(tab)
	show_page(0)

func show_page(page):
	for i in tabs.size():
		tabs[i].add_theme_stylebox_override("normal",style(GOLD if i==page else Color("55688b"),i==page))
	for button in buttons:
		remove_child(button)
		button.queue_free()
	buttons.clear()
	selected = -1
	confirm.disabled = true
	confirm.text = "Confirmar escolha"
	detail.text = "Escolha uma habilidade ou troque de categoria abaixo."
	detail.add_theme_color_override("font_color",Color.WHITE)
	var spells = book.spells
	category.text = spells.PAGES[page]
	var choices = range(spells.START[page],spells.START[page+1])
	if page==2:
		choices.push_front(0)
	for index in choices:
		var btn = Button.new()
		var school = index if index<6 else spells.card(index)[1]
		var tint = Color(Powers.COLORS[school])
		if index>=6:
			btn.disabled = spells.learned.has(index)
			btn.text = spells.card(index)[0]+"\n"+("Aprendida" if btn.disabled else "Aprender")
		else:
			btn.disabled = book.ranks[index]>=5
			if btn.disabled:
				btn.text = Powers.NAMES[index]+"\nGrau máximo"
			else:
				btn.text = "%s\n%s\nGrau %d → %d" % [Powers.NAMES[index],Powers.ROLES[index],book.ranks[index],book.ranks[index]+1]
		btn.add_theme_font_size_override("font_size",14)
		btn.add_theme_color_override("font_color",tint)
		btn.add_theme_stylebox_override("normal",style(tint,false))
		for state in ["pressed","hover","hover_pressed"]:
			btn.add_theme_stylebox_override(state,style(tint,true))
		btn.set_meta("school",school)
		btn.toggle_mode = true
		btn.size = Vector2(142,86)
		btn.position = points[buttons.size()] - btn.size/2
		btn.pressed.connect(select.bind(index,btn))
		buttons.append(btn)
		add_child(btn)

func select(index, btn):
	for other in buttons:
		other.set_pressed_no_signal(other==btn)
	selected = index
	var tint = Color(Powers.COLORS[btn.get_meta("school")])
	var title
	if index<6:
		title = Powers.NAMES[index]
		detail.text = book.describe(index,hero_level)
	else:
		var card = book.spells.card(index)
		title = card[0]
		detail.text = title+"\n"+card[2]
		if index>=35:
			detail.text += "\nColete o losango na arena. Recarga de 10 s."
	detail.add_theme_color_override("font_color",tint)
	confirm.add_theme_stylebox_override("normal",style(tint,true))
	confirm.disabled = false
	confirm.text = "Escolher " + title

func commit():
	if selected >= 0 and not confirm.disabled:
		confirm.disabled = true
		chosen.emit(selected)

func _process(dt):
	elapsed += dt
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("050c20e6"))
	var pulse = 0.5+0.5*sin(elapsed*3)
	draw_circle(CENTER,190,Color("18335390"))
	draw_arc(CENTER,88+pulse*4,0,TAU,80,Color(GOLD,0.55),2,true)
	for i in 5:
		draw_line(points[i],points[(i+1)%5],Color(GOLD,0.85),3,true)
		draw_line(points[i],points[(i+2)%5],Color(GOLD,0.2),1.5,true)
	for i in 30:
		var ray = Vector2.UP.rotated(i*TAU/30+elapsed*0.13)
		draw_line(CENTER+ray*98,CENTER+ray*(109 if i%5==0 else 102),GOLD,2,true)
	for i in 5:
		if i>=buttons.size():
			draw_circle(points[i],18,Color("192443"))
			draw_arc(points[i],18,0,TAU,30,Color(GOLD,0.6),2,true)
			continue
		var school = buttons[i].get_meta("school")
		var tint = Color(Powers.COLORS[school])
		var point = points[i]+Vector2.UP*65
		if i==0:
			point = points[i]+Vector2.DOWN*64
		if buttons[i].button_pressed:
			draw_circle(point,18+pulse*3,Color(tint,0.35))
		draw_circle(point,16,Color("0b162e"))
		draw_arc(point,16,0,TAU,32,tint,1.5,true)
		match school:
			0:
				draw_line(point+Vector2(-7,7),point+Vector2(7,-7),tint,2,true)
				draw_polyline(PackedVector2Array([point+Vector2(-2,-7),point+Vector2(7,-7),point+Vector2(7,2)]),tint,2,true)
			1:
				for j in 6:
					draw_line(point,point+Vector2.UP.rotated(TAU*j/6)*10,tint,2,true)
			2:
				draw_colored_polygon(PackedVector2Array([point+Vector2(0,-11),point+Vector2(7,4),point+Vector2(0,10),point+Vector2(-7,4)]),tint)
			3:
				draw_circle(point,9,tint)
				draw_circle(point+Vector2(4,-3),8,Color("0b162e"))
			4:
				draw_polyline(PackedVector2Array([point+Vector2(5,-11),point+Vector2(-5,1),point+Vector2(5,-1),point+Vector2(-5,11)]),tint,2.5,true)
			5:
				for j in 3:
					draw_arc(point+Vector2.UP.rotated(TAU*j/3)*6,3.8,0,TAU,16,tint,2,true)
