extends RefCounted

# Shared geometry for the perimeter. Local RNG never changes combat or card draws.
const BASE = ["234737","355a73","452e31","253b36","2d2546"]
const ACCENT = ["96e68c","b1ecff","ff9145","caf061","d1a0ff"]
var rng = RandomNumberGenerator.new()
var mesh_builder = SurfaceTool.new()
var stage = 0

func face(a,b,c,tint):
	var normal = (b-a).cross(c-a).normalized()
	var light = 0.72 + 0.28*absf(normal.dot(Vector3(-0.5,0.8,0.3)))
	mesh_builder.set_color(Color(tint).darkened(1-light))
	for point in [a,b,c]:
		mesh_builder.add_vertex(point)

func cone(p,r,h,top,tint,lean=Vector3.ZERO,sides=7):
	var q = p+Vector3.UP*h+lean
	for i in sides:
		var u = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/sides)
		var v = Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/sides)
		face(p+u*r,p+v*r,q+u*top,tint)
		if top>0:
			face(q+u*top,p+v*r,q+v*top,tint)
			face(q+u*top,q+v*top,q,Color(tint).lightened(0.09))

func crown(p,r,tint):
	cone(p,r*0.6,r*0.52,r,tint)
	cone(p+Vector3.UP*r*0.52,r,r*0.7,r*0.42,Color(tint).lightened(0.09))

func landmark(p,s):
	var up = Vector3.UP*s
	var side = Vector3.FORWARD*s
	cone(p,0.94*s,0.1,0.8*s,"142332")
	match stage:
		0:
			cone(p,0.38*s,1.85*s,0.18*s,"8f593b")
			for j in [-1,1]:
				cone(p+up*0.65,0.16*s,0.75*s,0.07*s,"b67946",side*j*0.68)
				crown(p+up*1.25+side*j*0.65,0.76*s,"27865c" if j==1 else "41a661")
			crown(p+up*1.85,0.86*s,"7fc74f")
		1:
			cone(p,0.22*s,s,0.16*s,"675864")
			for j in 3:
				var r = (0.96-0.17*j)*s
				var start = p+up*(0.48+0.63*j)
				cone(start,r,1.33*s,0,"23718a")
				cone(start+up*0.31,r*0.81,1.12*s,0,"d2f5ff")
		2:
			for j in [-1,0,1]:
				var h = s*(2.3-abs(j)*1.2)
				var pos = p+side*0.71*j
				cone(pos,0.56*s,h,0.43*s,"393444",Vector3.ZERO,6)
				cone(pos+Vector3.UP*h,0.4*s,0.09,0.36*s,"ff6823")
				cone(pos+Vector3.UP*(h+0.1),0.23*s,s*0.78,0,"ffbb47",side*0.2)
		3:
			cone(p,0.31*s,1.22*s,0.21*s,"694774",side*0.4)
			cone(p+up*1.22+side*0.4,0.21*s,1.06*s,0.08*s,"9767a3",-side*0.68)
			for j in [-1,1]:
				var stem = p+side*j*0.69
				cone(stem,0.15*s,0.85*s,0.1*s,"bbdc73")
				cone(stem+up*0.85,0.59*s,0.42*s,0.2*s,"c35dce")
			crown(p+up*1.99-side*0.28,0.81*s,"a5c936")
		4:
			cone(p,0.71*s,0.42*s,0.63*s,"8c6cb9")
			cone(p+up*0.42,0.55*s,1.48*s,0.4*s,"453861")
			cone(p+up*1.9,0.46*s,0.15*s,0.48*s,"efc47a")
			cone(p+up*2.21,0,0.47*s,0.34*s,"a07afb",Vector3.ZERO,5)
			cone(p+up*2.68,0.34*s,0.62*s,0,"e1b3ff",Vector3.ZERO,5)

func build(root,index):
	stage = index
	rng.seed = 530+stage
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	crest()
	for sign_x in [-1,1]:
		for j in 9:
			var p = Vector3(7.78*sign_x,0,-11.4+j*2.96+rng.randf_range(-0.24,0.24))
			landmark(p,rng.randf_range(0.82,1.12))
		for j in 66:
			var p = Vector3(sign_x*rng.randf_range(6.9,8.9),0,rng.randf_range(-13.4,13.4))
			var r = rng.randf_range(0.12,0.38)
			cone(p,r,r*1.2,r*0.6,Color(BASE[stage]).lightened(rng.randf_range(0.04,0.25)),Vector3.ZERO,5)
			if j%2==0:
				cone(p,r*0.47,r*3,0,ACCENT[stage],Vector3(0,0,r),4)
		for j in 12:
			var p = Vector3(-6.6+j*1.2,0,sign_x*13.8)
			cone(p,0.76,0.4,0.54,Color(BASE[stage]).lightened(0.14),Vector3.ZERO,6)
			cone(p+Vector3.UP*0.4,0.19,0.42,0,ACCENT[stage])
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var border = MeshInstance3D.new()
	border.name = "Scenery"
	border.mesh = mesh_builder.commit()
	border.material_override = mat
	root.add_child(border)

# Flat inlays under the combatants, without blocking movement.
func line(a,b,width,tint):
	var offset = (b-a).normalized().cross(Vector3.UP)*width
	face(a-offset,a+offset,b+offset,tint)
	face(a-offset,b+offset,b-offset,tint)

func crest():
	var center = Vector3(0,0.014,0)
	var tint = Color(BASE[stage]).lerp(Color(ACCENT[stage]),0.47)
	var count = [5,6,3,8,12][stage]
	for j in count:
		var dir = Vector3.FORWARD.rotated(Vector3.UP,TAU*j/count)
		var across = dir.cross(Vector3.UP)
		var tip = center+dir*2.48
		match stage:
			0,3:
				var middle = center+dir*1.58
				for side in [-1,1]:
					var bend = middle+across*0.52*side
					line(center+dir*0.5,bend,0.038,tint)
					line(bend,tip,0.038,tint)
				line(center+dir*0.5,middle+dir*0.38,0.045,tint)
			1:
				line(center,tip,0.05,tint)
				for side in [-1,1]:
					line(center+dir*1.48,center+dir*1.98+across*side*0.55,0.045,tint)
			2:
				line(tip,center+dir.rotated(Vector3.UP,TAU/3)*2.48,0.072,tint)
				line(center-dir*1.84,center-dir*0.81+across*0.56,0.07,tint)
			4:
				var r = 2.58 if j%2==0 else 1.88
				for side in [-1,1]:
					line(center+dir*r,center+dir.rotated(Vector3.UP,side*TAU/24)*1.2,0.041,tint)
