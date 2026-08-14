class_name LevelMeasure
extends RefCounted
## Answers geometry questions about the imported room: which mesh is the hollow
## shell (largest XZ footprint), where its interior floor sits, where the door
## gap is, and where a clear spawn point would be. Game3D asks these in several
## places, so the numbers always come from one source.

var floor_rect := AABB()
var walk_y := 0.0
var ceiling_y := 0.0
var room_half_h := 1.0


## Finds the room shell and records its interior floor plane. ignore usually
## holds the cloud and door meshes so they never win the footprint contest.
func measure(root: Node3D, ignore: Array = []) -> void:
	var shell := _largest_footprint(root, ignore)
	walk_y = shell.position.y + 0.01
	ceiling_y = shell.end.y
	room_half_h = (ceiling_y - walk_y) * 0.5
	floor_rect = AABB(
		Vector3(shell.position.x, walk_y - 0.01, shell.position.z),
		Vector3(shell.size.x, 0.01, shell.size.z))


## The passable opening in the west wall, aligned with the visible door slab:
## its world-space z-extent, padded a touch. Falls back to a sane value when
## the door is missing.
func doorway_gap(door: Node3D) -> Vector2:
	if door == null:
		return Vector2(-4.875, -3.342)
	var d: AABB = door.global_transform * door.get_aabb()
	# 0.55 m padding on each side so the wall opening is comfortably wider
	# than the player capsule (radius 0.38) and leaves no lip to snag on.
	return Vector2(d.position.z - 0.55, d.end.z + 0.55)


## Finds a clear spot on the floor top so the player never spawns inside a
## prop. Prefers a central point (good view of the level); falls back to the
## most open corner if the center is blocked.
func clear_spawn(root: Node3D, ignore: Array = []) -> Vector2:
	var obstacles := _obstacle_rects(root, ignore)
	var center := floor_rect.get_center()
	var preferred := Vector2(center.x + 1.0, center.z)
	if _clearance(preferred, obstacles) >= 0.8:
		return preferred

	var best := preferred
	var best_clear := -1.0
	var step := 0.5
	var x := floor_rect.position.x + 1.0
	while x <= floor_rect.end.x - 1.0:
		var z := floor_rect.position.z + 1.0
		while z <= floor_rect.end.z - 1.0:
			var clear := _clearance(Vector2(x, z), obstacles)
			if clear > best_clear:
				best_clear = clear
				best = Vector2(x, z)
			z += step
		x += step
	return best


func _largest_footprint(root: Node3D, ignore: Array) -> AABB:
	var result := AABB()
	var best_area := 0.0
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if ignore.has(m):
			continue
		var aabb: AABB = m.global_transform * m.get_aabb()
		var area := aabb.size.x * aabb.size.z
		if area > best_area:
			best_area = area
			result = aabb
	return result


func _obstacle_rects(root: Node3D, ignore: Array) -> Array:
	var rects: Array = []
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if ignore.has(m):
			continue
		var aabb: AABB = m.global_transform * m.get_aabb()
		if aabb.position.y > floor_rect.end.y + 0.5:
			continue
		if aabb.position.x <= floor_rect.position.x + 0.01 \
			and aabb.end.x >= floor_rect.end.x - 0.01 \
			and aabb.position.z <= floor_rect.position.z + 0.01 \
			and aabb.end.z >= floor_rect.end.z - 0.01:
			continue
		rects.append(Rect2(aabb.position.x, aabb.position.z, aabb.size.x, aabb.size.z))
	return rects


## Distance from p to the nearest obstacle rectangle (0 when inside one).
func _clearance(p: Vector2, obstacles: Array) -> float:
	var best := 100.0
	for r in obstacles:
		var dx := maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
		var dz := maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
		best = minf(best, sqrt(dx * dx + dz * dz))
	return best
