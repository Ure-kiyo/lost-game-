extends Node

var game: Node3D
var frame := 0
var phase := 0

func _ready() -> void:
	game = load("res://scenes/game/Game3D.tscn").instantiate()
	add_child(game)

func _process(_delta: float) -> void:
	frame += 1
	if frame < 8:
		return
	match phase:
		0:
			_inspect()
			_open_main_door()
			phase = 1
			frame = 0
		1:
			if frame >= 95:
				_sweep()
				get_tree().quit()

func _inspect() -> void:
	var d: Node3D = game._door
	var daabb: AABB = d.global_transform * d.get_aabb()
	print("DOOR mesh name=", d.name, " pos=", d.global_position, " aabb=", daabb)
	var m: LevelMeasure = game._measure
	print("GAP=", m.doorway_gap(d))
	for n in game.find_children("*", "StaticBody3D", true, false):
		if n.get_parent().name == "Cube":
			var cs := n.get_node_or_null("CollisionShape3D") as CollisionShape3D
			if cs and cs.shape:
				print("SHELL col shape=", cs.shape.get_class(), " pos=", n.global_position, " shape_pos=", cs.position)
				if cs.shape is BoxShape3D:
					print("  box size=", cs.shape.size)
				elif cs.shape is ConcavePolygonShape3D:
					var face_count: int = cs.shape.get_faces().size()
					print("  trimesh faces=", face_count)
			break
		if n.get_parent().name == "Cube_013":
			print("DOOR-col parent match: shape=", (n.get_node_or_null("CollisionShape3D") as CollisionShape3D).shape.get_class(), " pos=", n.global_position)

func _open_main_door() -> void:
	for dd in game._doors.doors:
		if dd.get("node") == game._door:
			game._doors.open_entry(dd)
			return

func _sweep() -> void:
	var m: LevelMeasure = game._measure
	var f: AABB = m.floor_rect
	var y := m.walk_y + 0.8
	var gap: Vector2 = m.doorway_gap(game._door)
	var z := gap.x
	var clear_min := 999.0
	var clear_max := -999.0
	while z <= gap.y:
		var start := Vector3(f.position.x + 0.1, y, z)
		var hit := _raycast(start, Vector3(-1, 0, 0), 2.0)
		if hit.is_empty():
			clear_min = minf(clear_min, z)
			clear_max = maxf(clear_max, z)
		z += 0.1
	print("SWEEP gap=", gap, " clear_z=", clear_min, "..", clear_max, " width=", clear_max - clear_min)

func _raycast(from: Vector3, dir: Vector3, max_dist: float) -> Dictionary:
	var space := game.get_world_3d().direct_space_state
	var params := PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = from + dir * max_dist
	params.collision_mask = 1
	return space.intersect_ray(params)
