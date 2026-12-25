extends RefCounted

const Map = preload("res://biome.gd")

# The painting sits behind the entire 3D world, parallel to the camera.
# Projecting it onto a horizontal plane would tilt the painted perspective twice.
static func build(camera,stage):
	var texture = load(Map.path(stage)) as Texture2D
	assert(texture != null)
	var image = MeshInstance3D.new()
	image.name = "Painting"
	image.mesh = QuadMesh.new()
	var ratio = float(texture.get_width())/texture.get_height()
	var height = maxf(Map.HEIGHT,Map.HEIGHT*Map.VIEW.aspect()/ratio)
	image.mesh.size = Vector2(height*ratio,height)
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.material_override = material
	image.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(image)
	image.position.z = -60
