extends Control

const Icons = preload("res://skill_icons.gd")
var pickups = {}
var atlas

func draw_pickup(id,p,c,age):
	if not pickups.has(id):
		if not atlas:
			atlas = Icons.texture()
		pickups[id] = Icons.icon(atlas,id)
	var rect = Rect2(p-Vector2(16,16),Vector2(32,32))
	draw_rect(rect.grow(2),c)
	draw_texture_rect(pickups[id],rect,false)
	draw_line(p+Vector2(-16,21),p+Vector2(16-32*age/9,21),c,3)

func shard(p,v,length_px,w,c):
	var side = v.orthogonal()*w
	draw_colored_polygon(PackedVector2Array([p+side,p+v*length_px,p-side,p-v*w]),c)
	draw_line(p,p+v*length_px,Color(Color.WHITE,c.a*0.8),1.2,true)

func bolt_line(a,b,c,width,phase):
	var normal = a.direction_to(b).orthogonal()
	var last = a
	for j in range(1,9):
		var point = a.lerp(b,j/8.0)
		if j<8:
			point += normal*sin(phase+j*2.6)*7
		draw_line(last,point,c,width,true)
		draw_line(last,point,Color(Color.WHITE,c.a),1.2,true)
		last = point

func draw_trail(e,p,v,time,c):
	var n = v.orthogonal()
	match e:
		1:
			for j in 4:
				shard(p+v*j*8,-v,8,3-j*0.6,c)
		2:
			for j in 8:
				var at = p+v*j*4+n*sin(j+time*18)*j*0.55
				draw_circle(at,6-j*0.7,Color("ffdb61") if j<2 else c)
		3:
			for side in [-1,1]:
				for j in 10:
					draw_circle(p+v*j*3+n*sin(time*12+j*0.65)*6*side,3-j*0.2,c)
		4: bolt_line(p,p+v*35,c,3,time*25)
		5:
			for j in 6:
				draw_circle(p+v*j*6+n*cos(time*7+j*3)*j*1.5,4-j*0.43,c)

func draw_bolt(id,p,v,time,c):
	var n = v.orthogonal()
	match id:
		6: shard(p,-v,14,4,c)
		7:
			for j in 3:
				draw_line(p+n*(j-1)*4,p+n*(j-1)*4+v*(30-j*5),c,2,true)
		8:
			draw_polyline(PackedVector2Array([p+v*12+n*7,p,p+v*12-n*7]),c,3,true)
		9: bolt_line(p,p+v*22,c,3,time*8)
		10: draw_arc(p,8,time*16,time*16+4.8,17,c,3,true)
		15,16,17,18,19:
			draw_trail(id-14,p,v,time,c)
			match id:
				15: shard(p,-v,18,6,c)
				16: draw_circle(p,7,Color("fff5ab"))
				17: draw_arc(p,10,v.angle()+1,v.angle()+5.2,20,c,5,true)
				18: bolt_line(p,p-v*18,c,5,time*19)
				19: shard(p,-v,9,8,c)
		25:
			for j in [-1,1]:
				shard(p+n*4*j,-v.rotated(j*0.18),11,3,c)
		26:
			for j in 5:
				draw_circle(p+v*4*j+n*sin(j+time*20)*3,5-j,c)
		27:
			for j in [-1,1]:
				draw_arc(p+n*4*j,7,v.angle()+1.4,v.angle()+4.9,12,c,2,true)
		28: bolt_line(p,p+v*23,c,3,time*33)
		29:
			for j in 3:
				shard(p+v*j*7,n.rotated(j*2+time*10),7,3,c)
		35:
			draw_trail(2,p,v,time,c)
			draw_circle(p,12,c)
			draw_circle(p,7,Color("fff6a3"))
		37:
			shard(p,-v,17,5,c)
			draw_line(p,p+v*24,c,3,true)
		45:
			for j in 4:
				shard(p+v*j*7+n*sin(time*10+j)*5,-v,9,5-j,c)
		47:
			for j in [-1,1]:
				draw_line(p,p+v*34+n*j*7,c,4,true)

func draw_companion(id,p,center,time,c):
	var v = center.direction_to(p)
	var n = v.orthogonal()
	var angle = v.angle()
	match id:
		20:
			for j in [-1,0,1]:
				shard(p+n*j*9,v.rotated(j*0.4),17-abs(j)*5,5,c)
		21:
			for j in 9:
				draw_circle(center+v.rotated(-j*0.09)*p.distance_to(center),10-j,Color("ffe173") if j<2 else c)
		22:
			for j in 3:
				draw_arc(p,14-j*3,angle+j*0.4,angle+3.1+j*0.4,18,c,2,true)
		23: bolt_line(p-n*21,p+n*21,c,5,time*30)
		24:
			for j in 5:
				shard(p,Vector2.UP.rotated(time*6+j*TAU/5),15,4,c)
		_:
			p.y += sin(time*5+id)*5
			match id:
				25:
					for j in [-1,1]:
						shard(p,Vector2(j,-0.8).normalized(),19,6,c)
				26:
					for j in [-1,0,1]:
						shard(p+Vector2(j*5,0),Vector2.UP.rotated(sin(time*9+j)*0.25),17-j*j*6,5,c)
				27:
					for j in [-1,1]:
						draw_arc(p+Vector2(j*10,-3),9,0,PI,12,c,6,true)
				28:
					for j in [-1,1]:
						bolt_line(p,p+Vector2(j*20,-8),c,3,time*14)
				29:
					for j in 4:
						draw_circle(p+Vector2.UP.rotated(j*1.57+time)*10,5,c)
			draw_circle(p,9,c)
			draw_circle(p,7,Color("161328"))
			for j in [-1,1]:
				draw_circle(p+Vector2(j*3,0),2,Color.WHITE)

func draw_guard(id,p,time,c):
	var v = Vector2.UP.rotated((id-30)*TAU/5+0.25*sin(time*2))
	var n = v.orthogonal()
	var at = p+v*33
	match id:
		30:
			for j in [-1,0,1]:
				shard(at+n*j*9,v,11-j*j*4,5,c)
		31:
			for j in 6:
				shard(at+n*(j-2.5)*5,v,9+sin(time*11+j)*5,4,c)
		32: draw_arc(p,35,v.angle()-0.45,v.angle()+0.45,24,c,7,true)
		33: bolt_line(at-n*17,at+n*17,c,4,time*23)
		34:
			draw_line(at-n*16,at+n*16,c,3,true)
			for j in [-1,1]:
				shard(at+n*j*8,v.rotated(j*0.5),11,4,c)

func draw_cast(id,p,source,c,t):
	var fade = 1.0-t
	var v = source.direction_to(p)
	if v.is_zero_approx():
		v = Vector2.UP
	var n = v.orthogonal()
	var extent = sqrt(t)
	match id:
		6: shard(p,v,22*fade,5,c)
		7:
			for j in 3:
				draw_line(p+n*(j-1)*8,p+n*(j-1)*8+v*(26-j*5)*extent,c,3,true)
		8:
			for j in [-1,1]:
				shard(p,v.rotated(j*0.7),21*extent,4,c)
		9: bolt_line(p-n*15,p+n*15,c,3,t*8)
		10: draw_arc(p,18*extent,t*6,t*6+PI,16,c,3,true)
		13:
			for j in 4:
				var ray = Vector2.UP.rotated(j*PI/2)
				shard(p+ray*9,ray,23*fade,3,c)
		14:
			for j in 3:
				draw_arc(p+Vector2(t*42-j*8,0),17,2,4.5,16,Color("8cfaff",fade),3,true)
		15,16,17,18,19:
			for j in 5:
				var ray = Vector2.UP.rotated(TAU*j/5)
				draw_trail(id-14,p+ray*extent*29,-ray,t,c)
		20,21,22,23,24:
			draw_companion(id,p+n*28*t,source,t*4,c)
		25,26,27,28,29:
			for j in [-1,1]:
				draw_trail(id-24,p+Vector2(16*j,-32)*t,Vector2.DOWN,t,c)
		30,31,32,33,34:
			draw_trail(id-29,source.lerp(p,extent),-v,t,c)
		35:
			var head = p
			draw_circle(head,16*fade,c)
			draw_circle(head,10*fade,Color("ffef94",fade))
			if t>0.3:
				for j in 9:
					var ray = Vector2.UP.rotated(j*TAU/9)
					shard(p+ray*20*(t-0.3),ray,42*fade,6,c)
		36:
			for j in [-1,0,1]:
				draw_arc(p+Vector2(j*26,-9),81,-2.9+t*2.3,0.1+t*2.3,38,c,9*fade+1,true)
		37:
			for j in 5:
				var ice = Vector2.UP.rotated((j-2)*0.48)
				shard(p+ice*18*t,ice,23*fade,4,c)
		38:
			for j in 12:
				var a = TAU*j/12+t*3
				var radius = 135*extent
				draw_arc(p,radius,a,a+0.44,12,c,5,true)
				shard(p+Vector2.RIGHT.rotated(a)*radius,Vector2.RIGHT.rotated(a+0.6),16,6,c)
		39:
			for j in 80:
				var at = Vector2(fposmod(j*127-t*165,540),135+fposmod(j*91+t*370,705))
				draw_line(at,at+Vector2(-9,22),c,2,true)
		40:
			bolt_line(p+Vector2(-32,-245),p,c,8*fade+1,t*27)
			bolt_line(p+Vector2(-16,-110),p+Vector2(34,-54),c,3,t*28)
		41:
			for j in 14:
				var dir = Vector2.UP.rotated(j*TAU/14)
				bolt_line(p+dir*extent*80,p+dir*extent*166,c,4,t*12+j)
		42:
			for j in 7:
				var at = p+Vector2((j-3)*10,20)
				bolt_line(at,at+Vector2(0,-(80-j*j)*extent),c,3,t*23+j)
		43:
			for j in [-1,0,1]:
				shard(p+Vector2(j*14,16),Vector2.UP.rotated(-j*0.28),48*sin(t*PI),7,c)
		44:
			for j in 10:
				draw_circle(p+Vector2(sin(j*12)*27*t,55*t*t-65*t*(j%4)*0.5),6*fade,c)
		45:
			for j in 4:
				var ray = Vector2.RIGHT.rotated(t*4+j*PI/2)
				shard(p+ray*24*fade,-ray,14,4,c)
		46:
			draw_line(p,source,Color(c,0.3*fade),31,true)
			draw_line(p,source,c,13*fade+1,true)
			draw_line(p,source,Color(Color.WHITE,fade),3,true)
		47:
			for j in [-1,1]:
				draw_line(p+n*j*19-v*14,p-n*j*19+v*14,c,6*fade+1,true)
		48:
			for j in 8:
				var ray = Vector2.RIGHT.rotated(j*TAU/8)
				draw_circle(p+ray*31*t,10*fade,Color(Color.WHITE,fade))
