extends Control

const Powers = preload("res://powers.gd")
var bursts = []

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func flash(kind, origin, destination, duration):
	var camera = get_viewport().get_camera_3d()
	bursts.append({"kind":kind,"start":camera.unproject_position(origin),
		"end":camera.unproject_position(destination),"age":0.0,"duration":duration})
	queue_redraw()

func impact(enemy, hero, ranks, chain):
	var point = enemy.position+Vector3.UP
	for i in 6:
		if ranks[i]==0 and i!=0:
			continue
		var dest = point
		if i==3:
			dest = hero.position+Vector3.UP
		if i==4:
			dest = chain.position+Vector3.UP if chain else point+Vector3.UP*3
		flash(i,point,dest,[0.19,0.46,0.38,0.47,0.22,0.58][i])

func advance(dt):
	if bursts.is_empty():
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
				draw_arc(p,96*sqrt(t),0,TAU,48,c,7-6*t,true)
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
