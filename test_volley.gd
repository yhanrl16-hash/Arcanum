extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://arena.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	seed(921)
	game.summon()
	var foe = game.foes[0]
	foe.hp = 10000
	for stage in 5:
		game.stage = stage
		for fps in [30,60,120]:
			game.hero.position = game.Map.limit(stage,Vector3(-5,0,-9))
			foe.body.position = game.Map.limit(stage,Vector3(5,0,9))
			var before = foe.hp
			game.spells.cast(game,45)
			assert(game.arrows.size()==4)
			for arrow in game.arrows:
				assert((arrow.body.position*Vector3(1,0,1)).is_equal_approx(game.hero.position))
			for frame in 5*fps:
				game.resolve_arrows(1.0/fps)
				if frame==fps/3:
					assert(game.arrows.size()==4 and foe.hp==before)
					assert(game.arrows[0].body.position.distance_to(game.arrows[1].body.position)>0.3)
				for arrow in game.arrows:
					var pos = arrow.body.position*Vector3(1,0,1)
					assert(pos.distance_to(game.Map.limit(stage,pos))<0.0001)
				if game.arrows.is_empty():
					break
			assert(game.arrows.is_empty() and before-foe.hp==80)
	game.hero.position = Vector3.ZERO
	foe.body.position = Vector3(0,0,7)
	for id in [15,16,17,18,19,25,26,27,28,29,47]:
		var before = foe.hp
		if id==47:
			game.spells.cast(game,id)
		else:
			game.launch(Vector3.ZERO,foe,10,id%5+1,true,Vector3.ZERO,id)
		var deviation = 0.0
		for frame in 300:
			game.resolve_arrows(1.0/60)
			if game.arrows.is_empty():
				break
			deviation = maxf(deviation,maxf(absf(game.arrows[0].body.position.x),absf(game.arrows[0].body.position.y-game.hero.scale.x)))
		assert(deviation>0.1 and game.arrows.is_empty())
		assert(before-foe.hp==(96 if id==47 else (14 if id%5==1 else 10)))
	game.spells.cast(game,45)
	foe.hp = 0
	for frame in 300:
		game.resolve_arrows(1.0/60)
	assert(game.arrows.is_empty())
	print("PASS flight")
	quit()
