extends RefCounted

const Map = preload("res://biome.gd")
const FLAT = Vector3(1,0,1)

static func prepare(shot,slot):
	var id = shot.skill
	var missile = id in range(15,20) or id==45
	if not missile and id not in range(25,30) and id!=47:
		return
	shot.age = 0.0
	shot.life = 4.5 if missile else 2.0
	shot.orbit = (0.68+slot*0.065 if id==45 else 0.48) if missile else 0.0
	shot.search = shot.orbit+randf_range(0.32,0.74) if missile else 0.0
	shot.phase = slot*TAU/4 if id==45 else randf()*TAU
	shot.side = 1 if slot%2==0 else -1
	shot.turn = 0.0
	shot.heading = Vector3.RIGHT.rotated(Vector3.UP,shot.phase)
	shot.trail = []

static func orbit_offset(shot):
	var angle = shot.phase+shot.side*shot.age*10
	var radius = 1.85*smoothstep(0.0,0.18,shot.age)
	return Vector3(cos(angle),0,0.48*sin(angle)).rotated(Vector3.UP,shot.phase*0.5)*radius

static func steer(arena,shot,pos,dt):
	if shot.age<shot.search:
		shot.turn -= dt
		if shot.turn<=0:
			shot.turn = randf_range(0.17,0.32)
			shot.waypoint = Map.limit(arena.stage,pos+shot.heading.rotated(Vector3.UP,randf_range(-1.35,1.35))*4)
		if pos.distance_to(shot.waypoint)<0.3:
			shot.waypoint = Vector3.ZERO
		var angle = shot.heading.signed_angle_to(pos.direction_to(shot.waypoint),Vector3.UP)
		shot.heading = shot.heading.rotated(Vector3.UP,clampf(angle,-8*dt,8*dt))
		return pos+shot.heading*dt*9
	if shot.target==null or shot.target.hp<=0:
		var pool = arena.spells.targets(arena,pos)
		if pool.is_empty():
			return pos+shot.heading*dt*6
		shot.target = pool[0]
	var goal = shot.target.body.position*FLAT
	var bend = 0.0
	var speed = 19.0
	var t = shot.age-shot.search
	match shot.skill:
		15,25: bend = 0.65*sin(t*16) # Lâmina ondulante
		16,26:
			bend = 0.88*exp(-4*t)
			speed = minf(29,11+50*t)
		17,27: bend = -0.98*cos(t*7)
		18,28: bend = 0.62 if floori(t*15)%2==0 else -0.62
		19,29: bend = 0.95*sin(t*11+shot.phase)
		45: bend = shot.side*0.55*exp(-3*t)
		47: bend = shot.side*1.08*exp(-5*t)
	var distance = pos.distance_to(goal)
	shot.heading = pos.direction_to(goal).rotated(Vector3.UP,bend*smoothstep(0.0,2.5,distance))
	return pos+shot.heading*minf(distance,speed*dt)

# Test the whole swept segment so a fast shot cannot skip a nearby enemy.
static func advance(arena,shot,dt):
	shot.age += dt
	var bolt = shot.body
	var start = bolt.position*FLAT
	var point
	var height = arena.hero.scale.x
	if shot.age<shot.orbit:
		var center = arena.hero.position
		var offset = orbit_offset(shot)
		# Shift the ellipse inward near walls to keep the four paths distinct.
		var rim = center+center.normalized()*2.2
		center += (Map.limit(arena.stage,rim)-rim)*smoothstep(0.0,0.18,shot.age)
		point = center+offset
		height += 0.32*sin(shot.age*10+shot.phase)
		shot.heading = start.direction_to(point)
	else:
		point = steer(arena,shot,start,dt)
	var end = Map.limit(arena.stage,point)
	if not point.is_equal_approx(end):
		shot.heading = shot.heading.bounce((point-end).normalized())
		shot.turn = 0.0
	shot.trail.append(bolt.position)
	if shot.trail.size()>9:
		shot.trail.pop_front()
	bolt.position = end+Vector3.UP*height
	if start.distance_squared_to(end)>0.00001:
		bolt.look_at(bolt.position+end-start)
	if shot.age<shot.orbit:
		return null
	var hit = null
	var first = INF
	for foe in arena.foes:
		if foe.hp<=0:
			continue
		var center = foe.body.position*FLAT
		var nearest = Geometry3D.get_closest_point_to_segment(center,start,end)
		var travel = start.distance_squared_to(nearest)
		if travel<first and nearest.distance_to(center)<=0.38+0.24*foe.body.scale.x:
			first = travel
			hit = foe
	return hit
