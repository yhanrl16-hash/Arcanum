extends RefCounted

const NAMES = ["Arquearia","Gelo","Fogo","Magia sombria","Relâmpago","Veneno"]
const ROLES = ["Precisão","Controle","Dano em área","Cura","Em cadeia","Dano contínuo"]
const TITLES = ["Flecha real","Prisão glacial","Estrela de fogo","Colheita de almas","Arco voltaico","Seiva tóxica"]
const COLORS = ["ffda83","83edff","ff8c62","d7a1ff","ffff74","9fff85"]
const MASTERY = ["Dano dobrado a cada 4 acertos","Congela por 0,5 s, exceto chefes","A explosão também atinge o alvo","Cura dobrada com menos de 40 de vida","O raio atinge até três vizinhos","O veneno dura 5 s"]
var ranks = [0,0,0,0,0,0]
var spells = preload("res://grimoire.gd").new()
var multiplier = 1
var hits = 0
var links = []
var damage = 0
var by_school = [0,0,0,0,0,0]
signal struck(body, amount, kind, critical)

func options():
	var pool = []
	for i in 49:
		if (i<6 and ranks[i]<5) or (i>=6 and not spells.learned.has(i)):
			pool.append(i)
	var upgrades = []
	for id in 6:
		if ranks[id]>0 and ranks[id]<5:
			upgrades.append(id)
	for id in spells.learned:
		if id>=15 and spells.learned[id]<3:
			upgrades.append(id)
	pool.shuffle()
	if upgrades.size() and randf()<0.65:
		var upgrade = upgrades.pick_random()
		pool.erase(upgrade)
		var choices = pool.slice(0,2)
		choices.append(upgrade)
		choices.shuffle()
		return choices
	return pool.slice(0,3)

func base(level,extra=0):
	return roundi((12 + roundi(1.5*(level-1)) + (ranks[0]+extra)*5)*(1.25 if spells.learned.has(12) else 1.0))

func describe(i,level):
	var n = ranks[i]
	var detail = [
		"Dano direto por flecha  %d → %d" % [base(level),base(level,1)],
		"Lentidão de 65%%  •  %.1f → %.1f s" % [n*0.6,(n+1)*0.6],
		"Dano aos vizinhos em 2,8 m  %d → %d" % [6*n,6*(n+1)],
		"Vida recuperada por acerto  %d → %d" % [n,n+1],
		"Dano a outro alvo em 5 m  %d → %d" % [8*n,8*(n+1)],
		"Dano por segundo  %d → %d  •  %d s" % [4*n,4*(n+1),5 if n==4 else 3]]
	return "%s\n%s\n%s  •  %s" % [TITLES[i],detail[i],"Ativa agora" if n==4 else "Grau 5",MASTERY[i]]

func deal(enemy,amount,kind,critical=false):
	if amount<=0 or enemy.hp<=0:
		return
	var actual = mini(enemy.hp,amount*multiplier)
	enemy.hp -= actual
	damage += actual
	by_school[kind] += actual
	struck.emit(enemy.body,actual,kind,critical)

func hit(enemy,enemies,level,health):
	hits += 1
	links.clear()
	var crit = (ranks[0]==5 and hits%4==0) or (spells.learned.has(13) and randf()<0.2)
	deal(enemy,base(level)*(2 if crit else 1),0,crit)
	enemy.ice = maxf(enemy.ice,ranks[1]*0.6)
	if ranks[1]==5 and enemy.kind!="boss":
		enemy.freeze = maxf(enemy.freeze,0.5)
	if ranks[5]:
		enemy.poison = 5.0 if ranks[5]==5 else 3.0
	if ranks[2]==5:
		deal(enemy,30,2)
	var candidates = []
	for other in enemies:
		if other==enemy or other.hp<=0:
			continue
		var d = enemy.body.position.distance_to(other.body.position)
		if d<=2.8:
			deal(other,6*ranks[2],2)
		if d<=5 and ranks[4] and other.hp>0:
			candidates.append([d,other])
	candidates.sort_custom(func(a,b): return a[0]<b[0])
	for pair in candidates.slice(0,3 if ranks[4]==5 else 1):
		links.append(pair[1].body.position)
		deal(pair[1],8*ranks[4],4)
	return ranks[3]*(2 if ranks[3]==5 and health<40 else 1)

func tick(enemy,dt):
	for key in ["toxin","venom"]:
		var left = enemy.get(key,0.0)
		if left>0:
			enemy[key] = maxf(0,left-dt)
			if ceilf(left)>ceilf(enemy[key]):
				deal(enemy,2 if key=="toxin" else 8,5)
	if enemy.get("sheep",0)>0:
		enemy.sheep -= dt
		enemy.body.visible = enemy.sheep<=0
	enemy.ice = maxf(0,enemy.ice-dt)
	enemy.freeze = maxf(0,enemy.freeze-dt)
	if enemy.poison>0:
		enemy.tick += minf(enemy.poison,dt)
		enemy.poison = maxf(0,enemy.poison-dt)
		while enemy.tick>=0.5-0.00001:
			enemy.tick -= 0.5
			deal(enemy,2*ranks[5],5)
