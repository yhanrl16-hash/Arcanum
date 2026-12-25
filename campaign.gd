extends RefCounted

const MAPS = ["Bosque das Runas","Cidadela de Gelo","Forja de Cinzas","Jardim Tóxico","Trono do Eclipse"]
const LORDS = ["Rei dos Espinhos","Sentinela Boreal","Titã de Magma","Rei dos Esporos","Monarca do Vazio"]
const PER_STAGE = 26
const TOTAL = PER_STAGE*5

static func enemy(stage,number):
	var kind = "scout"
	if number==PER_STAGE:
		kind = "boss"
	elif number in [4,13,22] or (stage>=1 and number==8) or (stage>=3 and number==18):
		kind = "archer"
	elif number in [11,17,24]:
		kind = "charger"
	elif number%5==0:
		kind = "tank"
	elif number%3==0:
		kind = "runner"
	var lv = 1+floori((stage*PER_STAGE+number-1)*12.0/(TOTAL-1))
	var hp = roundi((22+lv*3)*(1.0+stage*0.38+stage*stage*0.06)*{"scout":1.0,"runner":0.7,"tank":1.65,"boss":7.8,"archer":1.36,"charger":1.25}[kind])
	return {"level":lv,"kind":kind,"hp":hp,"max_hp":hp,"speed":0.0,"phase":0.0,
		"aim":Vector3.ZERO,"windup":0.0,"dash":false,
		"ice":0.0,"poison":0.0,"tick":0.0,"freeze":0.0,"cast":0.18 if kind=="archer" else 0.5,
		"pace":(1.55+lv*0.105)*{"scout":1.0,"runner":1.43,"tank":0.69,"boss":0.63,"archer":0.94,"charger":1.12}[kind],
		"attack":(14 if kind=="boss" else 7)+stage*2}

static func cast(zones,stage,point):
	point.y = 0
	var centers = [point]
	if stage in [1,4]:
		centers.append(point+Vector3.RIGHT*3)
		centers.append(point+Vector3.LEFT*3)
	if stage in [2,4]:
		centers.append(point+Vector3.FORWARD*3)
		centers.append(point+Vector3.BACK*3)
	for center in centers:
		var seconds = 1.25-stage*0.09
		zones.append({"point":center,"radius":3.1 if stage==3 else 2.2,"duration":seconds,"time":seconds})

static func reward(kind,stage):
	return {"scout":10,"runner":14,"tank":22,"boss":50,"archer":16,"charger":16}[kind]+2*stage

static func threshold(level):
	return 100+10*(level-1)

static func spread(kind,stage):
	if kind=="boss":
		return [-0.64,-0.32,0.0,0.32,0.64] if stage>=3 else [-0.36,0.0,0.36]
	return [-0.26,0.0,0.26] if stage>=2 else [0.0]
