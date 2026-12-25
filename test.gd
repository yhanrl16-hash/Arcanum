extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://arena.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.set_physics_process(false)
	seed(1234)
	assert(game.move_speed()==4.5 and game.attack_rate()==1.6)
	var previous = -1
	var sample = load("res://powers.gd").new()
	for i in 30:
		var available = sample.options()
		assert(available.size()==5 and not available.has(sample.previous_skip))
		assert(previous != sample.previous_skip)
		previous = sample.previous_skip
	sample.ranks[2] = 5
	assert(not sample.options().has(2))
	seed(1234)
	# Simula o início da partida.
	game.menu.get_child(1).pressed.emit()
	game.pause_button.pressed.emit()
	game._physics_process(1.0)
	assert(game.mode=="pause" and game.foes.is_empty())
	game.menu.get_child(-1).pressed.emit()
	var touch = InputEventScreenTouch.new()
	touch.pressed = true
	game._unhandled_input(touch)
	var motion = InputEventScreenDrag.new()
	motion.position = Vector2(70,0)
	game._unhandled_input(motion)
	game._physics_process(0.05)
	assert(game.hero.position.x>0 and game.arrows.is_empty())
	assert(game.velocity.x>0 and game.velocity.x<game.move_speed())
	touch.pressed = false
	game._unhandled_input(touch)
	game._physics_process(0.05)
	assert(game.arrows.size()==1)
	game.summon()
	var a = game.foes[0]
	var b = game.foes[1]
	b.body.position = a.body.position+Vector3.RIGHT
	var p = load("res://powers.gd").new()
	p.ranks = [1,1,1,1,1,1]
	assert(p.hit(a,game.foes,1,100)==1)
	assert(a.hp==8 and b.hp==11 and a.ice>0)
	game.effects.impact(a.body,game.hero,p.ranks,p.links)
	assert(game.effects.bursts.size()==6)
	assert(game.effects.bursts[4].end==game.get_viewport().get_camera_3d().unproject_position(b.body.position+Vector3.UP))
	game.effects.advance(0.1)
	await process_frame
	await process_frame
	game.effects.advance(1.0)
	assert(game.effects.bursts.is_empty())
	p.tick(a,1)
	assert(a.hp==4 and a.ice==0)
	var terrain = []
	var choices = 0
	var warnings = 0
	var bosses = 0
	var last_speed = game.move_speed()
	var last_rate = game.attack_rate()
	for frame in 20000:
		if terrain.size()==game.stage:
			var camera = game.scenery.get_node("View")
			var painting = camera.get_node("Painting")
			var tex = painting.material_override.albedo_texture
			assert(tex.resource_path==game.Map.path(game.stage))
			assert(tex.get_height()>1500 and tex.get_width()>900)
			assert(painting.mesh.size.y>=camera.size-0.001)
			assert(painting.mesh.size.x>=camera.size*540.0/960-0.001)
			assert(is_equal_approx(painting.mesh.size.aspect(),tex.get_size().aspect()))
			assert(game.effects.region==game.stage)
			assert(game.hero.scale.x>game.Map.scale_for(game.stage,"runner"))
			assert(game.hero.scale.x<game.Map.scale_for(game.stage,"boss"))
			var width = 1.8*game.hero.scale.x*960/camera.size
			assert(width>38 and width<46)
			for side in [-1,1]:
				for offset in [-1,0,1]:
					var loc = game.Map.spawn_at(game.stage,side,offset)
					assert(loc.distance_to(game.Map.limit(game.stage,loc))<0.001)
					var screen = camera.unproject_position(loc)
					assert(screen.distance_to(game.Map.to_pixels(loc))<0.1)
					var edge = game.Map.limit(game.stage,Vector3(offset*30,0,side*30))
					assert(game.Map.limit(game.stage,edge).distance_to(edge)<0.001)
			print(tex.resource_path," bow width=",width)
			terrain.append(tex.resource_path)
		game._physics_process(1.0/60)
		for foe in game.foes:
			var pos = foe.body.position
			assert(game.Map.limit(game.stage,pos).distance_to(pos)<0.001)
		if frame%120==0 or (not game.effects.danger.is_empty() and warnings==0):
			await process_frame
			if not game.effects.danger.is_empty():
				warnings += 1
		if game.mode=="choice":
			choices += 1
			assert(game.move_speed()>last_speed)
			last_speed=game.move_speed()
			assert(game.attack_rate()>last_rate)
			last_rate=game.attack_rate()
			assert(game.wheel.buttons.size() in [2,3,4,5])
			await process_frame
			await process_frame
			for button in game.wheel.buttons:
				assert(game.wheel.size.x >= button.position.x+button.size.x and button.position.x>=0)
			var timer = game.spawn
			game._physics_process(0.5)
			assert(game.spawn==timer)
			var choice = game.wheel
			assert(choice.confirm.disabled)
			for button in choice.buttons:
				button.pressed.emit()
				assert(choice.detail.get_minimum_size().x<540)
			choice.buttons[0].pressed.emit()
			assert(game.mode=="choice")
			choice.confirm.pressed.emit()
			assert(game.mode=="play")
		if game.mode=="cleared":
			assert(game.effects.orbs.is_empty())
			bosses += 1
			game.menu.get_child(-1).pressed.emit()
		if game.mode=="end":
			break
	assert(terrain.size()==5)
	print("terrain=",terrain)
	print("kills=",game.kills," level=",game.level," life=",game.health)
	assert(game.mode=="end" and game.level==13 and choices==12 and game.kills==100 and bosses==4)
	assert(game.total_xp==2000 and game.xp==140 and warnings>0)
	print("xp=",game.total_xp," remainder=",game.xp," damage=",game.powers.damage," received=",game.received)
	assert(game.powers.by_school.reduce(func(x,y): return x+y)==game.powers.damage)
	game.menu.get_child(-1).pressed.emit()
	await scene_changed
	assert(current_scene.health==100 and current_scene.kills==0)
	current_scene.resume()
	game = current_scene
	game.set_physics_process(false)
	game.summon()
	game.foes[0].hp = 0
	game.xp = 98
	game.total_xp = 98
	game.spawn = 10.0
	game._physics_process(0.01)
	assert(game.kills==1 and game.level==1 and game.xp==98 and game.effects.orbs.size()==1)
	game.pause_round()
	game._physics_process(1.0)
	assert(game.xp==98)
	game.resume()
	for i in 100:
		game._physics_process(0.01)
		if game.mode=="rise":
			break
	assert(game.mode=="rise" and game.level==2 and game.xp==8 and game.total_xp==108)
	assert(game.effects.orbs.is_empty())
	game.take_damage(15)
	game.take_damage(15)
	assert(game.received==15 and game.health==85)
	game.summon()
	var unit = game.foes[0]
	unit.hp = 2000
	var master = load("res://powers.gd").new()
	master.ranks = [5,5,5,5,5,5]
	for i in 3:
		game.summon()
		game.foes.back().body.position = unit.body.position
		game.foes.back().hp = 2000
	for i in 4:
		assert(master.hit(unit,game.foes,1,30)==10)
	assert(master.links.size()==3 and unit.freeze==0.5 and unit.poison==5)
	assert(unit.hp==2000-37*5-30*4)
	master.tick(unit,5.0)
	assert(unit.hp==2000-37*5-30*4-100)
	print("XP pickup, carry, pause, damage and six masteries PASS")
	for num in [7,11]:
		var enemy = game.Campaign.enemy(0,num)
		enemy.body = game.Art.actor(game,enemy.kind)
		enemy.body.position = Vector3(0,0,6)
		enemy.cast = 0
		game.hero.position = Vector3.ZERO
		game.immunity = 0
		assert(game.special_attack(enemy,game.hero.position,0.01))
		assert(enemy.windup>0)
		game.hero.position = Vector3(4,0,0)
		assert(game.special_attack(enemy,game.hero.position,0.9))
		assert(enemy.aim==Vector3.ZERO)
		if num==7:
			assert(game.effects.shots.size()==1)
			for frame in 180:
				game.move_shots(1.0/60)
			assert(game.effects.shots.is_empty())
		else:
			assert(enemy.dash)
			for frame in 40:
				game.special_attack(enemy,game.hero.position,1.0/60)
			assert(not enemy.dash)
		assert(game.health==85)
	print("Archer and charger dodge PASS")
	current_scene.health=0
	current_scene.check_round()
	assert(current_scene.mode=="end")
	print("PASS")
	quit()
