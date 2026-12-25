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
	game.menu.get_child(1).pressed.emit()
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
	assert(p.hit(a,game.foes)==1)
	assert(a.hp==8 and b.hp==11 and a.ice>0)
	game.effects.impact(a.body,game.hero,p.ranks,p.chain_target)
	assert(game.effects.bursts.size()==6)
	assert(game.effects.bursts[4].end==game.get_viewport().get_camera_3d().unproject_position(b.body.position+Vector3.UP))
	game.effects.advance(0.1)
	await process_frame
	await process_frame
	game.effects.advance(1.0)
	assert(game.effects.bursts.is_empty())
	p.tick(a,1)
	assert(a.hp==4 and a.ice==0)
	var choices = 0
	for frame in 6000:
		game._physics_process(1.0/60)
		if game.mode=="choice":
			choices += 1
			assert(game.move_speed()>4.5+0.5*(choices-1))
			assert(game.attack_rate()>1.6+0.25*(choices-1))
			assert(game.wheel.buttons.size()==5)
			await process_frame
			await process_frame
			for button in game.wheel.buttons:
				assert(game.wheel.size.x >= button.position.x+button.size.x and button.position.x>=0)
			var timer = game.spawn
			game._physics_process(0.5)
			assert(game.spawn==timer)
			var choice = game.wheel
			assert(choice.confirm.disabled)
			choice.buttons[0].pressed.emit()
			assert(game.mode=="choice")
			choice.confirm.pressed.emit()
			assert(game.mode=="play")
		if game.mode=="end":
			break
	print("kills=",game.kills," level=",game.level," life=",game.health)
	assert(game.mode=="end" and game.level==8 and choices==7 and game.kills==30)
	game.menu.get_child(1).pressed.emit()
	await scene_changed
	assert(current_scene.health==100 and current_scene.kills==0)
	current_scene.resume()
	current_scene.health=0
	current_scene.check_round()
	assert(current_scene.mode=="end")
	print("PASS")
	quit()
