extends Node2D

# Leave a few transparent pixels around every pose for linear filtering.
const CELL_SIZE := Vector2i(108, 72)
const GROUND := Vector2(54, 64)
const WALK_POSES := 13
const WALK_STEP := 1.5
const SWING_POSES := 7
const SWING_STEP := 2.0
const COLUMNS := WALK_POSES + SWING_POSES
const ROLES := 4
const ROWS := ROLES * 2 * 2

const INK := Color("#172020")
const GOLD := Color("#e6bb72")
const MINT := Color("#8bd4ba")
const RUST := Color("#e08c72")
const CREAM := Color("#f6e9d2")

func _ready() -> void:
	var atlas := get_parent() as SubViewport
	atlas.size = Vector2i(CELL_SIZE.x * COLUMNS, CELL_SIZE.y * ROWS)
	atlas.render_target_update_mode = SubViewport.UPDATE_ONCE

static func pose_region(side: int, role: int, flashing: bool, leg: float, swing: float) -> Rect2:
	var column := clampi(roundi((leg + 9.0) / WALK_STEP), 0, WALK_POSES - 1)
	var swing_frame := clampi(roundi(swing / SWING_STEP), 0, SWING_POSES)
	if swing_frame > 0:
		column = WALK_POSES + swing_frame - 1
	return _cell(column, (side * ROLES + role) * 2 + int(flashing))

static func _cell(column: int, row: int) -> Rect2:
	return Rect2(Vector2(column * CELL_SIZE.x, row * CELL_SIZE.y), Vector2(CELL_SIZE))

func _draw() -> void:
	for side in 2:
		var color := MINT if side == 0 else RUST
		var direction := 1.0 if side == 0 else -1.0
		for role in ROLES:
			for flashing in 2:
				var row := (side * ROLES + role) * 2 + flashing
				for column in COLUMNS:
					var leg := float(column) * WALK_STEP - 9.0 if column < WALK_POSES else 0.0
					var swing := float(column - WALK_POSES + 1) * SWING_STEP if column >= WALK_POSES else 0.0
					_draw_pose(_cell(column, row).position + GROUND, role, color, bool(flashing), direction, leg, swing)

func _draw_pose(ground: Vector2, role: int, color: Color, flashing: bool, direction: float, leg: float, swing: float) -> void:
	var height := 60.0 if role == 3 else 45.0
	var shoulder := ground + Vector2(swing * direction, -height * 0.67)
	draw_line(ground + Vector2(-9 + leg, 0), shoulder, INK, 8.0, true)
	draw_line(ground + Vector2(9 - leg, 0), shoulder, INK, 8.0, true)
	draw_line(shoulder, ground - Vector2(0, height * 0.25), color, 17.0, true)
	draw_circle(shoulder - Vector2(0, 10), 10.0, CREAM if flashing else color.lightened(0.18))
	if role == 2:
		draw_arc(shoulder + Vector2(direction * 11, 3), 13, -1.1, 1.1, 11, GOLD, 3.0, true)
	else:
		draw_line(shoulder, shoulder + Vector2(direction * (21 + swing), -13), GOLD, 4.0, true)
	if role == 0:
		draw_circle(shoulder + Vector2(direction * 11, 9), 10, color.darkened(0.33))
