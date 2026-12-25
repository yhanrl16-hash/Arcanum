extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	await simulate(false)
	await simulate(true)
	quit()

func simulate(moving):
	print("Dodge: ",moving)
	for trial in [30,41,75]:
		seed(trial)
		var a = preload("res://arena.tscn").instantiate()
		a.flight_rng.seed = trial
		root.add_child(a)
		a.set_physics_process(false)
		a.resume()
		var picks = []
		for i in 21000:
			if a.mode=="choice":
				var pick = a.wheel.offers[0]
				for id in [12,11,0,6,7,13,3,15,26,16,20,9]:
					if id in a.wheel.offers:
						pick = id
						break
				picks.append(pick)
				a.upgrade(pick)
			elif a.mode=="cleared":
				a.next_stage()
			elif a.mode=="end":
				break
			var pos = a.hero.position
			var evade = Vector3.ZERO
			for z in a.effects.danger:
				if pos.distance_to(z.point)<z.radius+0.35:
					evade += z.point.direction_to(pos) if pos.distance_to(z.point)>0.05 else Vector3.RIGHT.rotated(Vector3.UP,i*0.013)
			for shot in a.effects.shots:
				if pos.distance_to(shot.pos)<3.5 and shot.dir.dot(pos-shot.pos)>0:
					evade += shot.dir.cross(Vector3.UP)
			for f in a.foes:
				if f.dash or pos.distance_to(f.body.position)<1.55:
					evade += f.body.position.direction_to(pos)
			if not evade.is_zero_approx() and a.Map.limit(a.stage,pos+evade.normalized()*1.1).distance_to(pos)<0.6:
				evade = evade.rotated(Vector3.UP,PI/2)
			a.finger = 0 if moving else -1
			a.drag = Vector2(evade.x,evade.z).normalized()
			a._physics_process(1.0/60)
			if i%120==0:
				await process_frame
		print(trial," kills=",a.kills," damage=",a.received," hp=",a.health," cards=",picks)
		a.queue_free()
		await process_frame
