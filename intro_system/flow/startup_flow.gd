extends Control
## Keeps one startup artwork and one loading UI visible until resource checks finish.

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const STARTUP_ART := "res://intro_system/art/1000078276.png"
const LOADING_SCENE := preload("res://intro_system/screens/loading_scene.tscn")
const MIN_STARTUP_DISPLAY_SECONDS := 1.4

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
	var started_at := Time.get_ticks_msec()
	var result: Dictionary = await _manager.run_startup()
	_checking = false

	if not result.get("ok", false):
		_screen.show_error(str(result.get("error", "Resource preparation failed.")))
		return

	# If no packs are configured yet, keep the indeterminate activity bar visible
	# briefly instead of showing a false percentage or jumping straight to 100%.
	var elapsed := float(Time.get_ticks_msec() - started_at) / 1000.0
	var remaining := MIN_STARTUP_DISPLAY_SECONDS - elapsed
	if remaining > 0.0:
		await get_tree().create_timer(remaining).timeout
		if not is_inside_tree():
			return

	_screen.set_status("Resources ready")
	_screen.set_complete()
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
