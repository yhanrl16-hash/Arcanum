extends RefCounted

static func texture():
	var path = "res://skills.webp"
	if ResourceLoader.exists(path):
		return load(path)
	var image = Image.new()
	var error = image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
	if error!=OK:
		push_error("Falha ao abrir o grimório de ícones")
		return null
	return ImageTexture.create_from_image(image)
