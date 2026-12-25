extends Control

const Powers = preload("res://powers.gd")
var bursts = []
var numbers = []
var actors = []
var danger = []
var orbs = []
var rewards = []

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func flash(kind, origin, destination, duration):
	var camera = get_viewport().get_camera_3d()
	bursts.append({"kind":kind,"start":camera.unproject_position(origin),
		"end":camera.unproject_position(destination),"age":0.0,"duration":duration})
	queue_redraw()

func impact(enemy, hero, ranks, links):
	var point = enemy.position+Vector3.UP
	for i in 6:
		if ranks[i]==0 and i!=0:
			continue
		var dest = point
		if i==3:
			dest = hero.position+Vector3.UP
		if i==4:
			for link in links:
				flash(4,point,link+Vector3.UP,0.22)
			continue
		flash(i,point,dest,[0.19,0.46,0.38,0.47,0.22,0.58][i])

func advance(dt):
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
	for fx in bursts:
		var t = fx.age/fx.duration
		var p = fx.start
		var c = Color(Color(Powers.COLORS[fx.kind%6]),1.0-t*t)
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
				draw_arc(p,85*sqrt(t),0,TAU,48,c,7-6*t,true)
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
	draw_combat()

func number(body,value,kind,critical=false):
	var pos = get_viewport().get_camera_3d().unproject_position(body.position+Vector3.UP*1.4)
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
	for zone in danger:
		var pos = camera.unproject_position(zone.point)
		var radius = zone.radius*get_viewport_rect().size.y/camera.size
		draw_set_transform(pos,0,Vector2(1,0.864))
		draw_circle(Vector2.ZERO,radius,Color("ff354532"))
		draw_arc(Vector2.ZERO,radius,0,TAU,48,Color("ff705d"),3,true)
		draw_circle(Vector2.ZERO,radius*clampf(1-zone.time/zone.duration,0,1),Color("ff554468"))
		draw_set_transform(Vector2.ZERO)
	for foe in actors:
		var boss = foe.kind=="boss"
		var pos = camera.unproject_position(foe.body.position)-Vector2(20,73 if boss else 45)
		pos.y = maxf(119,pos.y)
		var tint = Color("ff8c68" if boss else "ffc58b")
		var state = ""
		if foe.ice>0:
			tint = Color("82edff")
			state = " *"
		if foe.poison>0:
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
