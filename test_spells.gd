extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var a = preload("res://arena.tscn").instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	a.resume()
	a.xp = 100
	a.check_round()
	a._physics_process(0.6)
	var w = a.wheel
	var seen = {}
	for page in 10:
		w.show_page(page)
		assert(w.buttons.size()<=5)
		for b in w.buttons:
			b.pressed.emit()
			assert(not seen.has(w.selected))
			seen[w.selected] = true
			assert(w.detail.text.length()>10)
			assert(b.position.x+b.size.x<=540)
		await process_frame
	assert(seen.size()==49)
	w.commit()
	assert(a.mode=="play" and a.spells.learned.has(48))
	for i in 4:
		a.summon()
		var f = a.foes.back()
		f.hp = 10000
		f.max_hp = 10000
		f.body.position = Vector3(0,0,1+i)
	var s = a.spells
	s.learn(30)
	a.take_damage(12)
	assert(a.health==98 and s.shield==0)
	for id in range(6,49):
		s.learn(id)
	assert(s.capacity==50)
	s.advance(a,0.016)
	assert(s.runes.size()==14)
	await process_frame
	for r in s.runes:
		r.pos = a.hero.position
	s.advance(a,0.016)
	assert(s.runes.is_empty() and s.surge==4)
	assert(a.foes[0].sheep==3 and a.foes[0].venom==6)
	await process_frame
	a.shoot()
	assert(a.arrows.size()>=15)
	for i in 300:
		a._physics_process(1.0/60)
	assert(a.foes[0].body.visible and a.powers.multiplier==1)
	for amount in a.powers.by_school:
		assert(amount>0)
	for f in a.foes:
		f.hp = 0
	a.spawn = 20
	for i in 100:
		a._physics_process(1.0/60)
	assert(a.kills>=4 and a.total_xp>0)
	for stage in 4:
		a.next_stage()
		assert(a.arrows.is_empty() and s.runes.is_empty() and s.shield==50)
		await process_frame
	print("PASS: 49 choices, 14 runes, combat, XP, 5 maps")
	quit()
