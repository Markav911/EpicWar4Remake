extends Node2D

const INK := Color("#172020")
const GOLD := Color("#e6bb72")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), INK)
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
