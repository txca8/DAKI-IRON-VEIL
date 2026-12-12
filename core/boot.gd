extends Node
## Entry scene: routes dedicated servers, diagnostics, and the normal client startup flow.

const STARTUP_FLOW := "res://intro_system/flow/startup_flow.tscn"
const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const SERVER_MAIN := "res://server/server_main.tscn"
const TEST_CLIENTS := "res://game/test_clients.tscn"


func _ready() -> void:
	if Platform.user_args.has("--pseudoloc"):
		_pseudolocalize()
	if Platform.user_args.has("--replay-check"):
		var check := ReplayCheck.new()
		check.finished.connect(func(_s: String) -> void: get_tree().quit())
		add_child(check)
		return
	if Platform.user_args.has("--native-parity"):
		var parity := NativeParityCheck.new()
		parity.finished.connect(func(_s: String) -> void: get_tree().quit())
		add_child(parity)
		return
	if Platform.user_args.has("--lighting-test"):
		get_tree().change_scene_to_file.call_deferred("res://maps/lighting_test/lighting_test.tscn")
		return

	if Platform.is_dedicated_server():
		get_tree().change_scene_to_file.call_deferred(SERVER_MAIN)
		return

	if Platform.user_args.has("--test-clients"):
		get_tree().change_scene_to_file.call_deferred(TEST_CLIENTS)
		return

	get_tree().change_scene_to_file.call_deferred(STARTUP_FLOW)


## Release check (PLAN §3.16): every translated string accented, 40% longer
## and bracketed, so clipped or untranslated text shows up on screenshots.
func _pseudolocalize() -> void:
	var base := "internationalization/pseudolocalization/"
	ProjectSettings.set_setting(base + "expansion_ratio", 0.4)
	ProjectSettings.set_setting(base + "replace_with_accents", true)
	ProjectSettings.set_setting(base + "double_vowels", false)
	ProjectSettings.set_setting(base + "fake_bidi", false)
	ProjectSettings.set_setting(base + "override", false)
	ProjectSettings.set_setting(base + "skip_placeholders", true)
	ProjectSettings.set_setting(base + "prefix", "[")
	ProjectSettings.set_setting(base + "suffix", "]")
	TranslationServer.pseudolocalization_enabled = true
	TranslationServer.reload_pseudolocalization()
