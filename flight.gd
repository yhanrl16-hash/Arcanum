extends RefCounted

const Map = preload("res://biome.gd")
const FLOOR = Vector3(1,0,1)
enum Phase { ORBIT, ROAM, SEEK, CURVE }

var phase = Phase.CURVE
var age = 0.0
var origin: Vector3
var heading: Vector3
var lateral: Vector3
var turn = 0.0
var orbit_end = 0.0
var roam_end = 0.0
var next_turn = 0.0
var duration = 0.0
var seed_angle = 0.0
var lane = 0
var trail = []
var rng = RandomNumberGenerator.new()

static func supports(id):
	return id in [6,7,9,15,16,17,18,19,25,26,27,28,29,35,37,45,47]

func _init(arrow,sequence,slot):
	origin = arrow.body.position
	lane = slot
	# Keep trajectory randomness independent of the card draw and enemy spawn RNG.
	rng.seed = sequence
	seed_angle = rng.randf_range(0,TAU)
	trail.append(origin)
	var id = arrow.skill
	if (id>=15 and id<=19) or id==45:
		phase = Phase.ORBIT
		orbit_end = rng.randf_range(0.52,0.78)
		roam_end = orbit_end+rng.randf_range(0.48,0.94)
		if id==45:
			seed_angle = slot*PI*0.5
			orbit_end = 0.48+slot*0.08
		arrow.life = 4.5
	else:
		var delta = (arrow.target.body.position-origin)*FLOOR
		lateral = delta.cross(Vector3.UP).normalized()
		if lateral.is_zero_approx():
			lateral = Vector3.RIGHT
		duration = clampf(delta.length()/23.0,0.12,0.78)
		if id in [35,37,47]:
			duration = maxf(duration,0.29)+slot*0.025

func move_bolt(body,point):
	var diff = point-body.position
	if diff.length_squared()>0.000001:
		var up = Vector3.RIGHT if absf(diff.normalized().y)>0.995 else Vector3.UP
		body.look_at(point,up)
	body.position = point
	trail.append(point)
	if trail.size()>13:
		trail.pop_front()

func step(a,arrow,dt):
	age += dt
	if phase==Phase.CURVE:
		return curve(a,arrow)
	var body = arrow.body
	var start = body.position*FLOOR
	var e = arrow.school
	if age<orbit_end:
		# Two oblique orbital planes. Ramp out from the wand instead of popping into orbit.
		var signum = -1 if (e+lane)%2 else 1
		var spin = seed_angle+signum*age*TAU*1.96
		var radius = smoothstep(0.0,0.16,age)*(1.48+0.14*sin(age*12))
		var offset = Vector3(cos(spin),0,sin(spin)*0.55).rotated(Vector3.UP,seed_angle)
		var rim = a.hero.position+a.hero.position.normalized()*1.8
		var shift = (Map.limit(a.stage,rim)-rim)*smoothstep(0.0,0.16,age)
		var ground = Map.limit(a.stage,a.hero.position+shift+offset*radius)
		var height = a.hero.scale.x+radius*(0.18+0.47*sin(spin))
		move_bolt(body,ground+Vector3.UP*height)
		return null
	if phase==Phase.ORBIT:
		phase = Phase.ROAM
		heading = (start-a.hero.position).normalized().rotated(Vector3.UP,0.95)
		if heading.is_zero_approx():
			heading = Vector3.RIGHT
	if age>=roam_end and (phase==Phase.ROAM or not arrow.target or arrow.target.hp<=0):
		var candidates = a.spells.targets(a,start)
		arrow.target = candidates.front() if candidates.size() else null
	var hunting = age>=roam_end and arrow.target!=null
	var speed = 6.8
	if hunting:
		phase = Phase.SEEK
		# Keep hunting while a live target exists. Only expire stranded shots.
		arrow.life = maxf(arrow.life,1.0)
		var delta = arrow.target.body.position-start
		heading = delta.normalized()
		# A damped weave leaves a direct final approach and prevents circling forever.
		var t = age-roam_end
		var bend = sin(age*11+seed_angle)*0.42
		match arrow.skill:
			15: bend = 0.65*sin(t*16)
			16: bend = 0.88*exp(-4*t)
			17: bend = -0.98*cos(t*7)
			18: bend = 0.62 if floori(t*15)%2==0 else -0.62
			19: bend = 0.95*sin(t*11+seed_angle)
		bend *= smoothstep(0.6,4.0,delta.length())
		heading = heading.rotated(Vector3.UP,bend)
		speed = minf(19.0,10.0+(age-roam_end)*7.0)
	else:
		phase = Phase.ROAM
		if age>=next_turn:
			next_turn = age+rng.randf_range(0.14,0.34)
			turn = rng.randf_range(-5.8,5.8)
		heading = heading.rotated(Vector3.UP,turn*dt)
	var proposed = start+heading*speed*dt
	var point = Map.limit(a.stage,proposed)
	if proposed.distance_squared_to(point)>0.000001:
		heading = heading.bounce((proposed-point).normalized())
		turn *= -1
	var y = move_toward(body.position.y,0.9+0.16*sin(age*10),dt*4)
	var contact = first_contact(a.foes,start,point)
	if contact:
		move_bolt(body,contact.body.position+Vector3.UP*contact.body.scale.x)
		return contact
	move_bolt(body,point+Vector3.UP*y)
	return null

# Earliest segment / disc contact, including fast missiles crossing between physics ticks.
static func first_contact(foes,start,finish):
	var step_vector = finish-start
	var length_sq = step_vector.length_squared()
	var best = INF
	var hit = null
	for foe in foes:
		if foe.hp<=0:
			continue
		var diff = start-foe.body.position
		var radius = 0.32+0.44*foe.body.scale.x
		var outside = diff.length_squared()-radius*radius
		var t = 0.0
		if outside>0:
			if length_sq<0.000001:
				continue
			var dot = diff.dot(step_vector)
			var disc = dot*dot-length_sq*outside
			if disc<0:
				continue
			t = (-dot-sqrt(disc))/length_sq
		if t>=0 and t<=1 and t<best:
			best = t
			hit = foe
	return hit

func curve(a,arrow):
	var target = arrow.target
	if target.hp<=0:
		arrow.life = 0
		return null
	var goal = target.body.position+Vector3.UP*target.body.scale.x
	var u = minf(age/duration,1.0)
	var lift = sin(PI*u)
	var wave = sin(TAU*u)
	var side = 0.0
	var high = 0.0
	match arrow.skill:
		6: side = 0.55*lift
		7: side = -0.58*wave*lift
		9: high = 1.7*lift
		25: side = -0.85*lift
		26: high = 1.9*lift
		27:
			side = cos(TAU*u)*lift
			high = 0.65*wave*lift
		28: side = asin(sin(3*TAU*u))*0.46*lift
		29: side = 1.15*wave*lift
		35: high = 3.6*lift
		37:
			side = (lane-1)*1.75*lift
			high = (1.7-abs(lane-1))*lift
		47:
			side = (1.0 if lane%2 else -1.0)*(1.0+lane*0.19)*wave*lift
			high = 0.85*lift
	var point = origin.lerp(goal,u)+lateral*side
	move_bolt(arrow.body,Map.limit(a.stage,point)+Vector3.UP*(point.y+high))
	return target if u>=1.0 else null
