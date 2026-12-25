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
	assert(w.buttons.size()==3 and w.offers.size()==3)
	a.upgrade(99)
	assert(a.mode=="choice")
	for b in w.buttons:
		b.pressed.emit()
		assert(not seen.has(w.selected))
		seen[w.selected] = true
		assert(b.get_child(0).texture.region.has_area())
		await process_frame
	var icons = {}
	for id in 49:
		var rect = w.icon(id).region
		assert(not icons.has(rect) and rect.end.x<=w.sheet.get_width() and rect.end.y<=w.sheet.get_height())
		icons[rect] = true
	var chosen = w.selected
	w.commit()
	assert(a.mode=="play")
	if chosen<6:
		assert(a.powers.ranks[chosen]==1)
	else:
		assert(a.spells.learned.has(chosen))
	a.queue_free()
	await process_frame
	a = preload("res://arena.tscn").instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	a.resume()
	var sample = preload("res://powers.gd").new()
	sample.ranks[2] = 5
	for rank in 3:
		sample.spells.learn(33)
	seen.clear()
	seed(123)
	for trial in 500:
		var draw = sample.options()
		assert(draw.size()==3)
		for item in draw:
			assert(draw.count(item)==1 and item!=2 and item!=33)
			seen[item] = true
	assert(seen.size()==47)
	sample.spells.learn(15)
	var offered = 0
	for trial in 200:
		if 15 in sample.options():
			offered += 1
	assert(offered>80 and offered<180)
	for i in 3:
		sample.spells.learn(15)
	assert(sample.spells.learned[15]==3 and is_equal_approx(sample.spells.cooldown(15,10),7.0))
	assert(sample.spells.capacity==16)
	for stage in 5:
		for side in 4:
			for j in 30:
				var hero = a.Map.spawn_at(stage,side,randf_range(-1,1))
				var entry = a.Map.safe_entry(stage,side,hero)
				assert(entry.distance_to(hero)>=4 and entry.is_equal_approx(a.Map.limit(stage,entry)))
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
		if not s.learned.has(id):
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
	for stage in 5:
		a.stage = stage
		var archer = a.Campaign.enemy(stage,4)
		assert(archer.kind=="archer")
		archer.body = a.Art.actor(a,"archer",stage)
		archer.body.position = Vector3.RIGHT*2
		a.special_attack(archer,Vector3.ZERO,0.1)
		assert(archer.body.position.x>2)
		archer.cast = 0
		a.special_attack(archer,Vector3.ZERO,0.1)
		assert(archer.windup>0 and a.effects.shots.is_empty())
		a.special_attack(archer,Vector3.ZERO,1.0)
		assert(a.effects.shots.size()==(1 if stage<2 else 3))
		a.effects.shots.clear()
		archer.body.queue_free()
		if stage>0:
			a.kills = (stage+1)*a.Campaign.PER_STAGE-1
			a.summon()
			a.delay = 3
			a.foes[0].cast = 0
			a._physics_process(0.02)
			assert(a.foes[0].windup>0)
			for frame in 55:
				a._physics_process(1.0/60)
			assert(a.effects.shots.size()==(3 if stage<3 else 5))
			a.effects.shots.clear()
			a.effects.danger.clear()
			a.foes.pop_back().body.queue_free()
	print("PASS: 500 draws, 49 icons, 14 runes, XP, ranged attacks and 5 maps")
	quit()
