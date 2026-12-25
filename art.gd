extends RefCounted

static func piece(parent, pos, dimensions, tint, top=-1.0):
	var part = MeshInstance3D.new()
	if top < 0:
		part.mesh = BoxMesh.new()
	else:
		var cylinder = CylinderMesh.new()
		cylinder.radial_segments = 8
		cylinder.top_radius = top
		cylinder.bottom_radius = 0.5
		cylinder.height = 1
		part.mesh = cylinder
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mat.emission_enabled = true
	mat.emission = Color(tint) * 0.35
	part.material_override = mat
	parent.add_child(part)
	part.position = pos
	part.scale = dimensions
	return part

static func build(root):
	var camera = Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 28
	camera.position = Vector3(0,24,14)
	camera.look_at(Vector3.ZERO)
	var sun = DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-55,-30,0)
	sun.shadow_enabled = true
	for x in range(-3,4):
		for z in range(-6,7):
			piece(root,Vector3(x*2,-0.18,z*2),Vector3(1.98,0.35,1.98),["23364c","273d54"][(x+z)&1])
	for side in [-1,1]:
		piece(root,Vector3(side*7,0,0),Vector3(0.11,0.3,26),"55cfca")
		piece(root,Vector3(0,0,side*13),Vector3(14,0.3,0.11),"55cfca")
		for z in range(-12,13,4):
			var p = Vector3(side*7,0,z)
			piece(root,p,Vector3(1,1.8,1),"384978",0.35)
			piece(root,p+Vector3.UP,Vector3(0.7,0.25,0.7),"edbb65",0.5)
			piece(root,p+Vector3.UP*1.6,Vector3(0.55,1,0.55),"68ffff",0)
	for i in 24:
		var angle = TAU*i/24
		piece(root,Vector3(sin(angle)*3,0,cos(angle)*3),Vector3(0.06,0.02,0.44),"487988").rotation.y = angle+PI/2

static func actor(root, hero):
	var body = Node3D.new()
	root.add_child(body)
	var tint = "23cdc4" if hero else "ed4266"
	piece(body,Vector3(0,0.02,0),Vector3(1.15,0.03,1.15),"10182b",0.5)
	piece(body,Vector3(0,0.55,0),Vector3(1,0.92,1),tint,0.28)
	piece(body,Vector3(0,1.1,0),Vector3(0.86,0.68,0.86),"17536a" if hero else "9b244c",0.4)
	piece(body,Vector3(0,1.14,-0.39),Vector3(0.55,0.14,0.1),"fff2a1")
	for side in [-1,1]:
		if hero:
			piece(body,Vector3(side*0.36,0.8,-0.6),Vector3(0.82,0.1,0.1),"ffc451").rotation.y = -side*0.48
		else:
			piece(body,Vector3(side*0.3,1.52,0),Vector3(0.28,0.56,0.28),"ff9561",0).rotation.z = -side*0.48
	return body
