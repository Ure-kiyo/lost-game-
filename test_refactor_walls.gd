extends Node

var game: Node3D
var frame := 0
var phase := 0
var checks: Array = []

func _ready() -> void:
	game = load("res://scenes/game/Game3D.tscn").instantiate()
	add_child(game)

func _process(_delta: float) -> void:
	frame += 1
	if frame < 8:
		return
	match phase:
		0:
			_run_walls()
			_open_main_door()
			phase = 1
			frame = 0
		1:
			if frame >= 95:
				_gap_clear()
				_dump()
				get_tree().quit()

func _run_walls() -> void:
	var m: LevelMeasure = game._measure
	var f: AABB = m.floor_rect
	var y := m.walk_y + 0.8
	var c := Vector3(f.get_center().x, y, f.get_center().z)
	var gap: Vector2 = m.doorway_gap(game._door)
	var mid_z := (gap.x + gap.y) / 2.0
	_hit(c, Vector3(-1, 0, 0), "west wall (solid side)")
	_hit(c, Vector3(1, 0, 0), "east wall")
	_hit(c, Vector3(0, 0, -1), "north wall")
	_hit(c, Vector3(0, 0, 1), "south wall")
	_hit(c, Vector3(-1, 0, -1).normalized(), "NW corner")
	_hit(c, Vector3(1, 0, -1).normalized(), "NE corner")
	_hit(c, Vector3(1, 0, 1).normalized(), "SE corner")
	_hit(c, Vector3(-1, 0, 1).normalized(), "SW corner")
	_hit(c, Vector3(0, -1, 0), "floor")
	_hit(c, Vector3(0, 1, 0), "ceiling")
	var gap_start := Vector3(f.position.x + 0.1, y, mid_z)
	_hit(gap_start, Vector3(-1, 0, 0), "closed door blocks gap")

func _open_main_door() -> void:
	for d in game._doors.doors:
		if d.get("node") == game._door:
			game._doors.open_entry(d)
			return

func _gap_clear() -> void:
	var m: LevelMeasure = game._measure
	var f: AABB = m.floor_rect
	var y := m.walk_y + 0.8
	var gap: Vector2 = m.doorway_gap(game._door)
	var mid_z := (gap.x + gap.y) / 2.0
	var start := Vector3(f.position.x + 0.1, y, mid_z)
	var hit := _raycast(start, Vector3(-1, 0, 0), 2.0)
	var clear := hit.is_empty()
	if not clear:
		var col: Object = hit["collider"]
		var body: Node3D = col as Node3D
		print("OPEN-GAP HIT collider=", body.name if body else "null", " parent=", body.get_parent().name if body and body.get_parent() else "-", " cls=", col.get_class(), " x=", hit["position"].x, " z=", hit["position"].z, " door_y=", game._door.global_position.y)
	checks.append({"label": "open door gap clear", "ok": clear})

func _hit(from: Vector3, dir: Vector3, label: String) -> void:
	var hit := _raycast(from, dir, 30.0)
	var d: float = 0.0 if hit.is_empty() else (hit["position"] - from).length()
	var ok: bool = not hit.is_empty() and d < 15.0
	checks.append({"label": label, "ok": ok, "d": d})

func _raycast(from: Vector3, dir: Vector3, max_dist: float) -> Dictionary:
	var space := game.get_world_3d().direct_space_state
	var params := PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = from + dir * max_dist
	params.collision_mask = 1
	params.exclude = []
	return space.intersect_ray(params)

func _dump() -> void:
	var failed := 0
	for c in checks:
		print("WALL ", c["label"], " ok=", c["ok"], " d=", c.get("d", "-"))
		if not c["ok"]:
			failed += 1
	print("WALL_RESULT_FAILURES=", failed)
