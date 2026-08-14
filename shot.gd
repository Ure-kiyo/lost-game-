extends Node

var frames := 0


func _ready() -> void:
	var scene := load("res://scenes/game/Game3D.tscn")
	var level: Node = scene.instantiate()
	add_child(level)
	await get_tree().process_frame
	var cam := Camera3D.new()
	cam.current = true
	cam.position = Vector3(-1.6, 8.0, 0.6)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	add_child(cam)
	get_viewport().size = Vector2i(1280, 800)


func _process(_delta: float) -> void:
	frames += 1
	if frames == 20:
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://shot_top.png")
		print("SHOT saved res://shot_top.png")
		get_tree().quit(0)
