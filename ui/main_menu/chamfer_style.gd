class_name ChamferStyle
extends StyleBox
## A HUD panel with chamfered (cut) corners, a crisp border, an optional
## vertical gradient fill and an optional glow. A StyleBox, so it drops into
## any Panel / PanelContainer / Button state and takes part in layout through
## its content margins. StyleBoxFlat cannot cut corners.

var fill_top := Color(0.043, 0.075, 0.106, 0.85)
var fill_bottom := Color(0.043, 0.075, 0.106, 0.85)
var border_color := Color("253748")
var border_width := 1.5
var chamfer := 8.0
var glow_color := Color(0, 0, 0, 0)  ## alpha 0 = no glow
var glow_size := 8.0
var cut_top_left := true
var cut_top_right := false
var cut_bottom_right := true
var cut_bottom_left := false


## Convenience constructor.
static func make(top: Color, border: Color, cut: float = 8.0, margin: float = 10.0,
		bottom: Color = Color(0, 0, 0, 0), glow: Color = Color(0, 0, 0, 0)) -> ChamferStyle:
	var s := ChamferStyle.new()
	s.fill_top = top
	s.fill_bottom = bottom if bottom.a > 0.0 else top
	s.border_color = border
	s.chamfer = cut
	s.glow_color = glow
	s.set_content_margin_all(margin)
	return s


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	var inner := rect.grow(-border_width * 0.5)
	if inner.size.x <= 0.0 or inner.size.y <= 0.0:
		return
	var outline := _outline(inner)
	if glow_color.a > 0.0:
		for i in 3:
			var ring := glow_color
			ring.a *= 0.30 / float(i + 1)
			RenderingServer.canvas_item_add_polyline(to_canvas_item, _closed(outline),
					PackedColorArray([ring]), border_width + glow_size * float(i + 1) * 0.66, true)
	var colors := PackedColorArray()
	for p in outline:
		colors.append(fill_top.lerp(fill_bottom, clampf((p.y - rect.position.y) / maxf(rect.size.y, 1.0), 0.0, 1.0)))
	RenderingServer.canvas_item_add_polygon(to_canvas_item, outline, colors)
	RenderingServer.canvas_item_add_polyline(to_canvas_item, _closed(outline),
			PackedColorArray([border_color]), border_width, true)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var out := points.duplicate()
	out.append(points[0])
	return out


func _outline(r: Rect2) -> PackedVector2Array:
	var c := minf(chamfer, minf(r.size.x, r.size.y) * 0.5)
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	var p := PackedVector2Array()
	if cut_top_left:
		p.append(Vector2(x0, y0 + c))
		p.append(Vector2(x0 + c, y0))
	else:
		p.append(Vector2(x0, y0))
	if cut_top_right:
		p.append(Vector2(x1 - c, y0))
		p.append(Vector2(x1, y0 + c))
	else:
		p.append(Vector2(x1, y0))
	if cut_bottom_right:
		p.append(Vector2(x1, y1 - c))
		p.append(Vector2(x1 - c, y1))
	else:
		p.append(Vector2(x1, y1))
	if cut_bottom_left:
		p.append(Vector2(x0 + c, y1))
		p.append(Vector2(x0, y1 - c))
	else:
		p.append(Vector2(x0, y1))
	return p
