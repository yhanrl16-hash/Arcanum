extends Control

const Powers = preload("res://powers.gd")
var arena
var region = 0
var clock = 0.0
var shots = []
var bursts = []
var numbers = []
var actors = []
var danger = []
var orbs = []
var rewards = []

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func flash(kind, origin, destination, duration):
	var camera = get_viewport().get_camera_3d()
	bursts.append({"kind":kind,"start":camera.unproject_position(origin),
		"end":camera.unproject_position(destination),"age":0.0,"duration":duration})
	queue_redraw()

func impact(enemy, hero, ranks, links):
	var point = enemy.position+Vector3.UP*enemy.scale.x
	for i in 6:
		if ranks[i]==0 and i!=0:
			continue
		var dest = point
		if i==3:
			dest = hero.position+Vector3.UP*hero.scale.x
		if i==4:
			if links.is_empty():
				flash(4,point+Vector3.UP*2,point,0.3)
			for link in links:
				flash(4,point,link+Vector3.UP,0.22)
			continue
		flash(i,point,dest,[0.19,0.46,0.38,0.47,0.22,0.58][i])

func advance(dt):
	clock += dt
	for reward in rewards.duplicate():
		reward.age += dt
		if reward.age>=1:
			rewards.erase(reward)
	for number in numbers:
		number.t += dt
	while numbers.size() and numbers.front().t>=0.75:
		numbers.pop_front()
	if bursts.is_empty() and actors.is_empty() and numbers.is_empty() and danger.is_empty():
		queue_redraw()
		return
	for i in range(bursts.size()-1,-1,-1):
		bursts[i].age += dt
		if bursts[i].age >= bursts[i].duration:
			bursts.remove_at(i)
	queue_redraw()

func _draw():
	draw_weather()
	draw_elemental_flight()
	for fx in bursts:
		var t = fx.age/fx.duration
		var p = fx.start
		var c = Color(Color(Powers.COLORS[fx.kind%6]),1.0-t*t)
		if fx.kind >= 1 and fx.kind <= 5:
			draw_circle(p,26+18*t,Color(c,0.24*c.a))
			draw_arc(p,12+31*t,0,TAU,32,c,3*(1-t)+0.5,true)
		match fx.kind:
			0:
				for j in 8:
					var v = Vector2.UP.rotated(j*PI/4)
					draw_line(p+v*(4+24*t),p+v*(15+24*t),c,2,true)
			1:
				for j in 6:
					var v = Vector2.UP.rotated(j*PI/3)
					var base = p+v*(12+18*t)
					draw_colored_polygon(PackedVector2Array([base-v*7,base+v.orthogonal()*5,base+v*18,base-v.orthogonal()*5]),c)
			2:
				draw_arc(p,(2.8*get_viewport_rect().size.y/get_viewport().get_camera_3d().size)*sqrt(t),0,TAU,48,c,7-6*t,true)
				for j in 12:
					var v = Vector2.RIGHT.rotated(j*TAU/12)
					draw_circle(p+v*70*t+Vector2.UP*t*20,8-6*t,c)
			3:
				for j in 3:
					var orb = p.lerp(fx.end,t)+Vector2.UP.rotated(t*TAU+j*TAU/3)*14
					draw_circle(orb,9,Color(c,c.a*0.32))
					draw_circle(orb,4,c)
			4:
				var prev = p
				for j in range(1,9):
					var next = p.lerp(fx.end,j/8.0)
					if j<8:
						next += Vector2(11*sin(j*15+t*9),8*cos(j*5+t*7))
					draw_line(prev,next,c,5,true)
					draw_line(prev,next,Color(Color.WHITE,c.a),1.6,true)
					prev = next
			5:
				for j in 7:
					var center = p+Vector2(sin(j*7+t)*26,-t*(34+6*j))
					draw_arc(center,3+j*0.7,0,TAU,14,c,2,true)
			6:
				draw_arc(p,20+100*t,0,TAU,72,c,4,true)
				for j in 18:
					var v = Vector2.UP.rotated(j*TAU/18+t)
					draw_line(p+v*(14+70*t),p+v*(25+70*t),c,3,true)
	draw_spells()
	draw_combat()

func number(body,value,kind,critical=false):
	var pos = get_viewport().get_camera_3d().unproject_position(body.position+Vector3.UP*1.4*body.scale.x)
	var tint = Color(Powers.COLORS[kind]) if kind<6 else Color("ff625b" if kind==6 else "55ffc7")
	var prefix = "-" if kind==6 else ("+" if kind==7 else "")
	var message = prefix+str(value)+("!" if critical else "")
	numbers.append({"pos":pos,"text":message,"color":tint,"t":0.0,"big":critical or kind==6,"lane":kind%3})
	if numbers.size()>45:
		numbers.pop_front()

func ink(pos,message,tint,pixels):
	var font = ThemeDB.fallback_font
	draw_string_outline(font,pos,message,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,4,Color("071125",tint.a))
	draw_string(font,pos,message,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,tint)

func draw_combat():
	var camera = get_viewport().get_camera_3d()
	draw_xp(camera)
	draw_warnings(camera)
	for zone in danger:
		var pos = camera.unproject_position(zone.point)
		var radius = zone.radius*get_viewport_rect().size.y/camera.size
		draw_set_transform(pos,0,Vector2(1,absf(camera.global_basis.y.z)))
		draw_circle(Vector2.ZERO,radius,Color("ff354532"))
		draw_arc(Vector2.ZERO,radius,0,TAU,48,Color("ff705d"),3,true)
		draw_circle(Vector2.ZERO,radius*clampf(1-zone.time/zone.duration,0,1),Color("ff554468"))
		draw_set_transform(Vector2.ZERO)
	for foe in actors:
		var boss = foe.kind=="boss"
		var pos = camera.unproject_position(foe.body.position)-Vector2(20,(48 if boss else 43)*foe.body.scale.x+7)
		pos.y = maxf(119,pos.y)
		var tint = Color("ff8c68" if boss else "ffc58b")
		var state = ""
		if foe.ice>0:
			tint = Color("82edff")
			state = " *"
		if foe.poison>0 or foe.get("toxin",0)>0 or foe.get("venom",0)>0:
			state += " +"
			tint = Color("abff72")
		draw_rect(Rect2(pos,Vector2(40,5)),Color("071125"))
		draw_rect(Rect2(pos,Vector2(40.0*foe.hp/foe.max_hp,4)),tint)
		ink(pos-Vector2(0,4),"Nv.%d%s" % [foe.level,state],tint,12)
	for n in numbers:
		var pos = n.pos+Vector2((n.lane-1)*22,-47-n.t*66-n.lane*9)
		pos.y = maxf(118,pos.y)
		ink(pos,n.text,Color(n.color,minf(1,(0.75-n.t)*4)),23 if n.big else 18)

func draw_xp(camera):
	for orb in orbs:
		var p = camera.unproject_position(orb.position)
		var tint = Color("74fff0") if orb.value<50 else Color("ffe378")
		draw_circle(p,13,Color(tint,0.18))
		draw_circle(p,8,Color(tint,0.45))
		draw_colored_polygon(PackedVector2Array([p+Vector2.UP*8,p+Vector2.RIGHT*5,p+Vector2.DOWN*8,p+Vector2.LEFT*5]),tint)
		draw_circle(p,2,Color.WHITE)
	for reward in rewards:
		var p = camera.unproject_position(reward.origin)
		ink(p+Vector2(-24,17-reward.age*26),"+%d XP" % reward.value,Color("75fff1",1-reward.age),17)

func draw_weather():
	var tint = Color(["e7ff87","f1ffff","ff9245","caff57","dca2ff"][region])
	for j in 36:
		var t = clock*(0.6+j%4*0.1)+j
		var speed = [12,46,-48,-23,-13][region]
		var pos = Vector2(22+fposmod(137*j+sin(t)*19,496),123+fposmod(91*j+t*speed,730))
		var light = 0.33+sin(t*2)*0.21
		var c = Color(tint,light)
		match region:
			0:
				draw_circle(pos,4,Color(tint,light*0.23))
				draw_circle(pos,1.6,c)
			1: draw_circle(pos,1+j%3*0.6,c)
			2: draw_line(pos,pos+Vector2(-2,6),c,2,true)
			3: draw_arc(pos,2+j%4,0,TAU,12,c,1.2,true)
			4:
				draw_line(pos-Vector2.UP*4,pos+Vector2.UP*4,c,1.5,true)
				draw_line(pos-Vector2.RIGHT*3,pos+Vector2.RIGHT*3,c,1.5,true)

func draw_warnings(camera):
	for foe in actors:
		if foe.windup<=0:
			continue
		var origin = camera.unproject_position(foe.body.position)
		var target = camera.unproject_position(foe.aim)
		var charge = foe.kind=="charger"
		var c = Color("ff9a42" if charge else "ff5875")
		draw_line(origin,target,Color(c,0.22),48 if charge else 8,true)
		draw_line(origin,origin.lerp(target,1-foe.windup/0.88),c,3,true)
		if not charge:
			for angle in arena.Campaign.spread(foe.kind,arena.stage):
				var dir = foe.body.position.direction_to(foe.aim).rotated(Vector3.UP,angle)
				var end = camera.unproject_position(foe.body.position+dir*17)
				draw_dashed_line(origin,end,Color("ff696dcc"),2.5,8)
		draw_arc(target,19,0,TAU,32,c,2,true)
	for shot in shots:
		var pos = camera.unproject_position(shot.pos)
		var tail = camera.unproject_position(shot.pos-shot.dir*0.88)
		draw_line(pos,tail,Color("ff405e90"),7,true)
		draw_circle(pos,10,Color("ff244777"))
		draw_circle(pos,6,Color("ff3350"))
		draw_circle(pos,3,Color("fff4da"))

func draw_spells():
	if not is_instance_valid(arena):
		return
	var s = arena.spells
	var cam = get_viewport().get_camera_3d()
	var center = cam.unproject_position(arena.hero.position+Vector3.UP*0.85)
	if arena.immunity>0:
		draw_arc(center,23+(0.7-arena.immunity)*15,0,TAU,40,Color(Color.SALMON,arena.immunity),3,true)
	if s.capacity:
		draw_arc(center,29,-PI/2,TAU*s.shield/s.capacity-PI/2,48,Color("60edfa"),3,true)
		ink(Vector2(15,146),"Barreira %d/%d" % [s.shield,s.capacity],Color("60edfa"),16)
	if s.surge>0:
		ink(Vector2(190,146),"Dano ×2  %.1f s" % s.surge,Color("ffeb78"),17)
	for id in s.learned:
		if id<20 or id>=30:
			continue
		var pt = cam.unproject_position(s.position_at(arena,id)+Vector3.UP)
		var tint = Color(Powers.COLORS[id%5+1])
		if id<25:
			draw_arc(center,61,0,TAU,56,Color(tint,0.2),1,true)
		else:
			pt.y += 4*sin(clock*6)
			for side in [-1,1]:
				draw_circle(pt+Vector2(side*7,-4+sin(clock*15)*3),5,Color(tint,0.7))
		draw_circle(pt,13,Color(tint,0.2))
		sigil(pt,id%5+1,clock*6,0.88)
	for rune in s.runes:
		var pt = cam.unproject_position(rune.pos)
		var info = s.card(rune.id)
		var tint = Color(Powers.COLORS[info[1]])
		draw_circle(pt,20,Color("08142dcf"))
		sigil(pt,info[1],clock*6,0.62)
		draw_arc(pt,20,0,TAU*(1-rune.age/9),40,tint,2,true)
		draw_polyline(PackedVector2Array([pt+Vector2.UP*13,pt+Vector2.RIGHT*9,pt+Vector2.DOWN*13,pt+Vector2.LEFT*9,pt+Vector2.UP*13]),tint,3,true)
		ink(pt+Vector2(-48,36),info[0],tint,13)
	for f in actors:
		if f.get("sheep",0)>0:
			var pt = cam.unproject_position(f.body.position)
			for j in 6:
				draw_circle(pt+Vector2.UP.rotated(j*TAU/6)*8,8,Color.WHITE)
			draw_circle(pt+Vector2(11,3),8,Color("362a46"))
			draw_circle(pt+Vector2(14,1),2,Color.WHITE)

# Screen-space silhouettes stay legible at the scale of all five arenas.
func sigil(p,e,phase,scale_factor=1.0):
	var c = Color(Powers.COLORS[e])
	draw_set_transform(p,phase*0.3 if e==1 else 0,Vector2.ONE*scale_factor)
	draw_circle(Vector2.ZERO,17,Color(c,0.19))
	draw_circle(Vector2.ZERO,11,Color("09112aae"))
	match e:
		1:
			for j in 6:
				var v = Vector2.UP.rotated(j*TAU/6)
				draw_line(Vector2.ZERO,v*12,c,2,true)
				for signum in [-1,1]:
					draw_line(v*5,v*8+v.orthogonal()*3*signum,c,1.5,true)
		2:
			for i in 3:
				var base = Vector2((i-1)*5,3)
				var tip = base+Vector2(sin(phase+i)*4,-13-6*(i%2))
				draw_colored_polygon(PackedVector2Array([base+Vector2.LEFT*5,tip,base+Vector2.RIGHT*5]),c)
			draw_circle(Vector2(0,3),7,Color("ffb32c"))
			draw_circle(Vector2(0,4),4,Color("fff7bc"))
		3:
			draw_circle(Vector2.ZERO,9,c)
			draw_circle(Vector2(4,-3),8,Color("291346"))
			draw_arc(Vector2.ZERO,13,phase,phase+PI,18,c,2,true)
		4:
			draw_polyline(PackedVector2Array([Vector2(5,-12),Vector2(-6,1),Vector2(5,-1),Vector2(-5,12)]),c,5,true)
			draw_polyline(PackedVector2Array([Vector2(5,-12),Vector2(-6,1),Vector2(5,-1),Vector2(-5,12)]),Color.WHITE,1.6,true)
		5:
			for j in 3:
				var center = Vector2.UP.rotated(j*TAU/3+phase*0.4)*6
				draw_circle(center,5,c)
				draw_circle(center+Vector2(-1,-1),2,Color("27744f"))
	draw_set_transform(Vector2.ZERO)

func draw_elemental_flight():
	if not is_instance_valid(arena):
		return
	var cam = get_viewport().get_camera_3d()
	var phase = clock*7
	for arrow in arena.arrows:
		var bolt = arrow.body
		var p = cam.unproject_position(bolt.position)
		var axis = p.direction_to(cam.unproject_position(bolt.position+bolt.global_basis.z))
		for i in arrow.elements.size():
			var e = arrow.elements[i]
			var c = Color(Powers.COLORS[e])
			var prev = p
			for j in range(1,9):
				var offset = sin(phase+j*0.6+i*2)*4
				if e==4:
					offset = (1 if j%2 else -1)*4
				var tip = p+axis*j*6+axis.orthogonal()*offset
				draw_line(prev,tip,Color(c,1.0-j*0.1),7-j*0.7,true)
				prev = tip
			sigil(p+axis*i*13,e,phase,1.0 if i==0 else 0.65)
	var center = cam.unproject_position(arena.hero.position+Vector3.UP*0.85)
	for id in arena.spells.learned:
		if id>=30 and id<35 and arena.spells.shield>=1:
			var angle = id*TAU/5+clock*0.75
			draw_arc(center,34,angle-0.55,angle+0.55,22,Color(Powers.COLORS[id%5+1]),4,true)
			sigil(center+Vector2.RIGHT.rotated(angle)*34,id%5+1,phase,0.72)
	for f in actors:
		var pos = cam.unproject_position(f.body.position)
		if f.freeze>0 or f.ice>0:
			sigil(pos+Vector2(-15,-12),1,phase,0.76)
		if f.poison>0 or f.get("toxin",0)>0 or f.get("venom",0)>0:
			sigil(pos+Vector2(15,-12),5,phase,0.76)
