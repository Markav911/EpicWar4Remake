extends RefCounted

const ROSTER := [
	{"name": "Vanguard", "cost": 40, "hp": 145, "speed": 104, "range": 44, "damage": 22, "period": 53},
	{"name": "Skirmisher", "cost": 30, "hp": 80, "speed": 153, "range": 56, "damage": 19, "period": 39},
	{"name": "Longbow", "cost": 50, "hp": 60, "speed": 89, "range": 263, "damage": 27, "period": 68},
	{"name": "Commander", "cost": 0, "hp": 240, "speed": 93, "range": 61, "damage": 38, "period": 48},
]
const KEEP_POS := [146.0, 1774.0]
const KEEP_HEALTH := 850
const WAVE_PERIOD := 540

class Unit:
	var side: int
	var role: int
	var hp: int
	var max_hp: int
	var x: float
	var previous_x: float
	var lane: int
	var attack_timer := 0
	var hit_flash := 0

var tick := 0
var supply := 100
var keep := [KEEP_HEALTH, KEEP_HEALTH]
var units: Array[Unit] = []
var friendly_units: Array[Unit] = []
var enemy_units: Array[Unit] = []
var rally := 0
var volley := 0
var next_wave := 300
var wave := 0
var winner := -1
var holding := false
var reinforced: bool
var rng := RandomNumberGenerator.new()

func _init(seed_value: int = 71, upgrade: bool = false) -> void:
	rng.seed = seed_value
	reinforced = upgrade
	_spawn(0, 3)
	_spawn(1, 0)
	_spawn(1, 2)

func _spawn(side: int, role: int) -> void:
	var unit := Unit.new()
	unit.role = role
	unit.side = side
	unit.hp = int(ROSTER[role].hp) + (30 if role == 3 and reinforced else 0)
	unit.max_hp = unit.hp
	unit.x = KEEP_POS[side] + (62.0 if side == 0 else -62.0)
	unit.previous_x = unit.x
	unit.lane = rng.randi_range(0, 3)
	units.append(unit)

func step(commands: Array[String]) -> void:
	if winner >= 0:
		return
	tick += 1
	if tick % 30 == 0:
		supply = mini(150, supply + 6)
	rally = maxi(0, rally - 1)
	volley = maxi(0, volley - 1)
	for command in commands:
		_apply(command)
	if tick == next_wave:
		wave += 1
		_spawn(1, 0)
		_spawn(1, 2 if wave % 2 == 0 else 1)
		if wave % 3 == 0:
			_spawn(1, 3)
		next_wave += WAVE_PERIOD

	# Keep the original encounter order so ties and same-tick deaths resolve consistently.
	friendly_units.clear()
	enemy_units.clear()
	for unit in units:
		var side := friendly_units if unit.side == 0 else enemy_units
		side.append(unit)
	for unit in units:
		unit.previous_x = unit.x
		if unit.hp <= 0:
			continue
		_update_unit(unit)
	units = units.filter(func(unit: Unit) -> bool: return unit.hp > 0)

func _apply(command: String) -> void:
	match command:
		"vanguard": _recruit(0)
		"skirmisher": _recruit(1)
		"longbow": _recruit(2)
		"order": holding = not holding
		"rally":
			if rally == 0 and supply >= 25:
				supply -= 25
				rally = 420
				for unit in units:
					if unit.side == 0:
						unit.hp = mini(unit.max_hp, unit.hp + 48)
		"volley":
			if volley == 0 and supply >= 35:
				supply -= 35
				volley = 540
				var front := _front()
				for unit in units:
					if unit.side == 1 and absf(unit.x - front) <= 300.0:
						unit.hp -= 46
						unit.hit_flash = 8

func _recruit(role: int) -> void:
	var cost := int(ROSTER[role].cost)
	if supply >= cost:
		supply -= cost
		_spawn(0, role)

func _front() -> float:
	var front := float(KEEP_POS[0]) + 430.0
	for unit in units:
		if unit.side == 0 and unit.hp > 0:
			front = maxf(front, unit.x)
	return front

func _update_unit(unit: Unit) -> void:
	unit.attack_timer = maxi(unit.attack_timer - 1, 0)
	unit.hit_flash = maxi(unit.hit_flash - 1, 0)
	var stats: Dictionary = ROSTER[unit.role]
	var enemy_side := 1 - unit.side
	var closest: Unit = null
	var distance := INF
	var opponents := enemy_units if unit.side == 0 else friendly_units
	for other in opponents:
		if other.hp <= 0:
			continue
		var gap := absf(other.x - unit.x)
		if gap < distance:
			distance = gap
			closest = other
	if distance <= float(stats.range):
		if unit.attack_timer == 0:
			closest.hp -= int(stats.damage)
			closest.hit_flash = 6
			unit.attack_timer = int(stats.period)
		return
	if absf(unit.x - KEEP_POS[enemy_side]) <= float(stats.range) + 23.0:
		if unit.attack_timer == 0:
			keep[enemy_side] = maxi(0, keep[enemy_side] - int(stats.damage))
			unit.attack_timer = int(stats.period)
			if keep[enemy_side] == 0 and winner == -1:
				winner = unit.side
		return
	var target := float(KEEP_POS[enemy_side])
	if unit.side == 0 and holding:
		target = 480.0
	unit.x = move_toward(unit.x, target, float(stats.speed) / 60.0)
