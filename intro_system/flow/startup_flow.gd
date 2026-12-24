extends Control
## Keeps one startup artwork and one loading UI visible until resource checks finish.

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

	# Load the destination scene while resource verification runs, so the
	# transition does not synchronously parse the whole menu on the main thread.
	var menu_request_error := ResourceLoader.load_threaded_request(MAIN_MENU, "", true)
	if menu_request_error != OK and menu_request_error != ERR_BUSY:
		Log.w("startup", "could not start threaded main-menu load: %s" % error_string(menu_request_error))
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

	_screen.set_status("Loading main menu")
	var menu: PackedScene
	while true:
		var status := ResourceLoader.load_threaded_get_status(MAIN_MENU)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			menu = ResourceLoader.load_threaded_get(MAIN_MENU) as PackedScene
			break
		if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			Log.w("startup", "threaded main-menu load failed; using synchronous fallback")
			menu = load(MAIN_MENU) as PackedScene
			break
		await get_tree().process_frame

	if menu == null:
		_screen.show_error("The main menu could not be loaded.")
		return
	_screen.set_status("Resources ready")
	_screen.set_complete()
	await get_tree().process_frame
	if is_inside_tree():
		get_tree().change_scene_to_packed(menu)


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
