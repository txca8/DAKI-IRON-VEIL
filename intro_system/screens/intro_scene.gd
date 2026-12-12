extends Control

signal finished

const INTRO_ART := "res://intro_system/art/1000078276.png"
const INTRO_SECONDS := 12.0
const HOLD_TO_SKIP_SECONDS := 1.15

var _elapsed := 0.0
var _hold := 0.0
var _holding := false
var _can_skip := false
var _image: TextureRect
var _skip_bar: ProgressBar


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _can_skip = bool(get_meta("previously_seen", false))
    var background := ColorRect.new()
    background.color = UiStyle.BG
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)
    if ResourceLoader.exists(INTRO_ART):
        _image = TextureRect.new()
        _image.texture = load(INTRO_ART)
        _image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        _image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        _image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        _image.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(_image)
        await get_tree().process_frame
        _image.pivot_offset = _image.size * 0.5
        var camera_push := create_tween()
        camera_push.tween_property(_image, "scale", Vector2(1.045, 1.045), INTRO_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    var shade := ColorRect.new()
    shade.color = Color(0.02, 0.04, 0.08, 0.42)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(shade)
    if not ResourceLoader.exists(INTRO_ART):
        var missing := Label.new()
        missing.text = "INTRO ARTWORK REQUIRED  •  1000078276.png"
        missing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        missing.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
        missing.anchor_left = 0.08
        missing.anchor_right = 0.92
        missing.anchor_top = 0.46
        missing.anchor_bottom = 0.54
        add_child(missing)
    _skip_bar = ProgressBar.new()
    _skip_bar.min_value = 0
    _skip_bar.max_value = HOLD_TO_SKIP_SECONDS
    _skip_bar.value = 0
    _skip_bar.show_percentage = false
    _skip_bar.anchor_left = 0.35
    _skip_bar.anchor_right = 0.65
    _skip_bar.anchor_top = 0.86
    _skip_bar.anchor_bottom = 0.88
    _skip_bar.visible = _can_skip
    add_child(_skip_bar)
    if not _can_skip:
        var first := Label.new()
        first.text = "FIRST VIEWING"
        first.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        first.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
        first.anchor_left = 0.3
        first.anchor_right = 0.7
        first.anchor_top = 0.86
        first.anchor_bottom = 0.90
        add_child(first)


func _process(delta: float) -> void:
    _elapsed += delta
    if _holding and _can_skip:
        _hold += delta
        _skip_bar.value = minf(_hold, HOLD_TO_SKIP_SECONDS)
        if _hold >= HOLD_TO_SKIP_SECONDS:
            finished.emit()
            set_process(false)
            return
    if _elapsed >= INTRO_SECONDS:
        finished.emit()
        set_process(false)


func _input(event: InputEvent) -> void:
    if not _can_skip:
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        _holding = event.pressed
        if not event.pressed:
            _hold = 0.0
            _skip_bar.value = 0.0
    elif event is InputEventScreenTouch:
        _holding = event.pressed
        if not event.pressed:
            _hold = 0.0
            _skip_bar.value = 0.0
