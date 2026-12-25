extends SceneTree

const Flight = preload("res://flight.gd")
const Map = preload("res://biome.gd")

func _initialize():
	run.call_deferred()

func run():
	var a = preload("res://arena.tscn").instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	a.resume()
	a.flight_rng.seed = 2026
	var count = 0
	for stage in 5:
		if stage:
			a.next_stage()
		for i in 2:
			a.summon()
			var f = a.foes.back()
			f.hp = 100000
			f.max_hp = f.hp
		var victim = a.foes[0]
		var spare = a.foes[1]
		victim.body.position = Map.spawn_at(stage,0,-0.5)
		spare.body.position = Map.spawn_at(stage,2,0.5)
		assert(Flight.first_contact([spare,victim],victim.body.position*1.3,spare.body.position*1.3)==victim)
		for fps in [30,60,120]:
			for id in [15,16,17,18,19,45]:
				a.hero.position = Map.spawn_at(stage,0,0.85)
				a.launch(a.hero.position,victim,16,3,false,Vector3.ZERO,id)
				var shot = a.arrows[0]
				var movement = shot.flight
				assert(shot.body.position.distance_to(a.hero.position+Vector3.UP*a.hero.scale.x)<0.01)
				var phases = {}
				var hp = spare.hp
				for frame in 6*fps:
					if frame==5:
						victim.hp = 0
					a.hero.position = a.hero.position.move_toward(Vector3.ZERO,1.5/fps)
					a.resolve_arrows(1.0/fps)
					phases[movement.phase] = true
					if a.arrows.is_empty():
						break
					var pos = shot.body.position
					assert(pos.is_finite() and movement.trail.size()<=13)
					assert(Map.limit(stage,pos).distance_to(pos*Flight.FLOOR)<0.001)
					if movement.phase==Flight.Phase.ORBIT:
						assert(spare.hp==hp and pos.distance_to(a.hero.position)<2.8)
				assert(phases.size()==3 and a.arrows.is_empty() and spare.hp==hp-16)
				victim.hp = 100000
				count += 1
		a.hero.position = Vector3.ZERO
		for id in [6,7,9,25,26,27,28,29,35,37,47]:
			a.launch(Vector3.ZERO,spare,10,1,false,Vector3.ZERO,id,0)
			var movement = a.arrows[0].flight
			var high = 0.0
			var sideways = 0.0
			var before = spare.hp
			for frame in 120:
				a.resolve_arrows(1.0/60)
				if a.arrows.is_empty():
					break
				var delta = a.arrows[0].body.position-movement.origin
				high = maxf(high,delta.y)
				sideways = maxf(sideways,absf(delta.dot(movement.lateral)))
			assert(a.arrows.is_empty() and before-spare.hp==10)
			assert(high>0.3 or sideways>0.25)
		assert(spare.freeze>0)
		for f in a.foes:
			f.hp = 0
			f.body.queue_free()
		a.foes.clear()
		await process_frame
	a.summon()
	var old = a.foes.pop_back()
	a.launch(Vector3.ZERO,old,16,1,true,Vector3.ZERO,15)
	old.hp = 0
	old.body.queue_free()
	await process_frame
	for frame in 390:
		a.resolve_arrows(1.0/60)
	assert(a.arrows.is_empty())
	print("PASS: ",count," missile flights, 55 curves, retarget, collision, expiry")
	quit()
