extends RefCounted

const NAMES = ["Arquearia","Gelo","Fogo","Magia sombria","Relâmpago","Veneno"]
const INFO = ["+5 de dano por flecha","Lentidão por mais 0,6 s","Explosão de +6 de dano ao redor","Recupere +1 de vida por acerto","+8 de dano em outro alvo próximo","+4 de dano por segundo por 3 s"]
const COLORS = ["ffda83","83edff","ff8c62","d7a1ff","ffff74","9fff85"]
var ranks = [0,0,0,0,0,0]
var previous_skip = -1
var chain_target = null

func options():
	var pool = []
	for i in 6:
		if ranks[i] < 5:
			pool.append(i)
	pool.shuffle()
	if pool.size() > 5:
		if pool.back() == previous_skip:
			pool.push_front(pool.pop_back())
		previous_skip = pool.pop_back()
	return pool

func hit(enemy, enemies):
	enemy.hp -= 12 + ranks[0]*5
	enemy.ice = ranks[1]*0.6
	if ranks[5]:
		enemy.poison = 3.0
	chain_target = null
	var nearest = null
	var distance = 5.0
	for other in enemies:
		if other == enemy or other.hp <= 0:
			continue
		var d = enemy.body.position.distance_to(other.body.position)
		if d <= 2.8:
			other.hp -= ranks[2]*6
		if d < distance:
			nearest = other
			chain_target = other.body
			distance = d
	if nearest != null:
		nearest.hp -= ranks[4]*8
	return ranks[3]

func tick(enemy, dt):
	enemy.ice = maxf(0,enemy.ice-dt)
	enemy.hp -= minf(enemy.poison,dt)*4*ranks[5]
	enemy.poison = maxf(0,enemy.poison-dt)
