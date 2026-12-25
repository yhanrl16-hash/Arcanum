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
		var painting = cam.get_node("Painting")
		assert(painting is Sprite3D and not painting.no_depth_test and not painting.transparent)
		assert(painting.texture and painting.texture.get_width()>800)
		assert(painting.pixel_size*painting.texture.get_height()>=cam.size-0.001)
		assert(a.effects.size==root.get_visible_rect().size)
		a.summon()
		for body in [a.hero,a.foes.back().body]:
			assert(body.is_visible_in_tree() and cam.is_position_in_frustum(body.global_position))
			assert(cam.to_local(body.global_position).z>painting.position.z)
		a.foes.pop_back().body.queue_free()
		var pixels = painting.texture.get_image()
		var key = pixels.get_pixel(300,400).to_html()
		assert(not seen.has(key))
		seen[key] = true
		print(stage," ",painting.texture.get_class()," ",painting.pixel_size," ",key)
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
	for id in range(6,49):
		a.spells.learn(id)
		if id not in [11,12]:
			a.effects.flash(1,Vector3.RIGHT,Vector3.UP,0.5,id)
	for id in range(35,49):
		a.spells.cast(a,id)
	a.spells.advance(a,0.016)
	a.effects.advance(0.1)
	await process_frame
	await process_frame
	assert(a.effects.pickups.size()==14)
	print("PASS: backgrounds, viewport, trails and impact events")
	quit()
