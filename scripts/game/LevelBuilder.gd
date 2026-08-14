class_name LevelBuilder
extends RefCounted
## Gives the imported model real physics: floor, ceiling, the four boundary
## walls with a door gap, the little exit room, per-mesh prop boxes, and the
## room lights. Game3D calls build() once after measuring the level; the solid
## door slab gets its own box (add_door_collision) so the door system can
## disable exactly that one collider when it opens.

var game: Node3D
var level: Node3D
var measure: LevelMeasure
var cloud: Node3D
var door: Node3D

var door_col: CollisionShape3D

## Set to false for Room 2 so the environment is not added a second time.
var add_env := true


func _init(game: Node3D, level: Node3D, measure: LevelMeasure, cloud: Node3D, door: Node3D) -> void:
	self.game = game
	self.level = level
	self.measure = measure
	self.cloud = cloud
	self.door = door


func build() -> void:
	if add_env:
		add_environment()
	fix_layout()
	add_floor_ceiling()
	add_room_light()
	add_boundary_walls()
	add_prop_collisions()
	add_door_collision()


## Simplified build for the final room (Room 2).
## Skips environment (already added), skips exit vestibule, skips doorway
## filtering for props, and leaves the east wall open so the player can
## enter freely from Room 1's corridor.
func build_final_room() -> void:
	if door != null:
		fix_layout()
	add_floor_ceiling()
	add_room_light()
	add_boundary_walls_final()
	add_prop_collisions_simple()
	add_door_collision()   # safe no-op when door == null


func add_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color("#4D6B67")
	mat.sky_horizon_color = Color("#8BE9D0")
	mat.ground_bottom_color = Color("#1D181F")
	mat.ground_horizon_color = Color("#4D6B67")
	sky.sky_material = mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.2
	env_node.environment = env
	game.add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_color = Color("#EDD7AD")
	sun.light_energy = 1.4
	sun.shadow_enabled = false
	game.add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(35, 20, 0)
	fill.light_color = Color("#4D6B67")
	fill.light_energy = 0.4
	game.add_child(fill)


func add_floor_ceiling() -> void:
	var f := measure.floor_rect
	var cx := f.get_center().x
	var cz := f.get_center().z
	var fx := f.size.x + 1.0
	var fz := f.size.z + 1.0

	var floor_body := StaticBody3D.new()
	floor_body.name = "RoomFloor"
	var fs := BoxShape3D.new()
	fs.size = Vector3(fx, 0.2, fz)
	var fcs := CollisionShape3D.new()
	fcs.shape = fs
	floor_body.add_child(fcs)
	floor_body.position = Vector3(cx, measure.walk_y - 0.1, cz)
	game.add_child(floor_body)

	var ceil_body := StaticBody3D.new()
	ceil_body.name = "RoomCeiling"
	var cs := BoxShape3D.new()
	cs.size = Vector3(fx, 0.2, fz)
	var ccs := CollisionShape3D.new()
	ccs.shape = cs
	ceil_body.add_child(ccs)
	ceil_body.position = Vector3(cx, measure.ceiling_y + 0.1, cz)
	game.add_child(ceil_body)


func add_room_light() -> void:
	var light := OmniLight3D.new()
	light.name = "RoomLight"
	var f := measure.floor_rect
	light.position = Vector3(f.get_center().x, measure.walk_y + 1.3, f.get_center().z)
	light.light_color = Color("#EDD7AD")
	light.light_energy = 1.6
	light.omni_range = 9.0
	game.add_child(light)


## Scans every mesh in the doorway column and teleports it out of the way so
## the opening stays clear of any solid props the room might have placed there.
func fix_layout() -> void:
	var gap := measure.doorway_gap(door)
	var x0 := measure.floor_rect.position.x
	var east_x := measure.floor_rect.end.x - 0.5
	for m in level.find_children("*", "MeshInstance3D", true, false) as Array:
		if m == door or m == null:
			continue
		var aabb: AABB = m.global_transform * m.get_aabb()
		# Doorway column: anything within 2 m of the west wall AND overlapping the gap z-range.
		var in_z := aabb.position.z < gap.y + 0.3 and aabb.end.z > gap.x - 0.3
		var in_x := aabb.end.x > x0 - 1.5 and aabb.position.x < x0 + 2.0
		if in_z and in_x:
			# Push it against the east wall, keeping its y unchanged.
			var c := aabb.get_center()
			m.global_position += Vector3(east_x - c.x, 0.0, 0.0)


## Invisible walls around the interior floor so the player can't walk out of
## the room; they span from floor to ceiling. The west wall has a doorway gap
## aligned with the door so the only way out is through the door, which leads
## into the enclosed exit room (_exit_room).
func add_boundary_walls() -> void:
	var f := measure.floor_rect
	var cx := f.get_center().x
	var cz := f.get_center().z
	var fx := f.size.x + 2.0
	var fz := f.size.z + 2.0
	var depth := 0.4
	var wall_h := measure.room_half_h * 2.0 + 0.4
	var wall_y := measure.walk_y + measure.room_half_h
	var x0 := f.position.x
	var x1 := f.end.x
	var z0 := f.position.z
	var z1 := f.end.z
	# North + South walls span the full width.
	_invisible_box(Vector3(cx, wall_y, z0 - depth / 2.0), Vector3(fx, wall_h, depth))
	_invisible_box(Vector3(cx, wall_y, z1 + depth / 2.0), Vector3(fx, wall_h, depth))
	# East wall spans the full length.
	_invisible_box(Vector3(x1 + depth / 2.0, wall_y, cz), Vector3(depth, wall_h, fz))
	# West wall: leave a gap that is the door gap plus an extra 0.4 m buffer
	# on each side so the invisible wall never clips the actual opening.
	var gap := measure.doorway_gap(door)
	var gap_z0 := gap.x - 0.4
	var gap_z1 := gap.y + 0.4
	_invisible_box(Vector3(x0 - depth / 2.0, wall_y, (z0 + gap_z0) / 2.0), Vector3(depth, wall_h, maxf(gap_z0 - z0, 0.01)))
	_invisible_box(Vector3(x0 - depth / 2.0, wall_y, (gap_z1 + z1) / 2.0), Vector3(depth, wall_h, maxf(z1 - gap_z1, 0.01)))
	# Exit room attached to the west side of the doorway.
	_exit_room()


## Every mesh in the level becomes a solid box (from its world AABB) so nothing
## can be walked through, and every box has a flat top the player can jump onto.
## The building shell (already replaced by the boundary walls/floor/ceiling),
## the cloud, the door and the thin bits sitting inside the doorway are left
## out so the only exit stays passable.
func add_prop_collisions() -> void:
	var f := measure.floor_rect
	var x0 := f.position.x
	var gap := measure.doorway_gap(door)
	for m in level.find_children("*", "MeshInstance3D", true, false):
		if m == cloud or m == door:
			continue
		var aabb: AABB = m.global_transform * m.get_aabb()
		if aabb.size.x >= f.size.x - 0.5 and aabb.size.z >= f.size.z - 0.5:
			continue  # building shell (hollow box)
		if aabb.end.y > measure.ceiling_y - 0.4:
			continue  # ceiling panels/slabs are part of the room shell
		var c := aabb.get_center()
		if aabb.size.y < 0.2:
			continue  # flat dressing (rugs, mats, wall art): the floor already carries the player
		# Doorway exclusion: skip anything inside the door passage column.
		# Zone is ±3 m around the west wall (x0) and the full gap z-range ±0.6.
		var gap2 := measure.doorway_gap(door)
		var in_pass := aabb.position.z < gap2.y + 0.6 and aabb.end.z > gap2.x - 0.6
		var on_frame := aabb.position.x < x0 + 3.0 and aabb.end.x > x0 - 2.5
		if in_pass and on_frame:
			continue  # doorway column — no solid box, passage must stay clear
		var size := aabb.size + Vector3(0.04, 0.04, 0.04)
		var body := StaticBody3D.new()
		body.name = "PropCol_" + str(m.name)
		var shape := BoxShape3D.new()
		shape.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
		var cs := CollisionShape3D.new()
		cs.shape = shape
		body.add_child(cs)
		body.position = c
		game.add_child(body)


## Gives the decorative door a solid collision so it really blocks the doorway
## until opened. The collision box fills the whole doorway gap (floor to
## ceiling, full gap width) so the player can neither walk around the short
## door slab nor jump over it. It is a sibling of the door (world space) and is
## simply disabled when the door opens, so it never needs to follow the mesh.
func add_door_collision() -> void:
	if door == null:
		return
	var body := StaticBody3D.new()
	body.name = "DoorCol"
	var shape := BoxShape3D.new()
	var x0 := measure.floor_rect.position.x
	var gap := measure.doorway_gap(door)
	var gap_z0 := gap.x
	var gap_z1 := gap.y
	shape.size = Vector3(0.9, measure.ceiling_y - measure.walk_y + 0.2, gap_z1 - gap_z0 + 0.3)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	body.position = Vector3(x0, (measure.walk_y + measure.ceiling_y) / 2.0, (gap_z0 + gap_z1) / 2.0)
	game.add_child(body)
	door_col = cs


## A small enclosed room just outside the door so the doorway leads somewhere
## instead of dumping the player outside the map. Floor, ceiling and walls are
## both collidable and visible (kept inside the map bounds).
func _exit_room() -> void:
	var f := measure.floor_rect
	var x0 := f.position.x
	var xw := x0 - 3.3
	var gap := measure.doorway_gap(door)
	var z0 := gap.x - 0.55
	var z1 := gap.y + 0.55
	var depth := 0.4
	var wall_h := measure.room_half_h * 2.0 + 0.4
	var wall_y := measure.walk_y + measure.room_half_h
	# Far west wall + north + south side walls.
	_solid_box(Vector3(xw - depth / 2.0, wall_y, (z0 + z1) / 2.0), Vector3(depth, wall_h, z1 - z0 + depth))
	_solid_box(Vector3((xw + x0) / 2.0, wall_y, z0 - depth / 2.0), Vector3(x0 - xw + depth, wall_h, depth))
	_solid_box(Vector3((xw + x0) / 2.0, wall_y, z1 + depth / 2.0), Vector3(x0 - xw + depth, wall_h, depth))
	# Floor + ceiling.
	_solid_box(Vector3((xw + x0) / 2.0, measure.walk_y - 0.1, (z0 + z1) / 2.0), Vector3(x0 - xw + 1.0, 0.2, z1 - z0 + 1.0), Color("#e7d995"))
	_solid_box(Vector3((xw + x0) / 2.0, measure.ceiling_y + 0.1, (z0 + z1) / 2.0), Vector3(x0 - xw + 1.0, 0.2, z1 - z0 + 1.0), Color("#4D6B67"))


## A solid box with no visible mesh, used for the invisible boundary walls.
func _invisible_box(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "BoundaryWall"
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	body.position = center
	game.add_child(body)


## A solid, visible box used to build the exit room.
func _solid_box(center: Vector3, size: Vector3, color: Color = Color("#4D6B67")) -> void:
	var body := StaticBody3D.new()
	body.name = "ExitRoom"
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	box.material = mat
	mesh.mesh = box
	body.add_child(mesh)
	body.position = center
	game.add_child(body)


## Boundary walls for the final room (Room 2).
## North, South and West walls are solid; the East wall is intentionally
## omitted so the player can walk in from Room 1's exit corridor.
func add_boundary_walls_final() -> void:
	var f      := measure.floor_rect
	var cx     := f.get_center().x
	var cz     := f.get_center().z
	var fx     := f.size.x + 2.0
	var fz     := f.size.z + 2.0
	var depth  := 0.4
	var wall_h := measure.room_half_h * 2.0 + 0.4
	var wall_y := measure.walk_y + measure.room_half_h
	# North wall (min-Z side).
	_invisible_box(Vector3(cx, wall_y, f.position.z - depth / 2.0), Vector3(fx, wall_h, depth))
	# South wall (max-Z side).
	_invisible_box(Vector3(cx, wall_y, f.end.z + depth / 2.0), Vector3(fx, wall_h, depth))
	# West wall — dead end of Room 2.
	_invisible_box(Vector3(f.position.x - depth / 2.0, wall_y, cz), Vector3(depth, wall_h, fz))
	# East wall intentionally absent — player enters from Room 1's corridor.


## Prop collisions for Room 2: every mesh gets a solid box except the
## building shell, ceiling panels and flat dressing. No doorway filtering
## is needed since Room 2 has no internal passage to keep clear.
func add_prop_collisions_simple() -> void:
	var f := measure.floor_rect
	for m in level.find_children("*", "MeshInstance3D", true, false):
		if m == cloud or m == door:
			continue
		var aabb: AABB = m.global_transform * m.get_aabb()
		if aabb.size.x >= f.size.x - 0.5 and aabb.size.z >= f.size.z - 0.5:
			continue  # building shell — already covered by boundary walls + floor
		if aabb.end.y > measure.ceiling_y - 0.4:
			continue  # ceiling panels / structural slabs
		if aabb.size.y < 0.2:
			continue  # flat dressing (rugs, mats, decals)
		var size := aabb.size + Vector3(0.04, 0.04, 0.04)
		var body := StaticBody3D.new()
		body.name = "PropCol_R2_" + str(m.name)
		var shape := BoxShape3D.new()
		shape.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
		var cs := CollisionShape3D.new()
		cs.shape = shape
		body.add_child(cs)
		body.position = aabb.get_center()
		game.add_child(body)

