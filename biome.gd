extends RefCounted

# Feet positions in the reference 540 x 960 viewport, after aspect-fill cropping.
# The corner bevels protect the stairs, trees, braziers and throne.
const MAPS = [
	["bosque", 174.0, 186.0, 745.0, 47.0, 0.80],
	["gelo",   168.0, 211.0, 672.0, 42.0, 0.74],
	["forja",  176.0, 198.0, 742.0, 46.0, 0.77],
	["jardim", 149.0, 217.0, 724.0, 36.0, 0.71],
	["trono",  159.0, 242.0, 727.0, 33.0, 0.75],
]
const HEIGHT = 34.5
const VIEW = Vector2(540,960)
const CENTER = VIEW/2.0
const EYE = Vector3(0,24,14)
const RELATIVE = {"hero":1.12,"boss":1.65,"runner":0.77,"scout":0.92,"tank":1.18,"archer":0.97,"charger":1.05}

static func path(stage):
	return "res://maps/%s.webp" % MAPS[stage][0]

static func scale_for(stage,kind):
	return MAPS[stage][5]*RELATIVE[kind]

static func to_pixels(pos):
	return CENTER+Vector2(pos.x,pos.z*EYE.normalized().y)*VIEW.y/HEIGHT

static func to_world(pixel):
	var delta = (pixel-CENTER)*HEIGHT/VIEW.y
	return Vector3(delta.x,0,delta.y/EYE.normalized().y)

static func limit(stage,pos):
	var spec = MAPS[stage]
	var p = to_pixels(pos)
	p.y = clampf(p.y,spec[2],spec[3])
	var cut = maxf(0,spec[4]-minf(p.y-spec[2],spec[3]-p.y))
	var width = spec[1]-cut
	p.x = clampf(p.x,CENTER.x-width,CENTER.x+width)
	return to_world(p)

# 0 north, 1 east, 2 south, 3 west. Stay inside the beveled corners.
static func spawn_at(stage,side,offset):
	var spec = MAPS[stage]
	var point = Vector2(CENTER.x,(spec[2]+spec[3])*0.5)
	if side%2==0:
		point.x += (spec[1]-spec[4]+10)*offset
		point.y = spec[2]+12 if side==0 else spec[3]-12
	else:
		point.x += (spec[1]-12)*(1 if side==1 else -1)
		point.y += ((spec[3]-spec[2])*0.5-spec[4]-8)*offset
	return to_world(point)

static func safe_entry(stage,side,hero):
	var best = Vector3.ZERO
	var farthest = -1.0
	for offset in [randf_range(-1,1),-1.0,1.0]:
		var point = spawn_at(stage,side,offset)
		var distance = point.distance_to(hero)
		if distance>=4.0:
			return point
		if distance>farthest:
			best = point
			farthest = distance
	return best
