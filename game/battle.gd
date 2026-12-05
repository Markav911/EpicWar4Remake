extends Node2D

const Simulation := preload("res://game/simulation.gd")
const Progress := preload("res://game/progress.gd")
const Benchmark := preload("res://game/benchmark.gd")
const INK := Color("#172020")
const GOLD := Color("#e6bb72")
const MINT := Color("#8bd4ba")
const RUST := Color("#e08c72")
const CREAM := Color("#f6e9d2")
const COMMANDS := ["vanguard", "skirmisher", "longbow", "order", "rally", "volley"]
const KEY_COMMANDS := {KEY_1: "vanguard", KEY_2: "skirmisher", KEY_3: "longbow",
	KEY_SPACE: "order", KEY_Q: "rally", KEY_E: "volley"}

var simulation: Simulation
var progress := Progress.new()
var wins := 0
var pending: Array[String] = []
var buttons: Array[Button] = []
var status: Label
var start_button: Button
var active := false
var save_error := false
var benchmark: Benchmark

func _ready() -> void:
	wins = progress.load_wins()
	simulation = Simulation.new(71, wins > 0)
	var ui := CanvasLayer.new()
	add_child(ui)
	status = Label.new()
	status.position = Vector2(80, 923)
	status.add_theme_font_size_override("font_size", 26)
	ui.add_child(status)
	for index in COMMANDS.size():
		var button := Button.new()
		button.position = Vector2(80 + index * 296, 960)
		button.size = Vector2(280, 67)
		button.add_theme_font_size_override("font_size", 24)
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("#293b36")
		panel.border_color = Color("#537369")
		panel.set_border_width_all(2)
		panel.set_corner_radius_all(7)
		button.add_theme_stylebox_override("normal", panel)
		button.pressed.connect(_queue.bind(COMMANDS[index]))
		ui.add_child(button)
		buttons.append(button)
	start_button = Button.new()
	start_button.position = Vector2(770, 285)
	start_button.size = Vector2(380, 65)
	start_button.add_theme_font_size_override("font_size", 27)
	start_button.pressed.connect(_start)
	ui.add_child(start_button)
	var args := OS.get_cmdline_user_args()
	if "--benchmark" in args:
		var report_path := "user://benchmark.json"
		for argument in args:
			if argument.begins_with("--benchmark-out="):
				report_path = argument.trim_prefix("--benchmark-out=")
		benchmark = Benchmark.new(report_path, "--benchmark-smoke" in args)
		simulation = Simulation.new(71)
		benchmark.start(simulation)
		active = true
	_refresh()

func _start() -> void:
	simulation = Simulation.new(71, wins > 0)
	pending.clear()
	active = true
	save_error = false
	_refresh()

func _queue(command: String) -> void:
	if active and benchmark == null:
		pending.append(command)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			var window := get_window()
			window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER and not active:
			_start()
			get_viewport().set_input_as_handled()
		elif KEY_COMMANDS.has(event.keycode):
			_queue(KEY_COMMANDS[event.keycode])
			get_viewport().set_input_as_handled()

func _physics_process(_delta: float) -> void:
	if not active:
		return
	simulation.step(pending)
	pending.clear()
	if benchmark != null:
		benchmark.replenish(simulation)
		return
	if simulation.winner >= 0:
		active = false
		if simulation.winner == 0:
			wins += 1
			save_error = progress.save_wins(wins) != OK
	_refresh()

func _process(_delta: float) -> void:
	queue_redraw()
	if benchmark != null and benchmark.record_frame(get_window().size):
		get_tree().quit()

func _refresh() -> void:
	start_button.visible = not active
	if benchmark != null:
		status.text = "Battle benchmark  •  120 units  •  40 visual projectiles"
		for button in buttons:
			button.hide()
		return
	start_button.text = "Begin battle  ↵" if simulation.winner < 0 else "Fight again  ↵"
	var summary := "Fortify the crossing  •  Recruit troops and break the eastern keep"
	if active:
		summary = "Supply %d / 150     •     Enemy wave in %.1fs     •     %s" % [
			simulation.supply, (simulation.next_wave - simulation.tick) / 60.0,
			"Holding the west pass" if simulation.holding else "Advancing"]
	elif simulation.winner == 0:
		summary = "Crossing secured  •  Commander armor upgraded  •  Victories %d" % wins
		if save_error:
			summary += "  •  Progress could not be saved"
	elif simulation.winner == 1:
		summary = "Crossing lost  •  Recruit a frontline and hold your volley for the counterattack"
	elif wins > 0:
		summary += "  •  Victories %d" % wins
	if status.text != summary:
		status.text = summary
	var labels := ["1   Vanguard · 40", "2   Skirmisher · 30", "3   Longbow · 50",
		"Space   " + ("Advance" if simulation.holding else "Hold pass"),
		"Q   Rally · 25" if simulation.rally == 0 else "Q   Rally · %.1fs" % (simulation.rally / 60.0),
		"E   Volley · 35" if simulation.volley == 0 else "E   Volley · %.1fs" % (simulation.volley / 60.0)]
	for index in buttons.size():
		buttons[index].text = labels[index]
		buttons[index].disabled = not active
	for index in 3:
		buttons[index].disabled = not active or simulation.supply < Simulation.ROSTER[index].cost
	buttons[4].disabled = not active or simulation.rally > 0 or simulation.supply < 25
	buttons[5].disabled = not active or simulation.volley > 0 or simulation.supply < 35

func _draw() -> void:
	if simulation == null:
		return
	draw_rect(Rect2(0, 0, 1920, 1080), INK)
	var render_tick := simulation.tick + Engine.get_physics_interpolation_fraction()
	if benchmark != null:
		var camera_offset := -72.0 + sin(render_tick / 52.0) * 64.0
		draw_set_transform(Vector2(camera_offset, 0), 0.0, Vector2(1.08, 1.0))
	draw_rect(Rect2(0, 170, 1920, 711), Color("#29413b"))
	draw_circle(Vector2(1440, 353), 123, Color("#d1a76b"))
	for layer in 3:
		var points := PackedVector2Array([Vector2(0, 782)])
		for x in range(0, 1921, 40):
			var height := 520.0 + layer * 72.0
			height += sin(x * 0.004 + layer * 1.7) * 87.0
			height += sin(x * 0.013 + layer) * 27.0
			points.append(Vector2(x, height))
		points.append(Vector2(1920, 782))
		draw_colored_polygon(points, [Color("#466052"), Color("#355248"), Color("#263f37")][layer])
	draw_rect(Rect2(0, 749, 1920, 132), Color("#302d28"))
	draw_line(Vector2(0, 749), Vector2(1920, 749), GOLD.darkened(0.46), 3.0)
	for index in 61:
		var x := index * 32.0
		var y := 773.0 + (index * 31) % 92
		draw_line(Vector2(x, y), Vector2(x + 18 + index % 11, y), Color("#53493a"), 2.0)
	_keep(0, MINT)
	_keep(1, RUST)
	var fraction := Engine.get_physics_interpolation_fraction() if active else 1.0
	for unit in simulation.units:
		var x := lerpf(unit.previous_x, unit.x, fraction)
		var y := 749.0 + unit.lane * 14.0
		var color := MINT if unit.side == 0 else RUST
		_unit(unit, Vector2(x, y), color, fraction)
	if benchmark != null:
		_draw_benchmark_projectiles(render_tick)
		draw_set_transform(Vector2.ZERO)
	_caption(Vector2(80, 85), "ASHLINE", 63, CREAM)
	_caption(Vector2(84, 132), "THE WEST PASS", 24, GOLD)
	var objective := "Hold the crossing, then take the eastern keep"
	_caption(Vector2(1140, 110), objective, 27, CREAM)

func _draw_benchmark_projectiles(render_tick: float) -> void:
	for index in Benchmark.PROJECTILES:
		var phase := fposmod(render_tick * 0.013 + index * 0.031, 1.0)
		var direction := 1.0 if index % 2 == 0 else -1.0
		var x := 960.0 + direction * lerpf(-670.0, 670.0, phase)
		var y := 737.0 - sin(phase * PI) * (122.0 + float(index % 8) * 15.0)
		var point := Vector2(x, y)
		draw_line(point, point - Vector2(direction * 19.0, 3.0), GOLD, 2.0, true)
		draw_circle(point, 6.0, Color(GOLD, 0.24))

func _keep(side: int, color: Color) -> void:
	var x: float = Simulation.KEEP_POS[side]
	draw_rect(Rect2(x - 42, 666, 84, 84), Color("#252b27"))
	draw_rect(Rect2(x - 56, 635, 112, 38), Color("#3d4840"))
	for offset in [-44, -11, 22]:
		draw_rect(Rect2(x + offset, 620, 22, 32), Color("#526057"))
	draw_line(Vector2(x, 621), Vector2(x, 567), CREAM, 3.0)
	draw_colored_polygon(PackedVector2Array([Vector2(x, 571), Vector2(x + 55, 585),
		Vector2(x, 600)]), color)
	_bar(Vector2(x - 59, 608), 118, simulation.keep[side] / float(Simulation.KEEP_HEALTH), color)

func _unit(unit: Simulation.Unit, ground: Vector2, color: Color, fraction: float) -> void:
	var height := 60.0 if unit.role == 3 else 45.0
	var direction := 1.0 if unit.side == 0 else -1.0
	var swing := 0.0
	if active and unit.attack_timer > int(Simulation.ROSTER[unit.role].period) - 10:
		swing = 14.0 * direction
	var stride := minf(absf(unit.x - unit.previous_x), 1.0)
	var leg := sin((simulation.tick + fraction) * 0.29 + unit.lane) * stride * 9.0
	var shoulder := ground - Vector2(-swing, height * 0.67)
	draw_line(ground + Vector2(-9 + leg, 0), shoulder, INK, 8.0, true)
	draw_line(ground + Vector2(9 - leg, 0), shoulder, INK, 8.0, true)
	draw_line(shoulder, ground - Vector2(0, height * 0.25), color, 17.0, true)
	draw_circle(shoulder - Vector2(0, 10), 10.0, CREAM if unit.hit_flash > 0 else color.lightened(0.18))
	if unit.role == 2:
		draw_arc(shoulder + Vector2(direction * 11, 3), 13, -1.1, 1.1, 11, GOLD, 3.0, true)
	else:
		draw_line(shoulder, shoulder + Vector2(direction * (21 + absf(swing)), -13), GOLD, 4.0, true)
	if unit.role == 0:
		draw_circle(shoulder + Vector2(direction * 11, 9), 10, color.darkened(0.33))
	if unit.hp < unit.max_hp or unit.role == 3:
		_bar(ground - Vector2(19, height + 9), 38, unit.hp / float(unit.max_hp), color)

func _bar(position: Vector2, width: float, ratio: float, color: Color) -> void:
	draw_rect(Rect2(position, Vector2(width, 4)), INK)
	draw_rect(Rect2(position, Vector2(width * clampf(ratio, 0, 1), 4)), color)

func _caption(position: Vector2, value: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, position, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
