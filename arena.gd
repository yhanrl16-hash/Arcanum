extends Node3D

const Map = preload("res://biome.gd")
const Flight = preload("res://flight.gd")
var flight_rng = RandomNumberGenerator.new()
const Art = preload("res://art.gd")
const Powers = preload("res://powers.gd")
var powers = Powers.new()
var spells = powers.spells
var effects = preload("res://effects.gd").new()
var Wheel = preload("res://wheel.gd")
var wheel
var velocity = Vector3.ZERO
var facing = Vector3.FORWARD
var step_phase = 0.0
var rise_time = 0.0
const Campaign = preload("res://campaign.gd")
var stage = 0
var sides = []
var exposed = 0.0
var last_cover = Vector3.ZERO
var scenery
var received = 0
var restored = 0
var hero
var model_time = 0.0
var foes = []
var arrows = []
var health = 100
var kills = 0
var xp = 0
var total_xp = 0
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
		stats()
		card("Continuar","ffda83",resume)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_round()

var menu = VBoxContainer.new()
var stick = Control.new()
var drag = Vector2.ZERO
var finger = -1

func _ready():
	build_stage()
	hero = Art.actor(self,"hero")
	effects.actors = foes
	effects.arena = self
	powers.struck.connect(effects.number)
	add_child(ui)
	ui.add_child(effects)
	var shade = ColorRect.new()
	shade.size = Vector2(540,119)
	shade.color = Color("060b1bbf")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(shade)
	ui.add_child(status)
	status.position = Vector2(0,9)
	status.size = Vector2(540,80)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",17)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_meter(life_bar,84,100,"45dbac")
	add_meter(xp_bar,103,Campaign.threshold(level),"f1be6c")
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
	card("Cinco reinos  •  130 inimigos  •  v0.9.0\nArraste para andar e solte para atacar.\nMude de posição para evitar as marcas vermelhas.\nToque para começar","ffda83",resume)
	refresh()

func heading(title):
	var label = Label.new()
	label.text = title
	label.add_theme_constant_override("outline_size",6)
	label.add_theme_color_override("font_outline_color",Color("081022"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",30)
	menu.add_child(label)

func card(title,tint,action):
	var button = Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(480,120)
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

func build_stage():
	if scenery:
		remove_child(scenery)
		scenery.queue_free()
	scenery = Node3D.new()
	add_child(scenery)
	var camera = Art.build(scenery,stage)
	camera.current = true
	if hero:
		hero.scale = Vector3.ONE*Map.scale_for(stage,"hero")
	effects.region = stage
	effects.shots.clear()

func summon():
	var index = kills - stage*Campaign.PER_STAGE + foes.size()+1
	var foe = Campaign.enemy(stage,index)
	var body = Art.actor(self,foe.kind,stage)
	if sides.is_empty():
		sides = [0,1,2,3]
		sides.shuffle()
	body.position = Map.safe_entry(stage,sides.pop_back(),hero.position)
	foe.body = body
	foes.append(foe)
	# Armored enemies mark the last observed position, even if killed mid-cast.
	if foe.kind=="tank":
		mark_ground(hero.position,1.45,1.8)

func mark_ground(point,seconds,radius):
	effects.danger.append({"point":point,"radius":radius,"duration":seconds,"time":seconds})

func check_exposure(dt):
	if hero.position.distance_to(last_cover)>1.5:
		last_cover = hero.position
		exposed = 0
	if foes.is_empty():
		return
	exposed += dt
	if exposed>=maxf(3.4,6.0-stage*0.55):
		exposed = 0
		mark_ground(hero.position,1.35-stage*0.08,1.65)


func move_shots(dt):
	for shot in effects.shots.duplicate():
		shot.pos += shot.dir*dt*shot.speed
		shot.life -= dt
		if shot.pos.distance_to(hero.position)<0.6*hero.scale.x:
			take_damage(shot.damage)
			effects.shots.erase(shot)
		elif shot.life<=0 or shot.pos.distance_to(Map.limit(stage,shot.pos))>0.7:
			effects.shots.erase(shot)

func volley(foe):
	var origin = foe.body.position
	var heading = origin.direction_to(foe.aim)
	if heading.is_zero_approx():
		heading = Vector3.FORWARD
	for angle in Campaign.spread(foe.kind,stage):
		effects.shots.append({"pos":origin,"dir":heading.rotated(Vector3.UP,angle),
			"damage":foe.attack,"speed":6.8+stage*0.65,"life":3.5})

# Lock the destination before warning the player. No homing after the warning.
func special_attack(foe,goal,dt):
	if foe.kind not in ["archer","charger"]:
		return false
	var body = foe.body
	var distance = body.position.distance_to(goal)
	var archer = foe.kind=="archer"
	if foe.dash:
		var speed = (12.0+stage) * (1.0 if foe.ice<=0 else 0.5)
		body.position = body.position.move_toward(foe.aim,speed*dt)
		if body.position.distance_to(goal)<0.53*(body.scale.x+hero.scale.x):
			take_damage(foe.attack+4)
		if body.position.is_equal_approx(foe.aim):
			foe.dash = false
		return true
	if foe.windup>0:
		turn(body,foe.aim-body.position,dt)
		foe.windup = maxf(0,foe.windup-dt)
		if foe.windup<=0:
			foe.cast = 2.25-stage*0.23
			if archer:
				volley(foe)
			else:
				foe.dash = true
		return true
	foe.cast -= dt
	if distance<=(10.0 if archer else 7.5) and distance>0.2 and foe.cast<=0:
		foe.aim = goal
		foe.windup = (0.73 if archer else 0.88)-0.04*stage
		return true
	if archer and distance<=8.0 and distance>0.2:
		turn(body,goal-body.position,dt)
		var away = goal.direction_to(body.position)
		var motion = away if distance<4.0 else away.cross(Vector3.UP)*sin(model_time*2+foe.level)
		var speed = foe.pace*(0.28 if foe.ice>0 else 0.78)
		body.position = Map.limit(stage,body.position+motion*dt*speed)
		Art.walk(body,model_time*5,0.65)
		return true
	return false

func take_damage(amount):
	if immunity>0 or health<=0:
		return
	amount = spells.defend(self,amount)
	immunity = 0.7
	if amount<=0:
		return
	var actual = mini(health,amount)
	health -= actual
	received += actual
	effects.number(hero,actual,6)

func resolve_zones(dt):
	for zone in effects.danger.duplicate():
		zone.time -= dt
		if zone.time<=0:
			if zone.point.distance_to(hero.position)<=zone.radius:
				take_damage(14+stage*2)
			effects.flash(2,zone.point,zone.point,0.3)
			effects.danger.erase(zone)

func launch(origin,target,value,school=0,elemental=true,direction=Vector3.ZERO,skill=0,slot=0):
	var bolt = Art.piece(self,origin+Vector3.UP*hero.scale.x,Vector3(0.14,0.14,0.65),Powers.COLORS[school] if school else color)
	var elements = []
	if school>0:
		elements.append(school)
	elif value==0:
		for e in range(1,6):
			if powers.ranks[e]>0:
				elements.append(e)
	var arrow = {"skill":skill,"elements":elements,"body":bolt,"target":target,"value":value,"school":school,"elemental":elemental,
		"dir":direction,"bounce":spells.learned.has(10),"life":2.0,"flight":null}
	if Flight.supports(skill):
		arrow.flight = Flight.new(arrow,flight_rng.randi(),slot)
	arrows.append(arrow)

func shoot(repeated=false):
	var pool = spells.targets(self,hero.position)
	if pool.is_empty():
		return
	var target = pool[0]
	var p = hero.position
	facing = p.direction_to(target.body.position)
	if repeated:
		launch(p,target,roundi(powers.base(level)*0.7),0,false,Vector3.ZERO,7)
		return
	launch(p,target,0)
	var value = powers.base(level)
	if spells.learned.has(6):
		launch(p+facing.cross(Vector3.UP)*0.4,target,roundi(value*0.55),0,false,Vector3.ZERO,6)
	if spells.learned.has(7):
		spells.repeat_in = 0.16
	if spells.learned.has(8):
		for side in [-1,1]:
			launch(p,null,roundi(value*0.65),0,false,facing.rotated(Vector3.UP,side*PI/6),8)
	if spells.learned.has(10):
		launch(p,null,roundi(value*0.65),0,false,Vector3.LEFT if p.x<0 else Vector3.RIGHT,10)
	delay = 1.0/attack_rate()

func resolve_arrows(dt):
	for arrow in arrows.duplicate():
		var target = arrow.target
		var bolt = arrow.body
		arrow.life -= dt
		if arrow.flight and arrow.life>0:
			target = arrow.flight.step(self,arrow,dt)
			if target==null and arrow.life>0:
				continue
		elif arrow.dir!=Vector3.ZERO and arrow.life>0:
			var point = bolt.position*Vector3(1,0,1)+arrow.dir*dt*22
			var edge = Map.limit(stage,point)
			bolt.position = edge+Vector3.UP*hero.scale.x
			bolt.look_at(bolt.position+arrow.dir)
			var near = spells.targets(self,edge,0.72)
			if near.size():
				target = near[0]
			elif point.is_equal_approx(edge):
				continue
			elif arrow.bounce:
				arrow.bounce = false
				arrow.dir = arrow.dir.bounce((point-edge).normalized())
				continue
		if target!=null and target.hp>0 and arrow.life>0:
			var end = target.body.position+Vector3.UP*target.body.scale.x
			if not arrow.flight and arrow.dir==Vector3.ZERO and bolt.position.distance_to(end)>0.4:
				bolt.look_at(end)
				bolt.position = bolt.position.move_toward(end,25*dt)
				continue
			if arrow.value:
				if arrow.school and arrow.elemental:
					spells.strike(self,target,arrow.school,arrow.value,arrow.skill)
				else:
					if arrow.skill==37 and target.kind!="boss":
						target.freeze = maxf(target.freeze,1.0)
					powers.deal(target,arrow.value,arrow.school)
					effects.flash(arrow.school,end,hero.position,0.35,arrow.skill)
			else:
				var heal = mini(100-health,powers.hit(target,foes,level,health))
				health += heal
				restored += heal
				if heal>0:
					effects.number(hero,heal,7)
				effects.impact(target.body,hero,powers.ranks,powers.links)
				if spells.learned.has(9):
					for other in spells.targets(self,target.body.position):
						if other!=target:
							launch(target.body.position,other,roundi(powers.base(level)*0.75),0,false,Vector3.ZERO,9)
							break
		bolt.queue_free()
		arrows.erase(arrow)

func move_speed():
	return 4.5 + 0.5*mini(level-1,7)+0.1*maxi(level-8,0)

func attack_rate():
	return (1.6 + 0.25*mini(level-1,7)+0.08*maxi(level-8,0))*(1.25 if spells.learned.has(11) else 1.0)

func turn(body, direction, dt):
	if direction.length_squared()>0.0001:
		body.rotation.y = lerp_angle(body.rotation.y,atan2(-direction.x,-direction.z),1-exp(-14*dt))

func upgrade(index):
	if mode != "choice" or not wheel or not wheel.offers.has(index):
		return
	wheel.hide()
	wheel.queue_free()
	wheel = null
	if index<6:
		powers.ranks[index] += 1
		color = Powers.COLORS[index]
	else:
		spells.learn(index)
		color = Powers.COLORS[0]
	resume()

func refresh():
	life_bar.value = health
	xp_bar.max_value = Campaign.threshold(level)
	xp_bar.value = xp
	var line = "%s   •   %d/%d" % [Campaign.MAPS[stage],kills-stage*Campaign.PER_STAGE,Campaign.PER_STAGE]
	for foe in foes:
		if foe.kind=="boss":
			line = "%s   •   %d/%d PV" % [Campaign.LORDS[stage],foe.hp,foe.max_hp]
	status.text = "%d/5   •   %s\nNv. %d   •   Vida %d/100   •   XP %d/%d\nFlecha %d   •   Causado %d   •   Recebido %d" % [stage+1,line,level,health,xp,Campaign.threshold(level),powers.base(level),powers.damage,received]

func stats():
	var summary = Label.new()
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_size_override("font_size",18)
	summary.text = "Nv. %d   •   %d XP   •   %d eliminações\nDano causado %d   •   Recebido %d" % [level,total_xp,kills,powers.damage,received]
	for i in 6:
		var effect = "%d de dano" % powers.by_school[i]
		if i==1 and powers.by_school[i]==0:
			effect = "%.1f s de lentidão" % (powers.ranks[1]*0.6)
		elif i==3:
			effect += " • %d de cura" % restored
		summary.text += "\n%s   •   Grau %d   •   %s" % [Powers.NAMES[i],powers.ranks[i],effect]
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color("0c162bf5")
	panel.set_content_margin_all(10)
	summary.add_theme_stylebox_override("normal",panel)
	menu.add_child(summary)

func next_stage():
	stage += 1
	sides.clear()
	exposed = 0
	last_cover = Vector3.ZERO
	effects.bursts.clear()
	effects.numbers.clear()
	effects.rewards.clear()
	spells.reset_stage()
	powers.multiplier = 1
	for arrow in arrows:
		arrow.body.queue_free()
	arrows.clear()
	build_stage()
	hero.position = Vector3.ZERO
	velocity = Vector3.ZERO
	health = mini(100,health+25)
	immunity = 0
	hero.visible = true
	spawn = 3.0
	delay = 0
	resume()
	refresh()

func collect_xp(dt):
	for orb in effects.orbs.duplicate():
		orb.age += dt
		if orb.age<0.18:
			orb.position.y += dt*3
			continue
		var target = hero.position+Vector3.UP
		orb.position = orb.position.move_toward(target,dt*(16+orb.age*22))
		if orb.position.distance_to(target)<0.25:
			xp += orb.value
			total_xp += orb.value
			effects.rewards.append({"origin":target,"age":0.0,"value":orb.value})
			effects.orbs.erase(orb)

func check_round():
	refresh()
	var finished = kills>=Campaign.TOTAL and effects.orbs.is_empty()
	if health<=0 or (finished and xp<Campaign.threshold(level)):
		stop("end")
		heading("Derrota" if health<=0 else "Cinco reinos livres")
		stats()
		card("Jogar novamente","ffda83",func(): get_tree().reload_current_scene())
	elif xp >= Campaign.threshold(level):
		xp -= Campaign.threshold(level)
		level += 1
		Art.promote(hero,level)
		stop("rise")
		rise_time = 0.55
		effects.flash(6,hero.position+Vector3.UP,hero.position,0.65)
		refresh()

	elif kills==(stage+1)*Campaign.PER_STAGE and effects.orbs.is_empty():
		stop("cleared")
		heading("Arena %d concluída" % (stage+1))
		stats()
		card("Avançar para %s\nRecupere até 25 de vida" % Campaign.MAPS[stage+1],Art.GEMS[stage+1],next_stage)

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
	collect_xp(dt)
	resolve_zones(dt)
	move_shots(dt)
	if health<=0:
		check_round()
		return
	var remaining = (stage+1)*Campaign.PER_STAGE-kills-foes.size()
	if spawn <= 0 and (remaining>1 or (remaining==1 and foes.is_empty())):
		summon()
		spawn = maxf(0.90,1.92-stage*0.22)
	var moving = axis.length()>0.09
	var desired = Vector3(axis.x,0,axis.y)*move_speed() if moving else Vector3.ZERO
	velocity = velocity.move_toward(desired,move_speed()*dt*(7 if moving else 12))
	hero.position = Map.limit(stage,hero.position+velocity*dt)
	check_exposure(dt)
	step_phase += velocity.length()*dt*2.2
	model_time += dt
	Art.walk(hero,step_phase,velocity.length()/move_speed())
	hero.get_node("Rig").position.y += 0.026*sin(model_time*4)
	if moving:
		facing = desired
	elif delay <= 0:
		shoot()
	turn(hero,facing,dt)
	spells.advance(self,dt)
	resolve_arrows(dt)
	for foe in foes.duplicate():
		powers.tick(foe,dt)
		var body = foe.body
		if foe.hp <= 0:
			effects.flash(0,body.position+Vector3.UP,body.position,0.35)
			if foe.kind=="boss":
				effects.danger.clear()
				effects.shots.clear()
			body.queue_free()
			foes.erase(foe)
			kills += 1
			effects.orbs.append({"position":body.position+Vector3.UP*0.6,"age":0.0,"value":Campaign.reward(foe.kind,stage)})
			continue
		var goal = Vector3(hero.position.x,0,hero.position.z)
		if foe.kind=="boss":
			if foe.windup>0:
				foe.windup = maxf(0,foe.windup-dt)
				if foe.windup<=0:
					volley(foe)
				continue
			foe.cast -= dt
			if foe.cast<=0:
				if stage>=1:
					foe.aim = goal
					foe.windup = 0.85
				Campaign.cast(effects.danger,stage,goal)
				foe.cast = 2.9-stage*0.2
		if foe.freeze>0 or foe.get("sheep",0)>0:
			continue
		if special_attack(foe,goal,dt):
			continue
		if body.position.distance_to(goal)>0.52*(body.scale.x+hero.scale.x):
			turn(body,goal-body.position,dt)
			var pace = foe.pace*(0.35 if foe.ice>0 else 1.0)
			foe.speed = move_toward(foe.speed,pace,dt*16)
			foe.phase += dt*foe.speed*3
			Art.walk(body,foe.phase,1)
			body.position = body.position.move_toward(goal,dt*foe.speed)
		else:
			take_damage(foe.attack)
			if health<=0:
				break
	hero.visible = true
	check_round()
