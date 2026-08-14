class_name DoorSystem
extends RefCounted
## Tracks every brown "door" in the room: the real exit door plus the tall
## wardrobe and shelf panels that look like doors. Each door gets an Area3D
## trigger with a CollisionShape3D, so proximity is physics-based: when the
## player presses E while inside a trigger, the door toggles open/closed —
## sliding up (or swinging), with its collider disabled/enabled to match.
## Once opened, the door auto-closes a moment after the player walks through it.

const MAX_REACH := 3.5
const EXTRA_DOOR_NAMES := ["Cube_001", "Cube_056", "Cube_059"]
## The player's collision layer (set in Player.gd). Door triggers only detect it.
const PLAYER_LAYER := 2
## How much the trigger box grows beyond the door's visual AABB on each side.
const TRIGGER_MARGIN := Vector3(1.2, 1.4, 1.2)
const OPEN_RISE := 1.9
const OPEN_SWING := PI / 2.0
## How long (seconds) an open door stays open after the player crosses to the
## far side, before it closes itself.
const AUTO_CLOSE_DELAY := 0.8

var level: Node3D
var doors: Array = []
## True slides doors up out of the frame; false swings them open.
var opens_up := true


func setup(level: Node3D, main_door: Node3D, main_col: Variant, props_root: Node3D) -> void:
	self.level = level
	doors.clear()
	if main_door != null:
		doors.append(_entry(main_door, main_col))
	for name in EXTRA_DOOR_NAMES:
		var n := NodeScan.find(level, name)
		if n == null:
			continue
		doors.append(_entry(n, props_root.get_node_or_null("PropCol_" + name)))


## Registers a door that belongs to a different room (e.g. Room 2).
## trigger_root is the scene root to parent the Area3D trigger to.
func add_door(trigger_root: Node3D, door_node: Node3D, col: Variant) -> void:
	if door_node == null:
		return
	doors.append({
		"node":    door_node,
		"col":     col,
		"is_open": false,
		"base":    door_node.global_transform,
		"area":    _make_trigger_in(door_node, trigger_root),
	})


## Called every frame: lights the prompt on the nearest door whose trigger the
## player is inside, and toggles it when E is pressed. Reach is measured to the
## door's visual center (the node origin may sit far from the visible slab, so
## the AABB is the reliable reference).
func update(player: Node3D, prompt: Label, delta: float) -> void:
	if player == null:
		return
	_auto_close(player, delta)
	var target: Dictionary = {}
	var best := MAX_REACH
	for d in doors:
		var n: Node3D = d.get("node")
		if n == null:
			continue
		var area: Area3D = d.get("area")
		if area == null or not area.has_overlapping_bodies():
			continue
		var aabb: AABB = n.global_transform * n.get_aabb()
		var dist := player.global_position.distance_to(aabb.get_center())
		if dist < best:
			best = dist
			target = d
	prompt.visible = target.size() > 0
	if target.size() > 0:
		prompt.text = "Press E to close" if target.get("is_open", false) else "Press E to open"
		if Input.is_action_just_pressed("interact"):
			toggle_entry(target)


func toggle_entry(d: Dictionary) -> void:
	if d.get("is_open", false):
		close_entry(d)
	else:
		open_entry(d)


func open_entry(d: Dictionary) -> void:
	if d.get("is_open", false):
		return
	d["is_open"] = true
	d["base_side"] = 0.0
	d["close_timer"] = 0.0
	var n: Node3D = d.get("node")
	if n == null:
		return
	_animate(n, d, true)
	_disable_col(d)


func close_entry(d: Dictionary) -> void:
	if not d.get("is_open", false):
		return
	d["is_open"] = false
	d["base_side"] = 0.0
	d["close_timer"] = 0.0
	var n: Node3D = d.get("node")
	if n == null:
		return
	_animate(n, d, false)
	_enable_col(d)


## While a door is open, watches which side of the door plane the player is on.
## The moment they stand fully on the far side, the auto-close timer starts;
## walking back to the opening side cancels it. When it runs out, the door
## closes itself behind the player.
func _auto_close(player: Node3D, delta: float) -> void:
	for d in doors:
		if not d.get("is_open", false):
			continue
		var n: Node3D = d.get("node")
		if n == null:
			continue
		var aabb: AABB = n.global_transform * n.get_aabb()
		var side := signf((player.global_position - aabb.get_center()).dot(_pass_axis(aabb)))
		var base: float = d.get("base_side", 0.0)
		if base == 0.0:
			# First frame after opening: remember which side the player opened from.
			d["base_side"] = side
			continue
		var t: float = d.get("close_timer", 0.0)
		if side != 0.0 and side != base:
			t += delta
			if t >= AUTO_CLOSE_DELAY:
				d["close_timer"] = 0.0
				d["base_side"] = 0.0
				close_entry(d)
				continue
		else:
			t = 0.0
		d["close_timer"] = t


## The world axis the player walks along to get through a door: the thin
## horizontal dimension of the door's world AABB (the doorway opens along it).
func _pass_axis(aabb: AABB) -> Vector3:
	return Vector3.RIGHT if aabb.size.x <= aabb.size.z else Vector3.BACK


func _animate(n: Node3D, d: Dictionary, opening: bool) -> void:
	var old: Tween = d.get("tween", null)
	if old != null and old.is_valid():
		old.kill()
	var base: Transform3D = d.get("base")
	var tween := n.create_tween()
	if opens_up:
		var y := base.origin.y + (OPEN_RISE if opening else 0.0)
		tween.tween_property(n, "global_position:y", y, 1.2)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		var yaw := base.basis.get_euler().y + (OPEN_SWING if opening else 0.0)
		tween.tween_property(n, "rotation:y", yaw, 1.0)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	d["tween"] = tween


func _disable_col(d: Dictionary) -> void:
	var col: Variant = d.get("col", null)
	if col is CollisionShape3D:
		col.set_deferred("disabled", true)
	elif col is CollisionObject3D:
		# A physics body (prop box): remember its layers, then drop them all so
		# the player can walk through.
		if d.get("col_layer", -1) < 0:
			d["col_layer"] = col.collision_layer
			d["col_mask"] = col.collision_mask
		col.set_deferred("collision_layer", 0)
		col.set_deferred("collision_mask", 0)


func _enable_col(d: Dictionary) -> void:
	var col: Variant = d.get("col", null)
	if col is CollisionShape3D:
		col.set_deferred("disabled", false)
	elif col is CollisionObject3D:
		col.set_deferred("collision_layer", d.get("col_layer", 1))
		col.set_deferred("collision_mask", d.get("col_mask", 1))


func _entry(n: Node3D, col: Variant) -> Dictionary:
	return {
		"node": n,
		"col": col,
		"is_open": false,
		"base": n.global_transform,
		"area": _make_trigger(n),
	}


## Builds the physics trigger that stands in for the door's slab: an Area3D
## with a BoxShape3D sized to the door's world AABB plus a margin, so the E
## prompt appears only when the player actually stands near the door.
func _make_trigger(n: Node3D) -> Area3D:
	var area := Area3D.new()
	area.name = "DoorTrigger_" + str(n.name)
	area.collision_layer = 0
	area.collision_mask = PLAYER_LAYER
	var aabb: AABB = n.global_transform * n.get_aabb()
	var shape := BoxShape3D.new()
	shape.size = aabb.size + TRIGGER_MARGIN
	var cs := CollisionShape3D.new()
	cs.shape = shape
	area.add_child(cs)
	level.add_child(area)
	area.global_position = aabb.get_center()
	return area


## Same as _make_trigger but parents the Area3D to root instead of self.level.
## Used when registering doors that live in a different room scene.
func _make_trigger_in(n: Node3D, root: Node3D) -> Area3D:
	var area := Area3D.new()
	area.name = "DoorTrigger_" + str(n.name)
	area.collision_layer = 0
	area.collision_mask = PLAYER_LAYER
	var aabb: AABB = n.global_transform * n.get_aabb()
	var shape := BoxShape3D.new()
	shape.size = aabb.size + TRIGGER_MARGIN
	var cs := CollisionShape3D.new()
	cs.shape = shape
	area.add_child(cs)
	root.add_child(area)
	area.global_position = aabb.get_center()
	return area
