extends RefCounted

# Bake a unique 512 x 960 floor at arena load. No per-frame texture work.
const Biome = preload("res://biome.gd")
static func build(root,stage):
	var img = Image.create(512,960,false,Image.FORMAT_RGB8)
	var noise = FastNoiseLite.new()
	noise.seed = 870+stage
	noise.frequency = 0.009
	noise.fractal_octaves = 4
	var grain = noise.get_image(512,960)
	grain.convert(Image.FORMAT_L8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 801+stage
	var base = Color(Biome.BASE[stage])
	var accent = Color(Biome.ACCENT[stage])
	var colors = PackedColorArray()
	for i in 256:
		var t = i/255.0
		var c = base.darkened(0.33).lerp(base.lightened(0.09),t)
		match stage:
			0: c = c.lerp(Color("6f9143"),smoothstep(0.53,0.82,t)*0.42)
			1: c = c.lerp(accent,smoothstep(0.7,0.91,t)*0.36)
			2: c = c.lerp(Color("e86027"),smoothstep(0.79,0.94,t)*0.62)
			3: c = c.lerp(Color("718a28"),smoothstep(0.58,0.8,t)*0.55)
			4: c = c.lerp(Color("794989"),smoothstep(0.58,0.89,t)*0.55)
		colors.append(c)
	var bytes = grain.get_data()
	for y in 960:
		for x in 512:
			var v = bytes[y*512+x]
			var tint = colors[v]
			if stage in [1,2,4]:
				var seam = (x+((y/78)%2)*52)%104
				if seam<2 or y%78<2:
					tint = tint.darkened(0.27)
				elif seam==2 or y%78==2:
					tint = tint.lightened(0.06)
			img.set_pixel(x,y,tint)
	for i in 1150:
		var x = rng.randi_range(6,505)
		var y = rng.randi_range(6,953)
		var tint = img.get_pixel(x,y).lerp(accent,rng.randf_range(0.07,0.25))
		img.fill_rect(Rect2i(x,y,2,4 if stage in [0,3] else 2),tint)
		if stage in [0,3]:
			img.fill_rect(Rect2i(x+2,y+2,2,3),tint)
	if stage in [1,2]:
		for j in 32:
			var p = Vector2(rng.randi_range(0,511),rng.randi_range(0,959))
			var dir = Vector2.RIGHT.rotated(rng.randf()*TAU)
			for n in 7:
				var step = dir.rotated(rng.randf_range(-0.88,0.88))
				for k in 13:
					p += step
					if Rect2(1,1,509,957).has_point(p):
						img.fill_rect(Rect2i(Vector2i(p),Vector2i(2,2)),base.lerp(accent,0.42))
	img.generate_mipmaps()
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.name = "Ground"
	floor_mesh.mesh = PlaneMesh.new()
	floor_mesh.mesh.size = Vector2(14,26)
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	floor_mesh.material_override = mat
	root.add_child(floor_mesh)
