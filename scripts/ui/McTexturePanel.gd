class_name McTexturePanel
extends PanelContainer
## PanelContainer that draws a tiled Minecraft texture behind its content,
## plus an optional translucent scrim overlay. Mirrors the BlockPanel from
## the LOST web reference.

var tile_texture: Texture2D
var tile_size := Vector2(32, 32)
var overlay := Color(0.114, 0.094, 0.122, 0.78)
var draw_scrim := true


func _ready() -> void:
	resized.connect(queue_redraw)


func set_tile(t: Texture2D, ts: Vector2 = Vector2(32, 32), ov: Color = Color(0.114, 0.094, 0.122, 0.78)) -> void:
	tile_texture = t
	tile_size = ts
	overlay = ov
	queue_redraw()


func set_scrim(enabled: bool) -> void:
	draw_scrim = enabled
	queue_redraw()


func _draw() -> void:
	var s := size
	if s.x <= 1.0 or s.y <= 1.0:
		return
	if tile_texture != null:
		var cols := maxi(1, int(ceil(s.x / tile_size.x)))
		var rows := maxi(1, int(ceil(s.y / tile_size.y)))
		for y in range(rows):
			for x in range(cols):
				draw_texture_rect(tile_texture, Rect2(Vector2(x, y) * tile_size, tile_size), false)
		if draw_scrim and overlay.a > 0.0:
			draw_rect(Rect2(Vector2.ZERO, s), overlay, true)
	else:
		draw_rect(Rect2(Vector2.ZERO, s), overlay, true)
