extends Control
## Keeps one startup artwork and one original loading UI visible until the
## resource check finishes. No timed intro swap or dark transition is used.

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const STARTUP_ART := "res://intro_system/art/1000078276.png"
const LOADING_SCENE := preload("res://intro_system/screens/loading_scene.tscn")

var _manager: ResourceManager
var _screen: Control
var _checking := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_screen = LOADING_SCENE.instantiate()
	add_child(_screen)
	_screen.retry_requested.connect(_retry)
	_screen.set_background(STARTUP_ART)
	_screen.set_status("Checking versions and preparing resources")

	_manager = ResourceManager.new()
	add_child(_manager)
	_manager.status_changed.connect(_on_status)
	_manager.progress_changed.connect(_on_progress)

	_start_resource_check()


func _start_resource_check() -> void:
	if _checking:
		return
	_checking = true
	_run_resource_check.call_deferred()


func _run_resource_check() -> void:
	var result: Dictionary = await _manager.run_startup()
	_checking = false

	if not result.get("ok", false):
		_screen.show_error(str(result.get("error", "Resource preparation failed.")))
		return

	_screen.set_status("Resources ready")
	_screen.set_complete()
	# Give the completed state one frame to render, then go directly to the menu.
	await get_tree().process_frame
	if is_inside_tree():
		get_tree().change_scene_to_file(MAIN_MENU)


func _retry() -> void:
	if _checking:
		return
	_screen.reset_progress()
	_screen.set_status("Retrying resource verification")
	_start_resource_check()


func _on_status(message: String) -> void:
	if is_instance_valid(_screen):
		_screen.set_status(message)


func _on_progress(done: int, total: int) -> void:
	if is_instance_valid(_screen):
		_screen.set_progress(done, total)
