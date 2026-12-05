extends RefCounted

const Simulation := preload("res://game/simulation.gd")
const UNITS_PER_SIDE := 60
const PROJECTILES := 40

var output_path: String
var warmup_usec: int
var sample_usec: int
var warmup_until := 0
var sample_until := 0
var previous_frame := 0
var frames: Array[float] = []
var next_spawn := [0, 0]

func _init(path: String, short_run: bool) -> void:
	output_path = path
	warmup_usec = 1_000_000 if short_run else 30_000_000
	sample_usec = 2_000_000 if short_run else 180_000_000

func start(simulation: Simulation) -> void:
	simulation.units.clear()
	replenish(simulation)

func replenish(simulation: Simulation) -> void:
	var counts := [0, 0]
	for unit in simulation.units:
		counts[unit.side] += 1
	for side in 2:
		for _missing in UNITS_PER_SIDE - counts[side]:
			var index: int = next_spawn[side]
			next_spawn[side] += 1
			simulation._spawn(side, index % Simulation.ROSTER.size())
			var unit: Simulation.Unit = simulation.units.back()
			var spread := float(index % 60) * 8.0
			unit.x = 380.0 + spread if side == 0 else 1540.0 - spread
			unit.previous_x = unit.x
	if simulation.tick + 1 == simulation.next_wave:
		simulation.next_wave += Simulation.WAVE_PERIOD
	if simulation.winner >= 0:
		simulation.keep = [Simulation.KEEP_HEALTH, Simulation.KEEP_HEALTH]
		simulation.winner = -1

func record_frame(window_size: Vector2i) -> bool:
	var now := Time.get_ticks_usec()
	if warmup_until == 0:
		warmup_until = now + warmup_usec
	if now < warmup_until:
		return false
	if previous_frame == 0:
		previous_frame = now
		sample_until = now + sample_usec
		return false
	frames.append(float(now - previous_frame) / 1000.0)
	previous_frame = now
	if now < sample_until:
		return false

	var elapsed := 0.0
	var hitches := 0
	for frame_ms in frames:
		elapsed += frame_ms
		if frame_ms > 50.0:
			hitches += 1
	frames.sort()
	var report := {
		"display_driver": DisplayServer.get_name(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"width": window_size.x,
		"height": window_size.y,
		"units": UNITS_PER_SIDE * 2,
		"visual_projectiles": PROJECTILES,
		"sample_frames": frames.size(),
		"sample_seconds": elapsed / 1000.0,
		"average_fps": frames.size() * 1000.0 / maxf(elapsed, 1.0),
		"p95_frame_ms": _percentile(0.95),
		"p99_frame_ms": _percentile(0.99),
		"frames_over_50_ms": hitches,
	}
	var json := JSON.stringify(report, "\t")
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write benchmark results to %s" % output_path)
		Engine.get_main_loop().quit(1)
		return false
	file.store_string(json + "\n")
	print(json)
	return true

func _percentile(fraction: float) -> float:
	return frames[ceili(fraction * frames.size()) - 1]
