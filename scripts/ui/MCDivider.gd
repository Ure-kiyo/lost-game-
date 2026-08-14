class_name MCDivider
extends Control
## 2px pixel divider fading gray -> pink -> gray (matches .mc-divider).

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 2)


func _draw() -> void:
	var w := size.x
	if w <= 4.0:
		return
	var mid := size.y * 0.5
	var pink_w := maxf(24.0, w * 0.35)
	var x0 := (w - pink_w) * 0.5
	draw_line(Vector2(0, mid), Vector2(x0, mid), Color("#4D6B67"), 2.0)
	draw_line(Vector2(x0, mid), Vector2(x0 + pink_w, mid), Color("#8BE9D0"), 2.0)
	draw_line(Vector2(x0 + pink_w, mid), Vector2(w, mid), Color("#4D6B67"), 2.0)
