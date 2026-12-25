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

static func build(root,stage):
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
			piece(root,Vector3(x*2,-0.18,z*2),Vector3(1.98,0.35,1.98),FLOORS[stage][(x+z)&1])
	for side in [-1,1]:
		piece(root,Vector3(side*7,0,0),Vector3(0.11,0.3,26),GEMS[stage])
		piece(root,Vector3(0,0,side*13),Vector3(14,0.3,0.11),GEMS[stage])
		for z in range(-12,13,4):
			var p = Vector3(side*7,0,z)
			piece(root,p,Vector3(1,1.8,1),"384978",0.35)
			piece(root,p+Vector3.UP,Vector3(0.7,0.25,0.7),"edbb65",0.5)
			piece(root,p+Vector3.UP*1.6,Vector3(0.55,1,0.55),GEMS[stage],0)
	for i in 24:
		var angle = TAU*i/24
		piece(root,Vector3(sin(angle)*3,0,cos(angle)*3),Vector3(0.06,0.02,0.44),GEMS[stage]).rotation.y = angle+PI/2

	for j in 6:
		var angle = TAU*j/6
		var stone = piece(root,Vector3(sin(angle)*3,0.025,cos(angle)*3),Vector3(0.36,0.024,0.36),GEMS[stage])
		stone.rotation.y = angle+PI/4
	return camera

const FLOORS = [["193947","20414c"],["273959","2e4366"],["492734","532f38"],["203f37","23493b"],["312749","3c3057"]]
const GEMS = ["67ebce","a3eaff","ff884b","bcee62","d398ff"]

static func actor(root,kind,stage=0):
	var body = Node3D.new()
	root.add_child(body)
	var hero = kind=="hero"
	var boss = kind=="boss"
	var metal = "ffc862" if hero or boss else "bfc2db"
	var cloth = {"hero":"1bd9bd","scout":"ff6368","tank":"9259c7","boss":"bd345a","runner":"f49044"}[kind]
	var gem = GEMS[stage] if boss else "fff4c8"
	piece(body,Vector3(0,0.02,0),Vector3(1.22,0.025,1.22),"0b1525",0.5)
	var rig = Node3D.new()
	rig.name = "Rig"
	body.add_child(rig)
	for side in [-1,1]:
		var boot = piece(rig,Vector3(side*0.22,0.22,0),Vector3(0.29,0.4,0.42),"25213a")
		boot.name = "Left" if side<0 else "Right"
		piece(rig,Vector3(side*0.49,0.87,-0.06),Vector3(0.42,0.38,0.48),metal,0.32)
		piece(rig,Vector3(side*0.47,0.7,-0.31),Vector3(0.28,0.35,0.38),cloth,0.4)
	piece(rig,Vector3(0,0.64,0),Vector3(0.99,0.65,0.79),cloth,0.33)
	piece(rig,Vector3(0,0.61,0),Vector3(0.94,0.11,0.8),metal,0.48)
	piece(rig,Vector3(0,1.28,0),Vector3(1.02,0.76,0.94),cloth,0.36)
	piece(rig,Vector3(0,1.68,0),Vector3(0.75,0.14,0.69),cloth,0.16)
	piece(rig,Vector3(0,1.29,-0.39),Vector3(0.7,0.4,0.18),"121528")
	for side in [-1,1]:
		piece(rig,Vector3(side*0.16,1.32,-0.5),Vector3(0.17,0.085,0.06),gem).rotation.z = side*0.23
	if hero:
		piece(rig,Vector3(0,0.85,0.52),Vector3(0.95,1.13,0.17),"166d87").rotation.x = -0.55
		piece(rig,Vector3(0,1.69,0.24),Vector3(0.22,0.35,0.95),metal,0.0).rotation.x = 0.8
		for side in [-1,1]:
			piece(rig,Vector3(side*0.44,0.9,-0.82),Vector3(0.96,0.12,0.13),metal).rotation.y = -side*0.43
			piece(rig,Vector3(side*0.4,0.9,-0.49),Vector3(0.88,0.045,0.04),"fff4de").rotation.y = side*0.29
		piece(rig,Vector3(0,0.9,-1.04),Vector3(0.23,0.23,0.23),"84fff2").rotation.y = PI/4
	else:
		for side in [-1,1]:
			piece(rig,Vector3(side*0.44,1.67,0.04),Vector3(0.32,0.75,0.34),metal,0).rotation.z = -side*0.63
		if boss or kind=="tank":
			piece(rig,Vector3(0,0.9,-0.63),Vector3(1.1,0.87,0.16),"342549")
			piece(rig,Vector3(0,0.9,-0.73),Vector3(0.43,0.43,0.09),gem).rotation.z = PI/4
		if boss:
			piece(rig,Vector3(0,1.71,0),Vector3(0.97,0.2,0.97),metal,0.55)
			for j in 5:
				var p = Vector3(sin(j*TAU/5)*0.42,2.02,cos(j*TAU/5)*0.42)
				piece(rig,p,Vector3(0.28,0.55,0.28),gem,0)
	body.scale = Vector3.ONE*{"hero":1.12,"boss":1.65,"runner":0.77,"scout":0.92,"tank":1.18}[kind]
	return body

static func walk(body,phase,stride):
	var rig = body.get_node("Rig")
	var swing = sin(phase)*stride
	rig.rotation.z = swing*0.065
	rig.position.y = absf(swing)*0.085
	rig.get_node("Left").position.z = swing*0.23
	rig.get_node("Right").position.z = -swing*0.23

static func promote(hero,level):
	var rig = hero.get_node("Rig")
	if level in [5,10,15,20,25]:
		var i = int(level/5.0)-1
		var offset = (i-2)*0.32
		piece(rig,Vector3(offset,1.95-absf(offset)*0.38,0.38),Vector3(0.19,0.23,0.19),GEMS[i]).rotation.z = PI/4
	if level in [10,20]:
		for side in [-1,1]:
			var pos = Vector3(side*0.65,1.12 if level==10 else 1.35,0.42)
			piece(rig,pos,Vector3(0.35,0.92,0.25),"efc678" if level==20 else "69dce1",0.0).rotation.z = -side*0.94
