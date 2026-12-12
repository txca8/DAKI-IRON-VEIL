extends Control

signal retry_requested

const LOADING_ART := "res://intro_system/art/1000078279.png"

var _background: TextureRect
var _status: Label
var _progress: ProgressBar
var _percent: Label
var _pulse := 0.0
var _indeterminate := true
var _last_progress_percent := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true

	_background = TextureRect.new()
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_background(LOADING_ART)

	_status = Label.new()
	_status.text = "Preparing resources"
	_status.add_theme_color_override("font_color", UiStyle.TEXT)
	_status.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_status.add_theme_constant_override("shadow_offset_x", 2)
	_status.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_status)
	_status.anchor_left = 0.06
	_status.anchor_right = 0.72
	_status.anchor_top = 0.82
	_status.anchor_bottom = 0.88

	_percent = Label.new()
	_percent.text = "—"
	_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_percent.add_theme_color_override("font_color", UiStyle.ACCENT)
	_percent.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_percent.add_theme_constant_override("shadow_offset_x", 2)
	_percent.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_percent)
	_percent.anchor_left = 0.76
	_percent.anchor_right = 0.94
	_percent.anchor_top = 0.82
	_percent.anchor_bottom = 0.88

	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.min_value = 0.0
	_progress.max_value = 100.0
	add_child(_progress)
	_progress.anchor_left = 0.06
	_progress.anchor_right = 0.94
	_progress.anchor_top = 0.90
	_progress.anchor_bottom = 0.915

	set_process(true)


func set_background(path: String) -> void:
	if _background == null:
		return
	if ResourceLoader.exists(path):
		_background.texture = load(path)


func _process(delta: float) -> void:
	if _indeterminate and is_instance_valid(_progress):
		# Activity animation only: no percentage is shown while total work is unknown.
		_pulse = fposmod(_pulse + delta * 65.0, 100.0)
		_progress.value = _pulse


func set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message


func set_progress(done: int, total: int) -> void:
	if total <= 0:
		return
	_indeterminate = false
	var candidate := clampf(float(done) / float(total) * 100.0, 0.0, 99.0)
	_last_progress_percent = maxf(_last_progress_percent, candidate)
	_progress.value = _last_progress_percent
	_percent.text = "%d%%" % int(floor(_last_progress_percent))


func set_complete() -> void:
	_indeterminate = false
	_last_progress_percent = 100.0
	_progress.value = 100.0
	_percent.text = "100%"


func reset_progress() -> void:
	_indeterminate = true
	_pulse = 0.0
	_last_progress_percent = 0.0
	_progress.value = 0.0
	_percent.text = "—"


func show_error(message: String) -> void:
	set_status(message)
	if has_node("RetryButton"):
		return
	var retry := Button.new()
	retry.name = "RetryButton"
	retry.text = "RETRY"
	retry.pressed.connect(func(): retry_requested.emit())
	add_child(retry)
	retry.anchor_left = 0.72
	retry.anchor_right = 0.94
	retry.anchor_top = 0.72
	retry.anchor_bottom = 0.80
