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

static func icon(sheet,id):
	var crop = AtlasTexture.new()
	crop.atlas = sheet
	# Boundaries measured on the artwork, including the taller final row.
	var row = floori(id/7.0)
	var col = id%7
	var x = [0,93,183,275,366,457,549,640]
	if row==0:
		x = [0,103,193,278,366,457,549,640]
	var y = [0,90,177,260,344,427,514,626]
	var scale_px = sheet.get_size()/640.0
	var origin = Vector2(x[col],y[row])*scale_px
	var end = Vector2(x[col+1],y[row+1])*scale_px
	crop.region = Rect2(origin,end-origin).grow(-4)
	crop.filter_clip = true
	return crop

