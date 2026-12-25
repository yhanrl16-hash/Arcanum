extends RefCounted

const Map = preload("res://biome.gd")

static func texture_for(stage):
	var path = Map.path(stage)
	if ResourceLoader.exists(path):
		var imported = load(path) as Texture2D
		if imported:
			return imported
	# A fresh checkout can run before the editor creates its import cache.
	if FileAccess.file_exists(path):
		var raw = Image.new()
		if raw.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) == OK:
			return ImageTexture.create_from_image(raw)
	push_error("Fundo indisponível: " + path)
	return null

static func build(camera,stage):
	# Render just the painting before the 3D actors, independently of mesh culling.
	var env = Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -10
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cedaff")
	env.ambient_light_energy = 0.42
	camera.environment = env
	var layer = CanvasLayer.new()
	layer.name = "Scenery"
	layer.layer = -10
	camera.add_child(layer)
	var image = TextureRect.new()
	image.name = "Painting"
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.texture = texture_for(stage)
	layer.add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
