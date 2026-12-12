extends Control

signal retry_requested

var _status: Label
var _bar: ProgressBar\nvar _pulse := 0.0\nvar _indeterminate := true


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = UiStyle.BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var title := Label.new()
    title.text = "IONFALL"
    title.add_theme_font_size_override("font_size", 52)
    title.add_theme_color_override("font_color", UiStyle.TEXT)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.anchor_left = 0.1
    title.anchor_right = 0.9
    title.anchor_top = 0.36
    title.anchor_bottom = 0.48
    add_child(title)
    var subtitle := Label.new()
    subtitle.text = "DAKI STUDIOS  /  IRON VEIL"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_color_override("font_color", UiStyle.ACCENT)
    subtitle.anchor_left = 0.1
    subtitle.anchor_right = 0.9
    subtitle.anchor_top = 0.49
    subtitle.anchor_bottom = 0.55
    add_child(subtitle)
    _status = Label.new()
    _status.text = "Checking versions and local resources"
    _status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _status.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
    _status.anchor_left = 0.08
    _status.anchor_right = 0.92
    _status.anchor_top = 0.78
    _status.anchor_bottom = 0.84
    add_child(_status)
    _bar = ProgressBar.new()
    _bar.show_percentage = false
    _bar.anchor_left = 0.08
    _bar.anchor_right = 0.92
    _bar.anchor_top = 0.88
    _bar.anchor_bottom = 0.895
    add_child(_bar)
    set_process(true)

func _process(delta: float) -> void:
    _pulse += delta
    if _indeterminate:
        _bar.max_value = 100
        _bar.value = fposmod(_pulse * 55.0, 100.0)

func set_status(message: String) -> void:
    _status.text = message

func set_progress(done: int, total: int) -> void:
    if total > 0:
        _indeterminate = false
        _bar.max_value = total
        _bar.value = clampi(done, 0, total)
    else:
        _indeterminate = true

func show_error(message: String) -> void:
    _status.text = message
    var retry := Button.new()
    retry.text = "RETRY"
    retry.pressed.connect(func(): retry_requested.emit())
    retry.anchor_left = 0.4
    retry.anchor_right = 0.6
    retry.anchor_top = 0.91
    retry.anchor_bottom = 0.98
    add_child(retry)
