extends Control
## Runs resource verification while keeping the original loading UI over the startup artwork.

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const INTRO_ART := "res://intro_system/art/1000078276.png"
const LOADING_ART := "res://intro_system/art/1000078279.png"
const LOADING_SCENE := preload("res://intro_system/screens/loading_scene.tscn")
const TRANSITION_SCENE := preload("res://intro_system/transitions/transition_layer.tscn")
const STARTUP_STATE := "user://packs/startup.json"
const INTRO_SECONDS := 12.0

var _manager: ResourceManager
var _screen: Control
var _transition: CanvasLayer
var _result: Dictionary = {}
var _finished := false
var _intro_active := false
var _intro_elapsed := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_active = not _was_intro_seen() or Platform.user_args.has("--show-intro")
	_transition = TRANSITION_SCENE.instantiate()
	add_child(_transition)

	_screen = LOADING_SCENE.instantiate()
	add_child(_screen)
	_screen.retry_requested.connect(_retry)
	if _intro_active:
		_screen.set_background(INTRO_ART)
		_screen.set_status("Checking versions and local resources")
	else:
		_screen.set_background(LOADING_ART)
		_screen.set_status("Preparing resources")

	_manager = ResourceManager.new()
	add_child(_manager)
	_manager.status_changed.connect(_on_status)
	_manager.progress_changed.connect(_on_progress)
	_start_resource_check()
	_transition.call_deferred("fade_from_dark")
	set_process(_intro_active)


func _process(delta: float) -> void:
	if not _intro_active:
		return
	_intro_elapsed += delta
	if _intro_elapsed < INTRO_SECONDS:
		return
	_intro_active = false
	set_process(false)
	_mark_intro_seen()
	if _finished:
		_finish_or_error()
	else:
		_screen.set_background(LOADING_ART)
		_screen.set_status("Waiting for resource operations")


func _start_resource_check() -> void:
	_run_resource_check.call_deferred()


func _run_resource_check() -> void:
	_result = await _manager.run_startup()
	_finished = true
	if _intro_active:
		return
	_finish_or_error()


func _on_resources_ready(result: Dictionary) -> void:
	_result = result
	_finished = true
	if not _intro_active:
		_finish_or_error()


func _finish_or_error() -> void:
	if not _result.get("ok", false):
		_screen.show_error(str(_result.get("error", "Resource preparation failed.")))
		return
	_transition.call_deferred("fade_to_dark")
	await get_tree().create_timer(0.26).timeout
	get_tree().change_scene_to_file(MAIN_MENU)


func _retry() -> void:
	_finished = false
	_result = {}
	_screen.set_status("Retrying resource verification")
	_start_resource_check()


func _on_status(message: String) -> void:
	if _screen != null and _screen.has_method("set_status"):
		_screen.set_status(message)


func _on_progress(done: int, total: int) -> void:
	if _screen != null and _screen.has_method("set_progress"):
		_screen.set_progress(done, total)


func _was_intro_seen() -> bool:
	var raw := AtomicFile.read_text(STARTUP_STATE)
	if raw.is_empty():
		return false
	var data: Variant = JSON.parse_string(raw)
	return data is Dictionary and bool(data.get("intro_seen", false))


func _mark_intro_seen() -> void:
	AtomicFile.write_text(STARTUP_STATE, JSON.stringify({
		"intro_seen": true,
		"last_seen": Time.get_unix_time_from_system()
	}))
