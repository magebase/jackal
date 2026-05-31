class_name CircuitMapBackdrop
extends Control


func _ready() -> void:
	resized.connect(func() -> void: queue_redraw())
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.04, 0.10, 1.0), true)

	var major_color := Color(0.20, 0.70, 0.95, 0.18)
	var minor_color := Color(0.70, 0.26, 0.92, 0.12)
	var node_color := Color(0.70, 0.95, 1.0, 0.22)

	var major_step := 220.0
	var minor_step := 72.0

	var y := 0.0
	while y <= h:
		draw_line(Vector2(0, y), Vector2(w, y), major_color if int(y) % int(major_step * 2.0) == 0 else minor_color, 2.0)
		y += major_step

	var x := 0.0
	while x <= w:
		draw_line(Vector2(x, 0), Vector2(x, h), major_color if int(x) % int(major_step * 2.0) == 0 else minor_color, 2.0)
		x += major_step

	y = 0.0
	while y <= h:
		var yy := y
		var xx := 0.0
		while xx <= w:
			draw_line(Vector2(xx, yy), Vector2(min(w, xx + minor_step), yy), minor_color, 1.0)
			draw_circle(Vector2(xx, yy), 2.0, node_color)
			xx += minor_step * 3.0
		y += minor_step * 2.0

	for i in range(22):
		var t := float(i) / 21.0
		var p1 := Vector2(0, lerp(0.0, h, t))
		var p2 := Vector2(w, lerp(0.0, h, clamp(t + 0.08, 0.0, 1.0)))
		draw_line(p1, p2, Color(0.24, 0.85, 1.0, 0.06), 1.0)
