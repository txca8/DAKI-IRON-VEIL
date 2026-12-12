extends Control

signal retry_requested

const LOADING_ART := "res://intro_system/art/1000078279.png"

var _background: TextureRect
var _status: Label
var _progress: ProgressBar
var _percent: Label
var _pulse := 0.0
var _indeterminate := true
var _dust: Array[Vector3] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UiStyle.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_background = TextureRect.new()
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)
	set_background(LOADING_ART)

	for i in range(34):
		var x := fposmod(float(i) * 0.6180339, 1.0)
		var y := fposmod(float(i) * 0.3819660, 1.0)
		_dust.append(Vector3(x, y, 0.35 + float(i % 5) * 0.12))

	_status = Label.new()
	_status.text = "Preparing resources"
	_status.add_theme_color_override("font_color", UiStyle.TEXT)
	_status.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_status.add_theme_constant_override("shadow_offset_x", 2)
	_status.add_theme_constant_override("shadow_offset_y", 2)
	_status.anchor_left = 0.06
	_status.anchor_right = 0.72
	_status.anchor_top = 0.82
	_status.anchor_bottom = 0.88
	add_child(_status)

	_percent = Label.new()
	_percent.text = "—"
	_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_percent.add_theme_color_override("font_color", UiStyle.ACCENT)
	_percent.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_percent.add_theme_constant_override("shadow_offset_x", 2)
	_percent.add_theme_constant_override("shadow_offset_y", 2)
	_percent.anchor_left = 0.76
	_percent.anchor_right = 0.94
	_percent.anchor_top = 0.82
	_percent.anchor_bottom = 0.88
	add_child(_percent)

	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.anchor_left = 0.06
	_progress.anchor_right = 0.94
	_progress.anchor_top = 0.90
	_progress.anchor_bottom = 0.915
	add_child(_progress)
	set_process(true)


func set_background(path: String) -> void:
	if _background == null:
		return
	if ResourceLoader.exists(path):
		_background.texture = load(path)
	else:
		_background.texture = null


func _process(delta: float) -> void:
	_pulse += delta
	if _indeterminate:
		_progress.max_value = 100
		_progress.value = fposmod(_pulse * 55.0, 100.0)
	queue_redraw()


func _draw() -> void:
	var view := get_viewport_rect().size
	for i in range(_dust.size()):
		var p := _dust[i]
		var drift := fposmod(p.y - _pulse * (0.006 + p.z * 0.004), 1.0)
		var x := p.x * view.x + sin(_pulse * 0.22 + float(i)) * 5.0
		var y := drift * view.y
		var alpha := 0.12 + 0.16 * absf(sin(_pulse * 0.7 + float(i) * 1.7))
		draw_circle(Vector2(x, y), 0.7 + p.z * 1.2, Color(0.58, 0.82, 0.94, alpha))


func set_status(message: String) -> void:
	_status.text = message


func set_progress(done: int, total: int) -> void:
	if total > 0:
		_indeterminate = false
		_progress.max_value = total
		_progress.value = clampi(done, 0, total)
		_percent.text = "%d%%" % int(float(done) / float(total) * 100.0)
	else:
		_indeterminate = true
		_percent.text = "—"


func show_error(message: String) -> void:
	_status.text = message
	var retry := Button.new()
	retry.text = "RETRY"
	retry.pressed.connect(func(): retry_requested.emit())
	retry.anchor_left = 0.72
	retry.anchor_right = 0.94
	retry.anchor_top = 0.72
	retry.anchor_bottom = 0.80
	add_child(retry)
