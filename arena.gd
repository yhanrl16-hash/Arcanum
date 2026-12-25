extends Node3D

const Art = preload("res://art.gd")
const Powers = preload("res://powers.gd")
var powers = Powers.new()
var effects = preload("res://effects.gd").new()
var Wheel = preload("res://wheel.gd")
var wheel
var velocity = Vector3.ZERO
var facing = Vector3.FORWARD
var step_phase = 0.0
var rise_time = 0.0
var hero
var foes = []
var arrows = []
var health = 100
var kills = 0
var xp = 0
var level = 1
var delay = 0.0
var spawn = 0.0
var immunity = 0.0
var mode = "intro"
var color = "ffda83"
var ui = CanvasLayer.new()
var status = Label.new()
var life_bar = ProgressBar.new()
var xp_bar = ProgressBar.new()
var pause_button = Button.new()

func add_meter(meter, y, maximum, tint):
	ui.add_child(meter)
	meter.position = Vector2(34,y)
	meter.size = Vector2(472,10)
	meter.max_value = maximum
	meter.show_percentage = false
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill = StyleBoxFlat.new()
	fill.bg_color = Color(tint)
	fill.set_corner_radius_all(5)
	meter.add_theme_stylebox_override("fill",fill)

func pause_round():
	if mode == "play":
		stop("pause")
		heading("Pausa")
		card("Continuar","ffda83",resume)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_round()

var menu = VBoxContainer.new()
var stick = Control.new()
var drag = Vector2.ZERO
var finger = -1

func _ready():
	Art.build(self)
	hero = Art.actor(self,true)
	add_child(ui)
	ui.add_child(effects)
	ui.add_child(status)
	status.position = Vector2(0,24)
	status.size = Vector2(540,80)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",20)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_meter(life_bar,87,100,"45dbac")
	add_meter(xp_bar,103,4,"f1be6c")
	ui.add_child(pause_button)
	pause_button.text = "Pausa"
	pause_button.position = Vector2(410,877)
	pause_button.size = Vector2(106,56)
	pause_button.pressed.connect(pause_round)
	pause_button.hide()
	ui.add_child(stick)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.draw.connect(func():
		stick.draw_circle(Vector2.ZERO,60,Color("ffffff44"))
		stick.draw_circle(drag*55,23,Color("eaffff")))
	stick.hide()
	ui.add_child(menu)
	menu.position = Vector2(30,285)
	menu.size.x = 480
	menu.add_theme_constant_override("separation",14)
	heading("A R C A N U M")
	card("Santuário das Seis Runas\nToque para iniciar • Arraste para mover
Solte para atacar\nDerrote 30 guardiões","ffda83",resume)
	refresh()

func heading(title):
	var label = Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",30)
	menu.add_child(label)

func card(title,tint,action):
	var button = Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(480,96)
	button.add_theme_font_size_override("font_size",19)
	button.add_theme_color_override("font_color",Color(tint))
	var style = StyleBoxFlat.new()
	style.bg_color = Color("10182e")
	style.border_color = Color(tint)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal",style)
	button.pressed.connect(action)
	menu.add_child(button)

func resume():
	for item in menu.get_children():
		menu.remove_child(item)
		item.queue_free()
	mode = "play"
	pause_button.show()

func stop(next):
	mode = next
	pause_button.visible = next == "play"
	finger = -1
	stick.hide()
	drag = Vector2.ZERO

func _unhandled_input(event):
	if mode != "play":
		return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == 1):
		var id = event.index if event is InputEventScreenTouch else 100
		if event.pressed and finger == -1:
			finger = id
			stick.position = event.position
			stick.show()
			stick.queue_redraw()
		elif not event.pressed and finger == id:
			stop("play")
	if (event is InputEventScreenDrag and finger == event.index) or (event is InputEventMouseMotion and finger == 100):
		drag = ((event.position-stick.position)/55).limit_length()
		stick.queue_redraw()

func summon():
	var body = Art.actor(self,false)
	for i in 10:
		body.position = Vector3(randf_range(-6,6),0,12*[-1,1].pick_random())
		if body.position.distance_to(hero.position)>6:
			break
	foes.append({"body":body,"hp":22.0+level*3,"ice":0.0,"poison":0.0,"speed":0.0})

func shoot():
	var target = null
	var best = INF
	for foe in foes:
		var distance = hero.position.distance_to(foe.body.position)
		if distance < best:
			best = distance
			target = foe
	if target == null:
		return
	if best > 0.01:
		facing = target.body.position - hero.position
	var bolt = Art.piece(self,hero.position+Vector3.UP,Vector3(0.15,0.15,0.86),color)
	arrows.append({"body":bolt,"target":target})
	delay = 1.0/attack_rate()

func resolve_arrows(dt):
	for arrow in arrows.duplicate():
		var target = arrow.target
		var bolt = arrow.body
		if target.hp > 0:
			var end = target.body.position+Vector3.UP
			if bolt.position.distance_to(end)>0.4:
				bolt.look_at(end)
				bolt.position = bolt.position.move_toward(end,25*dt)
				continue
			health = mini(100,health+powers.hit(target,foes))
			effects.impact(target.body,hero,powers.ranks,powers.chain_target)
		bolt.queue_free()
		arrows.erase(arrow)

func move_speed():
	return 4.5 + 0.5*(level-1)

func attack_rate():
	return 1.6 + 0.25*(level-1)

func turn(body, direction, dt):
	if direction.length_squared()>0.0001:
		body.rotation.y = lerp_angle(body.rotation.y,atan2(-direction.x,-direction.z),1-exp(-14*dt))

func upgrade(index):
	if mode != "choice":
		return
	wheel.hide()
	wheel.queue_free()
	wheel = null
	powers.ranks[index] += 1
	color = Powers.COLORS[index]
	resume()

func refresh():
	life_bar.value = health
	xp_bar.value = xp
	status.text = "VIDA  %d/100     •     NÍVEL  %d     •     XP  %d/4\n%d / 30   GUARDIÕES" % [health,level,xp,kills]

func check_round():
	refresh()
	if health <= 0 or kills >= 30:
		stop("end")
		heading("Derrota" if health<=0 else "Santuário livre")
		card("Jogar novamente","ffda83",func(): get_tree().reload_current_scene())
	elif xp >= 4:
		xp -= 4
		level += 1
		stop("rise")
		rise_time = 0.55
		effects.flash(6,hero.position+Vector3.UP,hero.position,0.65)
		refresh()

func _physics_process(dt):
	if mode == "rise":
		effects.advance(dt)
		rise_time -= dt
		if rise_time <= 0:
			stop("choice")
			wheel = Wheel.new()
			wheel.setup(powers, level, move_speed(), attack_rate())
			wheel.chosen.connect(upgrade)
			ui.add_child(wheel)
		return
	if mode != "play":
		return
	effects.advance(dt)
	var axis = drag if finger != -1 else Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	delay -= dt
	spawn -= dt
	immunity -= dt
	if spawn <= 0 and kills+foes.size()<30:
		summon()
		spawn = maxf(0.38,2.02-level*0.28)
	var moving = axis.length()>0.09
	var desired = Vector3(axis.x,0,axis.y)*move_speed() if moving else Vector3.ZERO
	velocity = velocity.move_toward(desired,move_speed()*dt*(7 if moving else 12))
	hero.position = (hero.position+velocity*dt).clamp(Vector3(-6,0,-12),Vector3(6,0,12))
	step_phase += velocity.length()*dt*2.2
	hero.position.y = (1-cos(step_phase))*0.05*velocity.length()/move_speed()
	if moving:
		facing = desired
	elif delay <= 0:
		shoot()
	turn(hero,facing,dt)
	resolve_arrows(dt)
	for foe in foes.duplicate():
		powers.tick(foe,dt)
		var body = foe.body
		if foe.hp <= 0:
			body.queue_free()
			foes.erase(foe)
			kills += 1
			xp += 1
			continue
		var goal = Vector3(hero.position.x,0,hero.position.z)
		if body.position.distance_to(goal)>0.85:
			turn(body,goal-body.position,dt)
			var pace = (1.5+level*0.29)*(0.35 if foe.ice>0 else 1.0)
			foe.speed = move_toward(foe.speed,pace,dt*16)
			body.position = body.position.move_toward(goal,dt*foe.speed)
		elif immunity<=0:
			health = maxi(0,health-10)
			immunity = 0.7
	hero.visible = immunity<=0 or int(immunity*12)%2==0
	check_round()
