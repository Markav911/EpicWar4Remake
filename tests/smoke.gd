extends SceneTree

const Simulation := preload("res://game/simulation.gd")
const Progress := preload("res://game/progress.gd")
const Battle := preload("res://game/battle.tscn")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _orders(tick: int) -> Array[String]:
	var result: Array[String] = []
	if tick % 210 == 0:
		result.append("vanguard")
	if tick % 210 == 25:
		result.append("longbow")
	if tick % 210 == 70:
		result.append("skirmisher")
	if tick % 540 == 375:
		result.append("volley")
	if tick % 510 == 395:
		result.append("rally")
	return result

func _run() -> void:
	var battle := Battle.instantiate()
	root.add_child(battle)
	battle.progress = Progress.new("user://smoke-%d.cfg" % OS.get_process_id())
	battle.wins = 0
	battle.start_button.pressed.emit()
	var idle := Simulation.new()
	while idle.winner < 0 and idle.tick < 7200:
		idle.step([])
	_check(idle.winner == 1, "An unsupported commander must lose the battle")
	for tick in 7200:
		for command in _orders(tick):
			battle._queue(command)
		await physics_frame
		if not battle.active:
			break
	var sim: Simulation = battle.simulation
	_check(sim.winner == 0, "Scripted recruitment and abilities must win")
	_check(battle.wins == 1 and battle.progress.load_wins() == 1, "Victory must save progression")
	var store: Progress = battle.progress
	battle.start_button.pressed.emit()
	_check(battle.simulation.units[0].max_hp == 270, "Rematch must apply the armor upgrade")
	_check(store.save_wins(2) == OK, "A second save must succeed")
	_check(store.save_wins(3) == OK, "An existing backup must be replaceable")
	var file := FileAccess.open(store.path, FileAccess.WRITE)
	file.store_string("[campaign]\nversion=1\nwins=-4\n")
	file.close()
	_check(Progress.new(store.path).load_wins() == 2, "A damaged save must recover the previous valid state")
	_check(store.save_wins(4) == OK and store.load_wins() == 4, "Recovery must allow subsequent saves")
	for suffix in ["", ".backup", ".pending"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path + suffix))
	print("Result: winner=%d tick=%d keeps=%s failures=%d" % [sim.winner, sim.tick, str(sim.keep), failures])
	quit(1 if failures else 0)
