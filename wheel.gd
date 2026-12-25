extends Control

signal chosen(index)
const Powers = preload("res://powers.gd")
const CENTER = Vector2(270,414)
const GOLD = Color("ffda83")
var points = PackedVector2Array()
var buttons = []
var confirm = Button.new()
var detail: Label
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
	size = Vector2(540,960)
	caption("N Í V E L   %d" % level,48,34,GOLD)
	caption("Movimento %.1f u/s   •   %.2f disparos/s" % [speed,rate],103,19,Color.WHITE)
	caption("Escolha uma\nmagia",378,24,GOLD)
	for i in 5:
		points.append(CENTER + Vector2.UP.rotated(i*TAU/5)*190)
	for index in powers.options():
		var btn = Button.new()
		var tint = Color(Powers.COLORS[index])
		btn.text = "%s\nNv. %d → %d" % [Powers.NAMES[index],powers.ranks[index],powers.ranks[index]+1]
		btn.add_theme_font_size_override("font_size",16)
		btn.add_theme_color_override("font_color",tint)
		btn.add_theme_stylebox_override("normal",style(tint,false))
		for state in ["pressed","hover","hover_pressed"]:
			btn.add_theme_stylebox_override(state,style(tint,true))
		btn.toggle_mode = true
		btn.size = Vector2(142,86)
		btn.position = points[buttons.size()] - btn.size/2
		btn.pressed.connect(select.bind(index,btn))
		buttons.append(btn)
		add_child(btn)
	detail = caption("Toque em uma runa para ver o efeito",682,19,Color.WHITE)
	confirm.position = Vector2(70,767)
	confirm.size = Vector2(400,78)
	confirm.add_theme_font_size_override("font_size",21)
	confirm.text = "Confirmar escolha"
	confirm.disabled = true
	confirm.pressed.connect(commit)
	add_child(confirm)

func select(index, btn):
	for other in buttons:
		other.set_pressed_no_signal(other==btn)
	selected = index
	var tint = Color(Powers.COLORS[index])
	detail.text = Powers.INFO[index]
	detail.add_theme_color_override("font_color",tint)
	confirm.add_theme_stylebox_override("normal",style(tint,true))
	confirm.disabled = false
	confirm.text = "Escolher " + Powers.NAMES[index]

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
