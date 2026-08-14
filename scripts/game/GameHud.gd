class_name GameHud
extends RefCounted
## Builds the on-screen labels and runs the "memorize the environment" countdown
## at the start of a run. Game3D only feeds it the frame delta while active.

const MEMORIZE_SECONDS := 30.0

var ring: CountdownRing
var memorize_label: Label
var door_prompt: Label
var controls_label: Label

var active := false
var finished := false
var seconds_left := MEMORIZE_SECONDS
## Optional callback fired when the memorize timer reaches zero.
## Set by Game3D: _hud.on_timeout = func(): my_func()
var on_timeout: Callable = Callable()


func build(parent: Node) -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	parent.add_child(layer)

	memorize_label = DesignSystem.pixel_label("", 22, Color("#EDD7AD"))
	memorize_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	memorize_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	memorize_label.offset_left = -320
	memorize_label.offset_right = 320
	memorize_label.offset_top = 26
	memorize_label.offset_bottom = 60
	memorize_label.visible = false
	layer.add_child(memorize_label)

	ring = CountdownRing.new()
	ring.custom_minimum_size = Vector2(90, 90)
	ring.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ring.offset_left = -45
	ring.offset_right = 45
	ring.offset_top = 90
	ring.offset_bottom = 180
	ring.visible = false
	layer.add_child(ring)

	door_prompt = DesignSystem.label("Press E to open", 20, Color("#EDD7AD"))
	door_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	door_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	door_prompt.offset_left = -320
	door_prompt.offset_right = 320
	door_prompt.offset_bottom = -150
	door_prompt.offset_top = -118
	door_prompt.visible = false
	layer.add_child(door_prompt)

	controls_label = DesignSystem.label(
		"Arrows/WASD move · Space jump · Shift sprint · E interact · Esc menu",
		16, Color("#8BE9D0"))
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	controls_label.offset_left = -420
	controls_label.offset_right = 420
	controls_label.offset_bottom = -60
	controls_label.offset_top = -28
	layer.add_child(controls_label)


func start() -> void:
	active = true
	seconds_left = MEMORIZE_SECONDS
	ring.visible = true
	ring.set_ring_color(Color("#8BE9D0"))
	ring.set_fraction(1.0)
	memorize_label.text = "MEMORIZE THE ENVIRONMENT  30"


func update(delta: float) -> void:
	if not active:
		return
	seconds_left -= delta
	if seconds_left <= 0.0:
		finish()
		return
	var left := ceili(seconds_left)
	memorize_label.text = "MEMORIZE THE ENVIRONMENT  %d" % left
	ring.set_fraction(clampf(seconds_left / MEMORIZE_SECONDS, 0.0, 1.0))
	if seconds_left <= 5.0:
		ring.set_ring_color(Color("#9B4F2C"))
	elif seconds_left <= 10.0:
		ring.set_ring_color(Color("#EDD7AD"))


func finish() -> void:
	active = false
	finished = true
	ring.visible = false
	memorize_label.text = "GO!  FIND THE ANOMALY"
	if on_timeout.is_valid():
		on_timeout.call()
