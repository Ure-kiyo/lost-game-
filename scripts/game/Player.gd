class_name CloudPlayer
extends CharacterBody3D
## LOST first-person cloud character controller.
## Move with arrow keys or WASD, Space to jump, Shift to sprint.
## Hold Ctrl to crawl (crouch down low).
## Mouse looks around; E (interact) is handled by the level (door).

const WALK_SPEED := 4.5
const SPRINT_SPEED := 7.0
const JUMP_VELOCITY := 3.55
const MOUSE_SENS := 0.003

## If non-zero, the player is clamped to this 2D area (map bounds) so it
## can never leave the level. Set by the level (Game3D).
var play_bounds := Rect2()

@onready var _camera: Camera3D = get_node_or_null("CamFirst") as Camera3D

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)


func set_play_bounds(bounds: Rect2) -> void:
	play_bounds = bounds


func _ready() -> void:
	# Dedicated layer so the door Area3D triggers detect the player and nothing
	# else (walls, props and the door colliders stay on layer 1).
	collision_layer = 2
	if _camera:
		_camera.current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENS)
		if _camera:
			_camera.rotation.x = clampf(
				_camera.rotation.x - event.relative.y * MOUSE_SENS,
				-1.4, 1.4)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	move_and_slide()
\\looking 
	if play_bounds.size != Vector2.ZERO:
		var p := global_position
		p.x = clampf(p.x, play_bounds.position.x, play_bounds.end.x)
		p.z = clampf(p.z, play_bounds.position.y, play_bounds.end.y)
		global_position = p
