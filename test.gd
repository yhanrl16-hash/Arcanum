extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://arena.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.set_physics_process(false)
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
	p.tick(a,1)
	assert(a.hp==4 and a.ice==0)
	for frame in 6000:
		game._physics_process(1.0/60)
		if game.mode=="choice":
			assert(game.menu.get_child_count()==4)
			var timer = game.spawn
			game._physics_process(0.5)
			assert(game.spawn==timer)
			game.menu.get_child(1).pressed.emit()
		if game.mode=="end":
			break
	print("kills=",game.kills," level=",game.level," life=",game.health)
	assert(game.mode=="end" and game.level>1)
	game.menu.get_child(1).pressed.emit()
	await scene_changed
	assert(current_scene.health==100 and current_scene.kills==0)
	current_scene.resume()
	current_scene.health=0
	current_scene.check_round()
	assert(current_scene.mode=="end")
	print("PASS")
	quit()
