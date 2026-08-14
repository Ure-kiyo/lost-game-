class_name ParticleLayer
extends Control
## Full-screen ambient particle layer matching the web reference's
## Particles component: 14 drifting sakura petals + 8 falling snow specks.

var _parts: Array = []
var _pink := Color("#8BE9D0")
var _snow := Color(0.929, 0.843, 0.678, 0.9)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 22:
		_parts.append(_new(i < 14))


func _new(petal: bool) -> Dictionary:
	return {
		"x": randf() * 1320.0,
		"y": -30.0 + randf() * 60.0,
		"speed": (22.0 + randf() * 30.0) if petal else (16.0 + randf() * 20.0),
		"sway": randf() * TAU,
		"drift": (40.0 + randf() * 30.0) if petal else (10.0 + randf() * 16.0),
		"rot": randf() * TAU,
		"rot_speed": (0.8 + randf() * 3.5) if petal else 0.0,
		"size": (4.0 + randf() * 3.0) if petal else 4.0,
		"petal": petal,
	}


func _process(delta: float) -> void:
	var h := size.y if size.y > 0.0 else 720.0
	var w := size.x if size.x > 0.0 else 1280.0
	for i in range(_parts.size() - 1, -1, -1):
		var p: Dictionary = _parts[i]
		p["sway"] += delta * 2.0
		p["x"] += (sin(p["sway"]) * 26.0 + p["drift"]) * delta
		p["y"] += p["speed"] * delta
		p["rot"] += p["rot_speed"] * delta
		if p["y"] > h + 24.0 or p["x"] < -40.0 or p["x"] > w + 40.0:
			_parts[i] = _new(p["petal"])
	queue_redraw()


func _draw() -> void:
	for p in _parts:
		var s: float = p["size"]
		draw_set_transform(Vector2(p["x"], p["y"]), p["rot"], Vector2.ONE)
		draw_rect(Rect2(-s * 0.5, -s * 0.5, s, s), _pink if p["petal"] else _snow)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
