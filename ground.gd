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
	# Keep scenery in the same depth buffer as the characters. No fullscreen UI overlay.
	var painting = Sprite3D.new()
	painting.name = "Painting"
	painting.texture = texture_for(stage)
	if not painting.texture:
		painting.free()
		return
	painting.shaded = false
	painting.transparent = false
	painting.double_sided = true
	painting.no_depth_test = false
	painting.position.z = -60
	painting.pixel_size = maxf(Map.HEIGHT / painting.texture.get_height(),
		Map.HEIGHT * Map.VIEW.aspect() / painting.texture.get_width())
	camera.add_child(painting)
