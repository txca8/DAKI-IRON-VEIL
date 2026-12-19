class_name SegmentBar
extends Control
## Segmented, glowing progress bar (XP, Battle Pass tier).

var ratio: float = 0.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()
var segments: int = 20:
	set(value):
		segments = maxi(value, 1)
		queue_redraw()
var fill_color := Color("2EC5FF")
var empty_color := Color(0.07, 0.12, 0.17, 0.9)
var gap: float = 2.0
## Horizontal lean of each segment in px (0 = rectangles).
var slant: float = 0.0:
	set(value):
		slant = value
		queue_redraw()


func _init(p_height: float = 10.0) -> void:
	custom_minimum_size = Vector2(0.0, p_height)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var width := (size.x - slant - gap * float(segments - 1)) / float(segments)
	if width <= 0.0:
		return
	var lit := ratio * float(segments)
	for i in segments:
		var x := float(i) * (width + gap)
		var amount := clampf(lit - float(i), 0.0, 1.0)
		_cell(x, width, empty_color)
		if amount > 0.0:
			_cell(x - 1.5, width + 3.0, Color(fill_color, 0.16))
			_cell(x, width * amount, fill_color)


## One segment: a rectangle, or a parallelogram leaning right by `slant`.
func _cell(x: float, width: float, color: Color) -> void:
	if slant <= 0.0:
		draw_rect(Rect2(x, 0.0, width, size.y), color)
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + slant, 0.0), Vector2(x + slant + width, 0.0),
		Vector2(x + width, size.y), Vector2(x, size.y)]), color)
