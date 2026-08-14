extends Node3D
## LOST 3D level — two connected rooms.
## Room 1: n.modle.glb  (main room, cloud/anomaly lives here)
## Room 2: scene_one.glb    (second room west of Room 1, entered via corridor)
## Both rooms share one DoorSystem instance and one player.

const LEVEL_SCENE  := preload("res://assets/models/n.modle.glb")
const LEVEL2_SCENE := preload("res://assets/models/scene_one.glb")
const PLAYER_SCENE := preload("res://scenes/game/Player.tscn")

const INTRO_DELAY := 2.0

## Substrings used to identify key nodes in the imported models.
@export var cloud_node_name  := "EyeHighlight_Right"
@export var door_node_name   := "Cube_013"   ## Room 1 exit door (west wall)
@export var door2_node_name  := "Cube_013"   ## Room 2 door (if present)

## True = doors slide up; false = doors swing open.
@export var door_opens_up := true

var _level:  Node3D
var _level2: Node3D
var _cloud:  Node3D
var _door:   Node3D   ## Room 1 → corridor connecting door
var _door2:  Node3D   ## Room 2 interior door (optional)
var _player: CharacterBody3D
var _spawn_point := Vector3.ZERO

var _measure  := LevelMeasure.new()
var _measure2 := LevelMeasure.new()
var _builder:  LevelBuilder
var _builder2: LevelBuilder
var _doors    := DoorSystem.new()
var _hud      := GameHud.new()

var _intro_timer := INTRO_DELAY


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	# ── Room 1 (n.modle.glb) ────────────────────────────────────────────────
	_level = LEVEL_SCENE.instantiate()
	add_child(_level)

	_cloud = NodeScan.find(_level, cloud_node_name)
	if _cloud == null:
		_cloud = NodeScan.find_any(_level, ["Eye"])
	_door = NodeScan.find(_level, door_node_name)
	if _door == null:
		_door = NodeScan.find_any(_level, ["Cube", "13"])

	_measure.measure(_level, [_cloud, _door])
	_builder = LevelBuilder.new(self, _level, _measure, _cloud, _door)
	_builder.build()   # builds environment, floor, walls, props, door collision

	# ── Room 2 (scene_one.glb) ──────────────────────────────────────────────
	_level2 = LEVEL2_SCENE.instantiate()
	add_child(_level2)

	# Measure Room 2 at its default origin to get natural dimensions.
	_measure2.measure(_level2, [])

	# Place Room 2 so its east edge sits just past Room 1's exit vestibule
	# (vestibule extends from x0 to x0 - 3.3; we leave a 0.5 m breathing gap).
	var x0            := _measure.floor_rect.position.x
	var gap           := _measure.doorway_gap(_door)
	var gap_center_z  := (gap.x + gap.y) / 2.0
	var target_east_x := x0 - 3.3 - 0.5

	_level2.position = Vector3(
		target_east_x - _measure2.floor_rect.end.x,         # align east edge
		_measure.walk_y - _measure2.walk_y,                  # align floors
		gap_center_z - _measure2.floor_rect.get_center().z   # center on doorway
	)

	# Re-measure Room 2 in world space now that it has been repositioned.
	_measure2.measure(_level2, [])

	# Find Room 2's door (optional — scene_one may not have one named the same).
	_door2 = NodeScan.find(_level2, door2_node_name)
	if _door2 == null:
		_door2 = NodeScan.find_any(_level2, ["Door", "door"])

	# Build Room 2 physics — solid walls, no west exit, east wall open for entry.
	_builder2 = LevelBuilder.new(self, _level2, _measure2, null, _door2)
	_builder2.add_env = false   # WorldEnvironment already added by _builder
	_builder2.build_final_room()

	# ── Door system ──────────────────────────────────────────────────────────
	_doors.setup(_level, _door, _builder.door_col, self)
	_doors.opens_up = door_opens_up
	# Register Room 2's door if it exists.
	if _door2 != null:
		_doors.add_door(_level2, _door2, _builder2.door_col)

	# ── Player & HUD ─────────────────────────────────────────────────────────
	_spawn_player()
	_hud.build(self)
	# Optional: hook the memorize-phase timeout (e.g. to lock doors or add FX).
	_hud.on_timeout = func(): _on_memorize_done()


func _process(delta: float) -> void:
	if _player == null:
		return
	# Respawn if the player falls below the floor.
	if _player.global_position.y < _measure.floor_rect.position.y - 0.5:
		_player.global_position = _spawn_point
	if _hud.active:
		_hud.update(delta)
	elif not _hud.finished:
		_intro_timer -= delta
		if _intro_timer <= 0.0:
			_hud.start()
	_doors.update(_player, _hud.door_prompt, delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file("res://scenes/main/Main.tscn")


## Called when the 30-second memorize timer finishes.
func _on_memorize_done() -> void:
	print("LOST: memorize phase done — exploration unlocked")
	# TODO: trigger anomaly swap, HUD transition, etc.


func _spawn_player() -> void:
	_player = PLAYER_SCENE.instantiate() as CharacterBody3D
	add_child(_player)

	# Attach the cloud visual to the player.
	var cloud_spot := Vector3.ZERO
	if _cloud:
		cloud_spot = _cloud.global_position
	if _cloud and _cloud.get_parent():
		_cloud.get_parent().remove_child(_cloud)
		var visual := _player.get_node_or_null("Visual") as Node3D
		if visual:
			visual.add_child(_cloud)
			_cloud.position = Vector3(0, 0.9, 0)
			_cloud.scale    = Vector3(2.5, 2.5, 2.5)
			_cloud.rotation = Vector3.ZERO
			visual.visible  = false

	# Place the player near the cloud (or a clear floor spot).
	if cloud_spot != Vector3.ZERO:
		var spawn := Vector3(cloud_spot.x, _measure.floor_rect.end.y + 0.5, cloud_spot.z - 1.0)
		_player.global_position = spawn
	else:
		var spot := _measure.clear_spawn(_level, [_cloud, _door])
		_player.global_position = Vector3(spot.x, _measure.floor_rect.end.y + 0.5, spot.y)

	_spawn_point = _player.global_position

	# Play-bounds cover both rooms so the player can freely traverse between them.
	if _player.has_method("set_play_bounds"):
		var min_x := minf(_measure.floor_rect.position.x - 4.3,  _measure2.floor_rect.position.x - 1.0)
		var max_x := maxf(_measure.floor_rect.end.x + 0.6,        _measure2.floor_rect.end.x  + 0.6)
		var min_z := minf(_measure.floor_rect.position.z - 0.8,   _measure2.floor_rect.position.z - 0.8)
		var max_z := maxf(_measure.floor_rect.end.z + 0.8,        _measure2.floor_rect.end.z  + 0.8)
		_player.set_play_bounds(Rect2(min_x, min_z, max_x - min_x, max_z - min_z))

	print("LOST: player spawn  = ", _player.global_position)
	print("LOST: Room 1 bounds = ", _measure.floor_rect)
	print("LOST: Room 2 bounds = ", _measure2.floor_rect)
