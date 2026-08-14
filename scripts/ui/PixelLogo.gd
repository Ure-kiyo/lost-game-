class_name PixelLogo
extends Control
## Pixel-art "LOST" wordmark, faithful port of the Figma "Pixel-Art Logo
## Design" source: hand-crafted 5x7 pixel letters in light grey with a single
## cyan "anomaly" pixel lodged inside the O that glitches sideways on a slow
## loop. Drawn with draw_rect so every pixel stays perfectly crisp.

const PIXEL := 12.0
const PAD := 2
const GAP := 2
const CYCLE := 4.5
const INK := Color("#DEDEDE")
const ANOMALY := Color("#00E5CC")

const BITMAPS := {
	"L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
	"O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
	"S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
	"T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
}
const WORD := ["L", "O", "S", "T"]

var _t := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(30 * PIXEL, 11 * PIXEL)


func _process(delta: float) -> void:
	_t = fmod(_t + delta, CYCLE)
	queue_redraw()


func _draw() -> void:
	for i in WORD.size():
		var ox := (PAD + i * (5 + GAP)) * PIXEL
		var rows: PackedStringArray = BITMAPS[WORD[i]]
		for ry in rows.size():
			var cells := rows[ry]
			for cx in cells.length():
				if cells[cx] == "1":
					draw_rect(Rect2(ox + cx * PIXEL, (PAD + ry) * PIXEL, PIXEL, PIXEL), INK)
	# The anomaly: a cyan pixel that does not belong, glitching sideways in the
	# hollow of the O.
	var ax := (PAD + 1 * (5 + GAP) + 2) * PIXEL
	var ay := (PAD + 3) * PIXEL
	var p := _t / CYCLE
	var dx := 0.0
	var alpha := 1.0
	if p >= 0.87 and p < 0.89:
		dx = PIXEL
		alpha = 0.7
	elif p >= 0.91 and p < 0.93:
		dx = -PIXEL
		alpha = 0.7
	var c := ANOMALY
	c.a = alpha
	draw_rect(Rect2(ax + dx, ay, PIXEL, PIXEL), c)
