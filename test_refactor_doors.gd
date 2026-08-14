extends Node

var game: Node3D
var frame := 0
var state := "wait"
var idx := 0
var results: Array = []
var wait := 0
var d: Dictionary

func _ready() -> void:
	game = load("res://scenes/game/Game3D.tscn").instantiate()
	add_child(game)

func _process(_delta: float) -> void:
	frame += 1
	if frame < 8:
		return
	match state:
		"wait":
			state = "next"
		"next":
			var doors: Array = game._doors.doors
			if idx >= doors.size():
				_dump()
				get_tree().quit()
				return
			d = doors[idx]
			_place_player(d)
			wait = 0
			state = "approach"
		"approach":
			# Wait until the door's Area3D trigger actually sees the player. The
			# teleport drops the player inside a solid prop, and the physics
			# engine needs a few steps to push them out and update the overlap.
			wait += 1
			if wait > 90:
				results.append(false)
				print("DOOR ", idx, " ", _door_name(d), " never reached trigger")
				idx += 1
				state = "next"
			elif _in_trigger(d):
				_press_e_down()
				state = "down"
		"down":
			_press_e_up()
			wait = 0
			state = "open"
		"open":
			wait += 1
			var n: Node3D = d.get("node")
			var base: Transform3D = d.get("base")
			if wait >= 120 or n.global_position.y >= base.origin.y + 1.85:
				_record()
				idx += 1
				state = "next"

func _door_name(d: Dictionary) -> String:
	var n: Node3D = d.get("node")
	return str(n.name) if n != null else "?"

func _in_trigger(d: Dictionary) -> bool:
	var area: Area3D = d.get("area")
	return area != null and area.has_overlapping_bodies()

func _place_player(d: Dictionary) -> void:
	var n: Node3D = d.get("node")
	var aabb: AABB = n.global_transform * n.get_aabb()
	var c := aabb.get_center()
	var p: CharacterBody3D = game._player
	p.global_position = Vector3(c.x, p.global_position.y, c.z)

func _press_e_down() -> void:
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)

func _press_e_up() -> void:
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = false
	Input.parse_input_event(ev)

func _record() -> void:
	var n: Node3D = d.get("node")
	var col: Variant = d.get("col")
	var base: Transform3D = d.get("base")
	var open_ok: bool = d.get("is_open", false)
	var col_ok := true
	if col is CollisionShape3D:
		col_ok = col.disabled
	elif col is CollisionObject3D:
		col_ok = col.collision_layer == 0 and col.collision_mask == 0
	var y_delta := n.global_position.y - base.origin.y
	print("DOOR ", idx, " ", n.name, " open=", open_ok, " col_off=", col_ok, " y+=", y_delta)
	results.append(open_ok and col_ok and y_delta > 1.5)

func _dump() -> void:
	var all_ok := results.size() == 4 and results.all(func(r): return r == true)
	print("DOOR_RESULT_ALL_OK=", all_ok)
