extends Control
## Standalone startup controller. It is intentionally not registered as an
## autoload and is not wired into core/boot.gd in this delivery.

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const INTRO_SCENE := preload("res://intro_system/screens/intro_scene.tscn")
const LOADING_SCENE := preload("res://intro_system/screens/loading_scene.tscn")
const VERIFY_SCENE := preload("res://intro_system/screens/quick_verify_scene.tscn")
const TRANSITION_SCENE := preload("res://intro_system/transitions/transition_layer.tscn")
const STARTUP_STATE := "user://packs/startup.json"

signal resources_ready(result: Dictionary)

var _manager: ResourceManager
var _screen: Control
var _transition: CanvasLayer
var _result: Dictionary = {}
var _finished := false
var _first_run := true
var _intro_active := false


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var intro_seen := _was_intro_seen()
    _first_run = not intro_seen
    PackStore.ensure_directory()
    _transition = TRANSITION_SCENE.instantiate()
    add_child(_transition)
    _manager = ResourceManager.new()
    add_child(_manager)
    _manager.status_changed.connect(_on_status)
    _manager.progress_changed.connect(_on_progress)
    resources_ready.connect(_on_resources_ready)
    _start_resource_check()
    if _first_run or Platform.user_args.has("--show-intro"):
        _show_intro(intro_seen)
    else:
        _show_verification()


func _start_resource_check() -> void:
    _run_resource_check.call_deferred()

func _run_resource_check() -> void:
    _result = await _manager.run_startup()
    _finished = true
    resources_ready.emit(_result)


func _show_intro(previously_seen: bool) -> void:
    _intro_active = true
    if _screen != null:
        _screen.queue_free()
    _screen = INTRO_SCENE.instantiate()
    _screen.set_meta("previously_seen", previously_seen)
    add_child(_screen)
    _screen.finished.connect(_on_intro_finished)
    _transition.call_deferred("fade_from_dark")

func _show_verification() -> void:
    _replace_screen(VERIFY_SCENE)
    _screen.retry_requested.connect(_retry)
    _transition.call_deferred("fade_from_dark")
    if _finished:
        _finish_or_error()
    else:
        _screen.set_status("Checking versions and local resources")

func _on_intro_finished() -> void:
    _intro_active = false
    _mark_intro_seen()
    if _finished:
        _finish_or_error()
    else:
        _replace_screen(LOADING_SCENE)
        _transition.call_deferred("fade_from_dark")
        _screen.retry_requested.connect(_retry)
        _screen.set_status("Waiting for resource operations")

func _on_resources_ready(result: Dictionary) -> void:
    _result = result
    _finished = true
    if _screen == null or _intro_active:
        return
    _finish_or_error()

func _finish_or_error() -> void:
    if not _result.get("ok", false):
        if not _screen.has_method("show_error"):
            _replace_screen(LOADING_SCENE)
            _screen.retry_requested.connect(_retry)
        _screen.show_error(str(_result.get("error", "Resource preparation failed.")))
        return
    _transition.call_deferred("fade_to_dark")
    await get_tree().create_timer(0.26).timeout
    get_tree().change_scene_to_file(MAIN_MENU)

func _retry() -> void:
    _finished = false
    _result = {}
    _start_resource_check()
    if _screen != null and _screen.has_method("set_status"):
        _screen.set_status("Retrying resource verification")

func _on_status(message: String) -> void:
    if _screen != null and _screen.has_method("set_status"):
        _screen.set_status(message)

func _on_progress(done: int, total: int) -> void:
    if _screen != null and _screen.has_method("set_progress"):
        _screen.set_progress(done, total)

func _replace_screen(scene: PackedScene) -> void:
    if _screen != null:
        _screen.queue_free()
    _screen = scene.instantiate()
    add_child(_screen)

func _was_intro_seen() -> bool:
    var raw := AtomicFile.read_text(STARTUP_STATE)
    if raw.is_empty():
        return false
    var data: Variant = JSON.parse_string(raw)
    return data is Dictionary and bool(data.get("intro_seen", false))

func _mark_intro_seen() -> void:
    AtomicFile.write_text(STARTUP_STATE, JSON.stringify({"intro_seen": true, "last_seen": Time.get_unix_time_from_system()}))
