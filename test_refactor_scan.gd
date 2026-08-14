extends Node

var game: Node3D
var frame := 0

func _ready() -> void:
	game = load("res://scenes/game/Game3D.tscn").instantiate()
	add_child(game)

func _process(_delta: float) -> void:
	frame += 1
	if frame < 8:
		return
	for n in game.find_children("*", "StaticBody3D", true, false):
		var shape_count := 0
		for c in n.get_children():
			if c is CollisionShape3D:
				shape_count += 1
		print("BODY name='", n.name, "' parent=", n.get_parent().name, " pos=", n.global_position, " shapes=", shape_count)
	print("--- door node: ", game._door, " name=", game._door.name if game._door else "-", " parent=", game._door.get_parent().name if game._door and game._door.get_parent() else "-")
	get_tree().quit()
