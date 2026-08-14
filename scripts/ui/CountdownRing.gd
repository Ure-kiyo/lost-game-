class_name CountdownRing
extends Control
## Stylized circular countdown ring for the memorize phase (matches the
## LOST timer: pink -> gold -> red as time runs out).

var fraction := 1.0
var ring_color := DesignSystem.PINK
var ring_radius := 45.0
var ring_width := 8.0


func set_fraction(value: float) -> void:
	fraction = clampf(value, 0.0, 1.0)
	queue_redraw()


func set_ring_color(color: Color) -> void:
	ring_color = color
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var r := minf(ring_radius, min(size.x, size.y) / 2.0 - 6.0)
	if r <= 4.0:
		return
	draw_circle(center, r, Color(0.545, 0.914, 0.816, 0.08))
	draw_arc(center, r, -PI / 2.0, -PI / 2.0 + TAU * fraction, 48, ring_color, ring_width, true)
