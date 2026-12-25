extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var a = preload("res://arena.tscn").instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	a.resume()
	var seen = {}
	for stage in 5:
		if stage:
			a.next_stage()
		await process_frame
		var cam = root.get_camera_3d()
		var painting = cam.get_node("Scenery/Painting")
		assert(cam.environment.background_mode==Environment.BG_CANVAS)
		assert(painting.get_parent().layer<=cam.environment.background_canvas_max_layer)
		assert(painting.texture and painting.texture.get_width()>800)
		assert(painting.size==root.get_visible_rect().size)
		assert(a.effects.size==painting.size)
		var pixels = painting.texture.get_image()
		var key = pixels.get_pixel(300,400).to_html()
		assert(not seen.has(key))
		seen[key] = true
		print(stage," ",painting.texture.get_class()," ",painting.size," ",key)
	a.summon()
	a.foes[0].body.position = Vector3.RIGHT*4
	a.foes[0].hp = 10000
	for e in range(1,6):
		a.powers.ranks[e] = 1
		a.spells.learn(29+e)
		a.launch(Vector3.ZERO,a.foes[0],10,e)
		assert(a.arrows.back().elements==[e])
	a.shoot()
	assert(a.arrows.back().elements==[1,2,3,4,5])
	for i in 16:
		a.resolve_arrows(0.016)
		a.effects.advance(0.016)
		await process_frame
	for e in range(1,6):
		assert(a.effects.bursts.any(func(b): return b.kind==e))
	print("PASS: backgrounds, viewport, trails and impact events")
	quit()
