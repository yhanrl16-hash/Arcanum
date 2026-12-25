extends RefCounted

const Map = preload("res://biome.gd")
const ELEMENT = ["","Gelo","Fogo","Sombra","Raio","Veneno"]
const FORMS = ["Míssil","Anel","Espírito","Escudo"]
const TRAITS = ["","Lentidão por 1,6 s","Dano +40%","Drena 1 PV","Salta para outro alvo","6 de dano em 3 s"]
const CARDS = {
	6:["Frontal",0,"Flecha extra em arco, com 55% do dano base."],
	7:["Rajada",0,"Repete em S após 0,16 s com 70% do dano."],
	8:["Diagonais",0,"Duas flechas a 30° com 65% do dano cada."],
	9:["Ricochete",0,"Salta em arco para outro alvo com 75% do dano."],
	10:["Rebote",0,"Rebate as diagonais e lança uma flecha via parede."],
	11:["Agilidade",0,"Aumenta a frequência de disparo em 25%."],
	12:["Força",0,"Aumenta o dano base das flechas em 25%."],
	13:["Precisão",0,"20% de chance de dano duplo na flecha principal."],
	14:["Esquiva",0,"20% de chance de evitar um golpe por completo."],
	35:["Bola de fogo",2,"Sobe e mergulha no alvo mais próximo. Dano 80."],
	36:["Garra dracônica",2,"Causa 95 de dano aos inimigos a até 4 m."],
	37:["Setas de gelo",1,"Leque curvo. Até 3 alvos, 26 de dano e gelo por 1 s."],
	38:["Disco glacial",1,"Congela por 2 s e causa 38 de dano em 5 m."],
	39:["Nevasca",1,"Todos sofrem 18 de dano e 4 s de lentidão."],
	40:["Fúria do trovão",4,"Atinge até 4 inimigos com 40 de dano."],
	41:["Nova elétrica",4,"Causa 62 de dano em um raio de 6 m."],
	42:["Surto",4,"Dobra todo o dano causado durante 4 s."],
	43:["Espinhos",5,"Prende por 1,5 s e envenena alvos a até 6 m."],
	44:["Poção tóxica",5,"Envenena todos por 6 s, causando 8 de dano/s."],
	45:["Mísseis arcanos",3,"4 mísseis orbitam, exploram e caçam. Dano 20 cada."],
	46:["Raio sombrio",3,"Perfura os inimigos alinhados ao mais próximo. Dano 68."],
	47:["Investida",3,"6 disparos cruzados em S. Dano 16 cada."],
	48:["Polimorfia",3,"Transforma inimigos comuns em ovelhas por 3 s."],
}
var learned = {}
var timers = {}
var runes = []
var shield = 0.0
var capacity = 0
var surge = 0.0
var repeat_in = 0.0

func card(id):
	if CARDS.has(id):
		return CARDS[id]
	var e = id%5+1
	var form = floori((id-15)/5.0)
	var action = [
		"Orbita e caça. Disparo a cada 1,5 s. Dano 16.",
		["Elipse","Órbita pulsante","Órbita em oito","Órbita ondulada","Trevo"][e-1]+". Dano 14 por contato.",
		["Arco lateral","Tiro alto","Hélice","Zigue-zague","Serpentina"][e-1]+". Dano 10 a cada 1,1 s.",
		"+10 de barreira. Retalia em 4 m com 18 de dano."
	][form]
	return [FORMS[form]+" • "+ELEMENT[e],e,action+" "+TRAITS[e]+"."]

func learn(id):
	if learned.has(id):
		if id>=15 and learned[id]<3:
			learned[id] += 1
			if id in range(30,35):
				capacity += 3
				shield += 3
		return
	learned[id] = 1
	timers[id] = 0.0
	if id in range(30,35):
		capacity += 10
		shield += 10

func reset_stage():
	runes.clear()
	repeat_in = 0
	surge = 0
	shield = capacity
	for id in timers:
		timers[id] = 0

func targets(a,origin,radius=INF):
	var pool = a.foes.filter(func(f): return f.hp>0 and f.body.position.distance_to(origin)<=radius)
	pool.sort_custom(func(x,y): return x.body.position.distance_squared_to(origin)<y.body.position.distance_squared_to(origin))
	return pool

func strike(a,f,e,value,skill):
	if f.hp<=0:
		return
	var p = f.body.position
	a.effects.flash(e,p+Vector3.UP,a.hero.position+Vector3.UP,0.42,skill)
	a.powers.deal(f,roundi(value*1.4) if e==2 else value,e)
	match e:
		1: f.ice = maxf(f.ice,1.6)
		3:
			if a.health<100 and a.health>0:
				a.health += 1
				a.restored += 1
		4:
			for other in targets(a,p,5):
				if other!=f:
					a.effects.flash(4,p,other.body.position,0.22)
					a.powers.deal(other,ceili(value*0.5),4)
					break
		5: f.toxin = maxf(f.get("toxin",0),3)

func defend(a,value):
	if learned.has(14) and randf()<0.2:
		a.effects.flash(0,a.hero.position,Vector3.ZERO,0.38,14)
		return 0
	var used = mini(floori(shield),value)
	shield -= used
	for id in learned:
		if id>=30 and id<35:
			for f in targets(a,a.hero.position,4):
				strike(a,f,id%5+1,18,id)
	return value-used

func position_at(a,id):
	var t = a.model_time
	var angle = t*(3.4 if id<25 else 1.4)+id*TAU/5
	var radial = Vector3(cos(angle),0,sin(angle))
	var offset = radial*1.35
	match id:
		20: offset = Vector3(2.8*cos(angle),0,1.65*sin(angle)).rotated(Vector3.UP,t*0.42)
		21: offset = radial*(2.2+0.85*sin(t*4.2))
		22: offset = Vector3(2.8*sin(angle),0,1.85*sin(2*angle)).rotated(Vector3.UP,-t*0.5)
		23: offset = radial.rotated(Vector3.UP,0.16*sin(t*13))*(2.2+0.4*cos(t*11))
		24: offset = radial*(2.1+0.8*cos(3*angle))
		25: offset = Vector3(cos(angle)*1.85,0,sin(angle))
		26: offset = radial*(1.4+0.45*sin(t*4))
		27: offset = Vector3(1.7*sin(angle),0,1.2*sin(2*angle))
		28: offset = radial.rotated(Vector3.UP,0.28*sin(t*7))*1.45
		29: offset = radial*(1.45+0.35*cos(angle*3))
	return Map.limit(a.stage,a.hero.position+offset)

func cooldown(id,seconds):
	return seconds*(1.0-0.15*(learned[id]-1))

func advance(a,dt):
	var p = a.hero.position
	surge = maxf(0,surge-dt)
	a.powers.multiplier = 2 if surge>0 else 1
	shield = minf(capacity,shield+capacity*0.02*dt)
	if repeat_in>0:
		repeat_in -= dt
		if repeat_in<=0:
			a.shoot(true)
	for id in learned:
		if id<15 or (id>=30 and id<35):
			continue
		timers[id] -= dt
		if timers[id]>0 or a.foes.is_empty():
			continue
		var e = id%5+1
		if id>=35:
			var at = Map.limit(a.stage,p+Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)*3.2)
			runes.append({"id":id,"pos":at,"age":0.0})
			timers[id] = cooldown(id,10)
		elif id>=20 and id<25:
			var near = targets(a,position_at(a,id),1.1)
			for f in near:
				strike(a,f,e,14,id)
			if near.size():
				timers[id] = cooldown(id,0.42)
		else:
			var origin = p if id<20 else position_at(a,id)
			var pool = targets(a,origin)
			if pool.size():
				a.launch(origin,pool[0],16 if id<20 else 10,e,true,Vector3.ZERO,id)
				timers[id] = cooldown(id,1.5 if id<20 else 1.1)
	for rune in runes.duplicate():
		rune.age += dt
		if rune.pos.distance_to(p)<1.0 and a.foes.size():
			cast(a,rune.id)
			runes.erase(rune)
		elif rune.age>=minf(9,cooldown(rune.id,10)-0.05):
			runes.erase(rune)

func cast(a,id):
	var p = a.hero.position
	var pool = targets(a,p)
	if pool.is_empty():
		return
	var e = CARDS[id][1]
	var axis = p.direction_to(pool[0].body.position)
	# One field per cast, regardless of the number of targets in range.
	if id in [36,38,39,41,42,46]:
		a.effects.flash(e,p+Vector3.UP,p+Vector3.UP+axis*26,0.85,id)
	if id==42:
		surge = 4
		a.powers.multiplier = 2
		return
	if id in [35,37]:
		var count = mini(pool.size(),1 if id==35 else 3)
		for i in count:
			var lane = 1 if count==1 else (i*2 if count==2 else i)
			a.launch(p,pool[i],80 if id==35 else 26,e,false,Vector3.ZERO,id,lane)
		return
	if id in [45,47]:
		for i in (4 if id==45 else 6):
			a.launch(p,pool[0 if id==45 else i%pool.size()],20 if id==45 else 16,e,false,Vector3.ZERO,id,i)
		return
	for i in pool.size():
		var f = pool[i]
		var delta = f.body.position-p
		var d = delta.length()
		var value = 0
		match id:
			36 when d<=4: value = 95
			38 when d<=5: value = 38
			39:
				value = 18
				f.ice = maxf(f.ice,4)
			40 when i<4: value = 40
			41 when d<=6: value = 62
			43 when d<=6: f.toxin = maxf(f.get("toxin",0),3)
			44:
				f.venom = 6.0
			46 when delta.dot(axis)>=0 and delta.cross(axis).length()<1: value = 68
			48 when f.kind!="boss":
				f.sheep = 3.0
				f.body.visible = false
			_: continue
		if id in [38,43] and f.kind!="boss":
			f.freeze = maxf(f.freeze,{38:2.0,43:1.5}[id])
		a.powers.deal(f,value,e)
		if id not in [36,38,39,41,46]:
			a.effects.flash(e,f.body.position+Vector3.UP,p+Vector3.UP,0.62,id)
