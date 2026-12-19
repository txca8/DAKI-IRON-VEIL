extends CanvasLayer
## Lightweight fade layer. All transitions use the same deep-navy palette.

var _overlay: ColorRect
var _tween: Tween

func _ready() -> void:
    _overlay = ColorRect.new()
    _overlay.color = Color(UiStyle.BG, 1.0)
    _overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(_overlay)
    _overlay.modulate.a = 0.0

func fade_to_dark(duration: float = 0.24) -> void:
    _animate(1.0, duration)

func fade_from_dark(duration: float = 0.42) -> void:
    _overlay.modulate.a = 1.0
    _animate(0.0, duration)

func _animate(alpha: float, duration: float) -> void:
    if _tween != null and _tween.is_running():
        _tween.kill()
    _tween = create_tween()
    _tween.set_trans(Tween.TRANS_SINE)
    _tween.set_ease(Tween.EASE_IN_OUT)
    _tween.tween_property(_overlay, "modulate:a", alpha, duration)
