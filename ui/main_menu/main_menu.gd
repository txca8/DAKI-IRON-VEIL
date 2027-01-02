extends Control
## Main menu, full screen over the station backdrop. Every visible string is
## a translation key (PLAN §3.16).
##
## Home: a tactical lobby over the existing Meridian Station 3D backdrop,
## with the current operator and weapon, profile, navigation and match launch.
## Loadout and Operators are separate, functional selection pages; the original
## single-player, host and join screens remain the source of match configuration.
##
## Quick test launches (desktop): `-- --play`, `-- --host` (straight into a
## hosted match), `-- --lobby [--online]` (a hosted lobby), `-- --join
## <address or code>` and `-- --name <name>` skip the menu;
## `--open-settings` / `--open-profile` open those screens (`--open-stats`:
## the profile's Stats tab).

const MATCH := "res://game/match.tscn"
const LOBBY := "res://ui/lobby/lobby.tscn"
const ONLINE_LIST_INTERVAL_S := 5.0
const MARGIN := Vector2(56, 40)

# Preloaded so the lobby does not depend on the editor having re-scanned the
# new class_name scripts (a stale class cache makes this whole script fail).
const _Chamfer := preload("res://ui/main_menu/chamfer_style.gd")
const _Segment := preload("res://ui/main_menu/segment_bar.gd")
const _Icons := preload("res://ui/main_menu/lobby_icons.gd")
const _Brand := preload("res://ui/main_menu/brand_banner.gd")
const _AccountPanel := preload("res://ui/main_menu/account_panel.gd")
const BRAND_TITLE := "IONFALL"

const HUD_CYAN := Color("2EC5FF")
const CLAN_TAG := "[ION]"
const RANK_LADDER: Array[String] = ["RECRUIT", "CADET", "STRIKER", "VANGUARD", "SENTINEL", "COMMANDER"]
# Placeholder content for systems the project does not have yet (wallet,
# battle pass, daily missions). Replace with real values when they exist.
const PLACEHOLDER_COINS := 2
const PLACEHOLDER_GEMS := 0
const PLACEHOLDER_MISSIONS_DONE := 0
const PLACEHOLDER_MISSIONS_TOTAL := 3
const PLACEHOLDER_SEASON := "SEASON 1: FIRST STRIKE"
const PLACEHOLDER_BP_TIER := 12
const PLACEHOLDER_BP_XP := 1450
const PLACEHOLDER_BP_XP_PER_TIER := 2000
const PLACEHOLDER_REWARD := "NEON-X CHARM"
## Card sizes: full-width rows for thumbs on phones; fixed, smaller cards
## with a mouse on a desktop screen.
const CARD_DESKTOP := Vector2(300, 150)
const HOST_CARD_DESKTOP := Vector2(380, 190)

enum Page { HOME, SOLO, HOST, JOIN, LOADOUT, OPERATORS, STORE, BATTLE_PASS, EVENTS }

@onready var _version_label: Label = %VersionLabel

static var _quick_launched: bool = false
var _page: int = Page.HOME
var _pages: Dictionary = {}  ## Page -> Control
var _first: Dictionary = {}  ## Page -> the control focused on entry
var _opener: Dictionary = {}  ## Page -> the home card that opens it
var _dim := ColorRect.new()
var _status: Label
var _notices: VBoxContainer
var _badge: Label
var _chip_name: Label
var _xp_bar: _Segment
var _rank_label: Label
var _next_level_label: Label
var _xp_label: Label
var _map_tiles: Array[MenuTile] = []
var _mode_chips: HBoxContainer
var _solo_hint: Label
var _duration_chips: HBoxContainer
var _bot_stepper: Stepper
var _difficulty_chips: HBoxContainer
var _ff_chips: HBoxContainer
var _address_edit: LineEdit
var _watch_toggle: CheckButton
var _games_label: Label
var _game_list: VBoxContainer
var _join_status: Label
var _browser: Discovery.Browser
var _online_games: Array = []
var _online_error: String = ""
var _listing: bool = false
var _profile_panel := ProfilePanel.new()
var _account_panel: Control = _AccountPanel.new()
var _settings := SettingsMenu.new()
var _quit_panel: Control  ## "Quit IONFALL?", from Back on the home page
var _update_notice: UpdateNotice
var _hero_rig: CharacterRig
var _hero_idle := PlayerSimState.new()
var _hero_time: float = 0.0
var _home_root: Control
var _weapon_label: Label
var _weapon_stats_label: Label
## Turns the operator away from facing the camera head-on (radians).
var hero_yaw: float = 0.0
var _hero_darken: StandardMaterial3D
var _dmg_bar: ProgressBar
var _mag_bar: ProgressBar
var _rate_bar: ProgressBar
var _weapon_viewport := SubViewport.new()
var _weapon_stage: Node3D
var _weapon_model: Node3D
var _weapon_time: float = 0.0
var _map_image: TextureRect
var _map_label: Label
var _map_mode_label: Label
var _operator_buttons: Array[Button] = []
var _loadout_buttons: Array[Button] = []


func _enter_tree() -> void:
	# Keep the lobby composition aligned to the left-to-right reference on
	# Arabic Android/desktop locales; individual Arabic labels can opt into RTL.
	layout_direction = Control.LAYOUT_DIRECTION_LTR


func _ready() -> void:
	Settings.set_menu_mode(true)
	var music := AudioStreamPlayer.new()
	music.stream = load("res://audio/generated/menu_theme.wav")
	music.bus = "Music"
	music.volume_db = -14.0  # a quiet bed under the menu
	add_child(music)
	music.play()
	_version_label.text = BuildInfo.display_string()
	# Sub-screens dim the backdrop so their content reads well.
	_dim.color = UiStyle.BG
	_dim.modulate.a = 0.0
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	_build_home()
	_build_solo()
	_build_host()
	_build_join()
	_build_pick_page(Page.LOADOUT, false)
	_build_pick_page(Page.OPERATORS, true)
	_build_empty_section(Page.STORE, "LOBBY_STORE")
	_build_empty_section(Page.BATTLE_PASS, "LOBBY_BATTLE_PASS")
	_build_empty_section(Page.EVENTS, "LOBBY_EVENTS")
	move_child(_version_label, -1)
	add_child(_profile_panel)
	add_child(_account_panel)
	add_child(_settings)
	_quit_panel = _make_quit_panel()
	add_child(_quit_panel)
	# "Update available: now or later?" once per start (Updater).
	var update_dialog := UpdateDialog.new()
	add_child(update_dialog)
	_update_notice.dialog = update_dialog
	update_dialog.visibility_changed.connect(_update_notice._refresh)
	update_dialog.closed.connect(func() -> void: (_first[Page.HOME] as Control).grab_focus())
	_settings.closed.connect(func() -> void: (_first[Page.HOME] as Control).grab_focus())
	_profile_panel.guns_requested.connect(func() -> void: _show(Page.LOADOUT))
	_profile_panel.closed.connect(func() -> void:
		_update_player_card()
		_update_home_weapon()
		(_first[Page.HOME] as Control).grab_focus())
	_account_panel.connect("closed", func() -> void: (_first[Page.HOME] as Control).grab_focus())
	if not MatchConfig.last_error.is_empty():
		_show_status(tr(MatchConfig.last_error))
		MatchConfig.last_error = ""
	_offer_rejoin()
	_update_player_card()
	Profile.changed.connect(_update_player_card)
	_show(Page.HOME, false)
	_animate_in()
	if _try_join_link():
		return
	# Quick-launch flags act once per session: coming back to the menu (e.g.
	# after a failed join) must not start the same match again.
	if _quick_launched:
		return
	_quick_launched = true
	if Platform.user_args.has("--open-settings"):
		_settings.open()
	elif Platform.user_args.has("--open-profile"):
		_profile_panel.open(_player_name())
	elif Platform.user_args.has("--open-stats"):
		_profile_panel.open(_player_name(), ProfilePanel.Tab.STATS)
	elif Platform.user_args.has("--play"):
		_start_solo.call_deferred()
	elif Platform.user_args.has("--host"):
		_host_match.call_deferred(Platform.user_args.has("--online"))
	elif Platform.user_args.has("--lobby"):
		_host_lobby.call_deferred(Platform.user_args.has("--online"))
	elif Platform.user_args.has("--join") and not Platform.user_args.has("--test-clients"):
		_address_edit.text = Platform.get_user_arg("--join", "127.0.0.1")
		_join_manual.call_deferred()


# --- Screens ---

## A full-screen page with the menu's margins; returns its content column.
func _page_root(page: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", int(MARGIN.x))
	margin.add_theme_constant_override("margin_right", int(MARGIN.x))
	margin.add_theme_constant_override("margin_top", int(MARGIN.y))
	margin.add_theme_constant_override("margin_bottom", int(MARGIN.y))
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	_pages[page] = margin
	return column


func _build_home() -> void:
	# Home lobby after the reference: the hangar and the operator are the 3D
	# background (Backdrop), the HUD sits on top. No top navigation bar: the
	# centre stays clear; pages are reached from the cards (see below).
	_home_root = Control.new()
	_home_root.name = "HomeLobby"
	_home_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_home_root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_home_root)
	_pages[Page.HOME] = _home_root

	_build_home_hero()
	# The operator itself only turns (HeroDrag); this button opens the list.
	var characters := _home_action_button("CHARACTERS", func() -> void: _show(Page.OPERATORS))
	_place(characters, 0.034, 0.718, 0.217, 0.786)
	_home_root.add_child(characters)

	_build_home_top()
	_build_home_left()
	_build_home_battle_pass()
	_build_home_bottom()
	_build_home_notices()
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)


## Keeps the HUD inside the display's safe area (notches, rounded corners).
func _apply_safe_area() -> void:
	if _home_root == null:
		return
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return
	var safe := DisplayServer.get_display_safe_area()
	var window := DisplayServer.window_get_size()
	if safe.size.x <= 0 or window.x <= 0 or window.y <= 0:
		return
	var scale_x := size.x / float(window.x)
	var scale_y := size.y / float(window.y)
	# Part of the cutout may already be outside the window (letterboxed):
	# only the rest is inset, otherwise the margin is applied twice.
	var outside := DisplayServer.screen_get_size() - window
	var pos := DisplayServer.window_get_position()
	var origin := Vector2i(maxi(pos.x, 0), maxi(pos.y, 0))
	if safe.position.x > 0 and outside.x > 0:
		origin.x = maxi(origin.x, mini(outside.x, safe.position.x))
	var local := Rect2i(safe.position - origin, safe.size)
	_home_root.offset_left = clampf(local.position.x * scale_x, 0.0, size.x * 0.1)
	_home_root.offset_top = clampf(local.position.y * scale_y, 0.0, size.y * 0.1)
	_home_root.offset_right = -clampf((window.x - local.end.x) * scale_x, 0.0, size.x * 0.1)
	_home_root.offset_bottom = -clampf((window.y - local.end.y) * scale_y, 0.0, size.y * 0.1)


## Anchors a control to a rectangle given as fractions of the screen.
func _place(control: Control, left: float, top: float, right: float, bottom: float) -> void:
	control.anchor_left = left
	control.anchor_top = top
	control.anchor_right = right
	control.anchor_bottom = bottom
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0


func _build_home_top() -> void:
	var player := _player_card()
	_place(player, 0.031, 0.039, 0.301, 0.176)
	_home_root.add_child(player)

	# Utility bar, top right: light and flat, like the reference.
	var tools := HBoxContainer.new()
	tools.name = "TopTools"
	_place(tools, 0.58, 0.040, 0.966, 0.118)
	tools.alignment = BoxContainer.ALIGNMENT_END
	tools.add_theme_constant_override("separation", 10)
	_home_root.add_child(tools)
	tools.add_child(_currency_chip("coin", PLACEHOLDER_COINS))
	tools.add_child(_currency_chip("gem", PLACEHOLDER_GEMS))
	for i in 2:
		var plus := _slim_button("+", func() -> void: _show(Page.STORE), 36.0, 36.0)
		plus.tooltip_text = "STORE"
		plus.add_theme_font_size_override("font_size", 20)
		tools.add_child(plus)
	# INVITE opens the host page: that is where a LAN / online game is shared.
	tools.add_child(_slim_button("+ INVITE", func() -> void: _show(Page.HOST), 0.0, 36.0))
	tools.add_child(_slim_button("ACCOUNT_OPEN", func() -> void: _account_panel.call("open"), 104.0, 36.0))
	var divider := ColorRect.new()
	divider.color = Color(HUD_CYAN, 0.3)
	divider.custom_minimum_size = Vector2(1, 28)
	divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tools.add_child(divider)
	tools.add_child(_home_icon_button("gear", "MENU_SETTINGS", _settings.open))
	var quit := _home_icon_button("power", "MENU_QUIT", get_tree().quit)
	quit.visible = not Platform.is_web()
	tools.add_child(quit)


## Slim outlined button (top bar): thin border, no glow until hovered.
func _slim_button(caption: String, action: Callable, min_width: float, min_height: float) -> Button:
	var button := _home_action_button(caption, action)
	button.custom_minimum_size = Vector2(min_width, min_height)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 14)
	var slim := _Chamfer.make(Color(0.03, 0.07, 0.10, 0.6), Color(HUD_CYAN, 0.5), 5.0, 8.0)
	slim.border_width = 1.0
	button.add_theme_stylebox_override("normal", slim)
	return button


func _build_home_left() -> void:
	var left_title := _home_label("EVENTS / PROMO / NEWS", 13, true)
	_place(left_title, 0.034, 0.205, 0.235, 0.24)
	_home_root.add_child(left_title)

	# Title banner: an animated 3D title (see BrandBanner).
	var brand_panel := _home_panel("BrandPanel", 2.0)
	_place(brand_panel, 0.034, 0.245, 0.217, 0.429)
	_home_root.add_child(brand_panel)
	var brand := _Brand.new(BRAND_TITLE, UiStyle.font_display_bold)
	brand.name = "IonfallBrand"
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.size_flags_vertical = Control.SIZE_EXPAND_FILL
	brand_panel.add_child(brand)

	# Event card (opens the Events page).
	var event_panel := _home_panel("EventPanel", 6.0)
	_place(event_panel, 0.034, 0.448, 0.217, 0.619)
	_home_root.add_child(event_panel)
	var event_box := VBoxContainer.new()
	event_box.add_theme_constant_override("separation", 3)
	event_panel.add_child(event_box)
	var banner := TextureRect.new()
	banner.texture = load("res://art/lobby/event_first_strike.png") as Texture2D
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	banner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	banner.custom_minimum_size = Vector2(0, 36)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	event_box.add_child(banner)
	event_box.add_child(_home_label("EVENT: FIRST STRIKE", 14, true))
	event_box.add_child(_home_label("ARENA COMBAT  •  LAN & ONLINE  •  CROSS-PLAY", 10, false))
	event_panel.add_child(_hit_button("EVENTS", func() -> void: _show(Page.EVENTS)))

	# Daily missions: clock icon and the count.
	var mission_panel := _home_panel("MissionsPanel", 8.0)
	_place(mission_panel, 0.034, 0.638, 0.217, 0.698)
	_home_root.add_child(mission_panel)
	var mission_row := HBoxContainer.new()
	mission_row.add_theme_constant_override("separation", 10)
	mission_panel.add_child(mission_row)
	mission_row.add_child(_Icons.rect("clock", 24.0))
	var mission_label := _home_label("DAILY MISSIONS (%d/%d)" % [PLACEHOLDER_MISSIONS_DONE, PLACEHOLDER_MISSIONS_TOTAL], 14, true)
	mission_label.name = "MissionsText"
	mission_label.clip_text = false
	mission_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mission_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission_row.add_child(mission_label)


func _build_home_battle_pass() -> void:
	var panel := _home_panel("BattlePassPanel", 10.0)
	_place(panel, 0.804, 0.212, 0.966, 0.568)
	_home_root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	header.add_child(_Icons.rect("bp_badge", 42.0))
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", 0)
	header.add_child(titles)
	titles.add_child(_home_label("BATTLE PASS", 22, true))
	titles.add_child(_home_label(PLACEHOLDER_SEASON, 10, false))

	var tier_panel := _home_panel("TierPanel", 8.0)
	tier_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(tier_panel)
	var tier_row := HBoxContainer.new()
	tier_row.add_theme_constant_override("separation", 10)
	tier_panel.add_child(tier_row)
	tier_row.add_child(_Icons.rect("tier", 32.0))
	var tier_col := VBoxContainer.new()
	tier_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tier_col.alignment = BoxContainer.ALIGNMENT_CENTER
	tier_col.add_theme_constant_override("separation", 5)
	tier_row.add_child(tier_col)
	var tier_line := HBoxContainer.new()
	tier_col.add_child(tier_line)
	var tier_label := _home_label("TIER %d" % PLACEHOLDER_BP_TIER, 16, true)
	tier_label.clip_text = false
	tier_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tier_line.add_child(tier_label)
	var tier_xp := _home_label("%s / %s XP" % [_thousands(PLACEHOLDER_BP_XP), _thousands(PLACEHOLDER_BP_XP_PER_TIER)], 11, false)
	tier_xp.clip_text = false
	tier_line.add_child(tier_xp)
	var tier_bar := _Segment.new(10.0)
	tier_bar.segments = 18
	tier_bar.ratio = float(PLACEHOLDER_BP_XP) / float(PLACEHOLDER_BP_XP_PER_TIER)
	tier_col.add_child(tier_bar)

	var reward_panel := _home_panel("RewardPanel", 8.0)
	reward_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(reward_panel)
	var reward_row := HBoxContainer.new()
	reward_row.add_theme_constant_override("separation", 8)
	reward_panel.add_child(reward_row)
	var reward_text := VBoxContainer.new()
	reward_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reward_text.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_text.add_theme_constant_override("separation", 0)
	reward_row.add_child(reward_text)
	reward_text.add_child(_home_label("NEXT REWARD:", 10, false))
	var reward_name := _home_label(PLACEHOLDER_REWARD, 16, true)
	reward_name.clip_text = false
	reward_text.add_child(reward_name)
	# Item preview: the charm drawn as a gem in a framed slot.
	var reward_slot := _home_panel("RewardSlot", 4.0)
	reward_slot.custom_minimum_size = Vector2(50, 50)
	reward_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var slot_icon := _Icons.art("res://art/ui/neon_x_charm.png", 42.0, "gem")
	slot_icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reward_slot.add_child(slot_icon)
	reward_row.add_child(reward_slot)

	var view_pass := _home_action_button("VIEW PASS / CLAIM REWARDS", func() -> void: _show(Page.BATTLE_PASS))
	view_pass.custom_minimum_size = Vector2(0, 44)
	view_pass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_pass.add_theme_font_size_override("font_size", 13)
	box.add_child(view_pass)


func _build_home_bottom() -> void:
	# Map card: the whole card opens the mode / map page.
	var map_title := _home_label("SELECT MODE / MAP", 11, false)
	_place(map_title, 0.632, 0.672, 0.795, 0.705)
	_home_root.add_child(map_title)
	var map_panel := _home_panel("MapPanel", 4.0)
	_place(map_panel, 0.632, 0.708, 0.795, 0.947)
	_home_root.add_child(map_panel)
	var map_box := VBoxContainer.new()
	map_box.add_theme_constant_override("separation", 3)
	map_panel.add_child(map_box)
	_map_image = TextureRect.new()
	_map_image.custom_minimum_size = Vector2(0, 70)
	_map_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_map_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_box.add_child(_map_image)
	var map_text := VBoxContainer.new()
	map_text.add_theme_constant_override("separation", 0)
	map_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_box.add_child(map_text)
	_map_label = _home_label("", 14, true)
	map_text.add_child(_map_label)
	_map_mode_label = _home_label("Practice against bots or online", 10, false)
	map_text.add_child(_map_mode_label)
	map_panel.add_child(_hit_button("CHANGE MODE / MAP", func() -> void: _show(Page.SOLO)))

	# Weapon card: name, three stat bars, the 3D weapon, slots and CUSTOMIZE.
	var weapon_title := _home_label("LOADOUT / WEAPON", 11, false)
	_place(weapon_title, 0.804, 0.600, 0.966, 0.634)
	_home_root.add_child(weapon_title)
	var weapon_panel := _home_panel("WeaponPanel", 9.0)
	_place(weapon_panel, 0.804, 0.638, 0.966, 0.832)
	_home_root.add_child(weapon_panel)
	var weapon_box := VBoxContainer.new()
	weapon_box.add_theme_constant_override("separation", 3)
	weapon_panel.add_child(weapon_box)
	_weapon_label = _home_label("", 16, true)
	weapon_box.add_child(_weapon_label)
	var middle := HBoxContainer.new()
	middle.add_theme_constant_override("separation", 6)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	weapon_box.add_child(middle)
	var stats := VBoxContainer.new()
	stats.custom_minimum_size = Vector2(58, 0)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 5)
	middle.add_child(stats)
	_dmg_bar = _stat_row(stats, "DMG")
	_mag_bar = _stat_row(stats, "MAG")
	_rate_bar = _stat_row(stats, "RATE")
	var weapon_frame := SubViewportContainer.new()
	weapon_frame.name = "LobbyWeaponPreview"
	weapon_frame.custom_minimum_size = Vector2(0, 46)
	weapon_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	weapon_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	weapon_frame.stretch = true
	weapon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_weapon_viewport.own_world_3d = true
	_weapon_viewport.transparent_bg = true
	_weapon_viewport.msaa_3d = Viewport.MSAA_2X
	_weapon_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_weapon_viewport.size = Vector2i(720, 260)
	weapon_frame.add_child(_weapon_viewport)
	middle.add_child(weapon_frame)
	var weapon_row := HBoxContainer.new()
	weapon_row.add_theme_constant_override("separation", 4)
	weapon_box.add_child(weapon_row)
	for i in 3:
		var slot := _home_panel("AttachmentSlot%d" % i, 2.0)
		slot.custom_minimum_size = Vector2(28, 28)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var plus := _home_label("+", 14, false)
		plus.clip_text = false
		plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.add_child(plus)
		weapon_row.add_child(slot)
	var customize := _home_action_button("CUSTOMIZE WEAPON", func() -> void: _show(Page.LOADOUT))
	customize.custom_minimum_size = Vector2(0, 32)
	customize.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	customize.add_theme_font_size_override("font_size", 11)
	weapon_row.add_child(customize)
	_weapon_stats_label = _home_label("", 10, false)
	_weapon_stats_label.visible = false
	weapon_box.add_child(_weapon_stats_label)
	_build_weapon_stage()
	_update_home_weapon()
	_update_home_map()

	# START GAME: the primary call to action.
	var start := _home_action_button("", _start_solo)
	_place(start, 0.804, 0.852, 0.966, 0.947)
	start.size_flags_horizontal = Control.SIZE_FILL
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		var box_style := _Chamfer.make(Color(0.04, 0.22, 0.30, 0.96), HUD_CYAN, 10.0, 6.0,
				Color(0.015, 0.07, 0.10, 0.96), Color(HUD_CYAN, 0.42))
		box_style.border_width = 2.0
		if state == "hover" or state == "focus":
			box_style.fill_top = Color(0.07, 0.34, 0.45, 0.98)
		elif state == "pressed" or state == "hover_pressed":
			box_style.fill_top = Color(0.10, 0.46, 0.60, 1.0)
		start.add_theme_stylebox_override(state, box_style)
	var start_box := VBoxContainer.new()
	start_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	start_box.alignment = BoxContainer.ALIGNMENT_CENTER
	start_box.add_theme_constant_override("separation", 0)
	start_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start.add_child(start_box)
	var start_title := _home_label("START GAME", 28, true)
	start_title.clip_text = false
	start_title.add_theme_color_override("font_color", Color.WHITE)
	start_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_box.add_child(start_title)
	var start_sub := _home_label("SINGLE PLAYER / LAN / HOST", 10, false)
	start_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_box.add_child(start_sub)
	_home_root.add_child(start)
	_first[Page.HOME] = start


## Counter in the utility bar: icon, then the amount.
func _currency_chip(icon_name: String, amount: int) -> HBoxContainer:
	var chip := HBoxContainer.new()
	chip.add_theme_constant_override("separation", 6)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_child(_Icons.rect(icon_name, 26.0))
	var value := _home_label(str(amount), 18, true)
	value.clip_text = false
	value.custom_minimum_size.x = 16.0
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(value)
	return chip


## An invisible full-size button laid over a card, so the whole card taps.
func _hit_button(tip: String, action: Callable) -> Button:
	var hit := Button.new()
	hit.flat = true
	hit.tooltip_text = tip
	var hover := _Chamfer.make(Color(HUD_CYAN, 0.07), HUD_CYAN, 8.0, 0.0)
	hover.border_width = 2.0
	hit.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	hit.add_theme_stylebox_override("hover", hover)
	hit.add_theme_stylebox_override("pressed", hover)
	hit.add_theme_stylebox_override("focus", hover)
	hit.pressed.connect(action)
	return hit


static func _thousands(value: int) -> String:
	var digits := str(absi(value))
	var out := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += ","
		out += digits[i]
	return ("-" if value < 0 else "") + out


func _build_home_notices() -> void:
	# Status, storage and update notices stay available, kept unobtrusive.
	_notices = VBoxContainer.new()
	_place(_notices, 0.25, 0.15, 0.62, 0.23)
	_notices.add_theme_constant_override("separation", 3)
	_home_root.add_child(_notices)
	_status = UiStyle.label("")
	_status.add_theme_color_override("font_color", UiStyle.DANGER)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.visible = false
	_notices.add_child(_status)
	var storage := UiStyle.label("MENU_PROFILE_NOT_SAVED")
	storage.add_theme_color_override("font_color", UiStyle.WARN)
	storage.visible = not Platform.storage_available
	_notices.add_child(storage)
	_update_notice = UpdateNotice.new()
	_notices.add_child(_update_notice)


func _home_bar(height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 0.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.02, 0.07, 0.09, 0.9)
	back.border_color = Color(UiStyle.ACCENT, 0.35)
	back.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UiStyle.ACCENT
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


## "DMG ▬▬▬" row for the weapon card; returns its bar.
func _stat_row(parent: Control, caption: String) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	parent.add_child(row)
	var label := _home_label(caption, 9, false)
	label.custom_minimum_size = Vector2(26, 0)
	row.add_child(label)
	var bar := _home_bar(5.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(bar)
	return bar


func _build_home_hero() -> void:
	# Start loading the selected operator's complete rig in parallel with the
	# menu UI. Previously Meshy rigs were loaded synchronously inside setup(),
	# stalling menu construction until their mesh, skin and animation were read.
	var style := CharacterRig.selectable_style(MatchConfig.profile_character())
	for resource_path in _hero_resource_paths(style):
		var request_error := ResourceLoader.load_threaded_request(resource_path, "", true)
		if request_error != OK and request_error != ERR_BUSY:
			Log.w("lobby", "could not start threaded hero load for %s: %s" % [
					resource_path, error_string(request_error)])
	# Drag across the operator to turn it.
	var drag := Control.new()
	drag.name = "HeroDrag"
	_place(drag, 0.31, 0.16, 0.62, 0.98)
	drag.gui_input.connect(_on_hero_drag)
	_home_root.add_child(drag)
	# The operator lives in the Backdrop's own 3D scene (same floor, lights,
	# shadows and camera as the hangar); there is no separate viewport.
	_spawn_hero_rig()
	_hero_idle.alive = true
	# Aim blend: -1 is the lowered pose, 0 the level aim. Slightly lowered, and
	# the operator is turned 3/4 (hero_yaw): rifle across the chest, not pointed
	# at the camera.
	_hero_idle.pitch = 0.0
	_hero_idle.move_state = PlayerSimState.Move.GROUND


func _on_hero_drag(event: InputEvent) -> void:
	var drag_x := 0.0
	var screen_drag := event as InputEventScreenDrag
	if screen_drag != null:
		drag_x = screen_drag.screen_relative.x
	else:
		var motion := event as InputEventMouseMotion
		if motion == null or (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			return
		drag_x = motion.relative.x
	if not is_zero_approx(drag_x):
		hero_yaw = wrapf(hero_yaw + drag_x * TAU * 1.5 / maxf(size.x, 1.0), -PI, PI)


## Lobby tint for the operator's light strips: the profile's pick, or the
## brand cyan when the profile leaves it on "auto".
func _hero_color() -> Color:
	var pick := MatchConfig.profile_color()
	if pick <= 0:
		return Color(0.31, 0.89, 1.0)
	return PlayerVisual.color_for(0, pick)


## Builds the selected operator with its weapon and hands it to the Backdrop.
func _hero_resource_paths(style: String) -> PackedStringArray:
	var paths := PackedStringArray()
	if MeshyRig.MIXAMO.has(style):
		paths.append(MeshyRig.scene_path(style))
		if ResourceLoader.exists(MeshyRig.anims_path(style)):
			paths.append(MeshyRig.anims_path(style))
	else:
		paths.append_array([
			MeshyRig.rig_scene_path(style),
			MeshyRig.tier_mesh_path(style, "high"),
			MeshyRig.tier_material_path(style, "high"),
			MeshyRig.finger_skin_path(style),
			MeshyRig.anims_path(style)
		])
	return paths


func _spawn_hero_rig() -> void:
	var style := CharacterRig.selectable_style(MatchConfig.profile_character())
	# Wait without blocking the main thread; the rest of the lobby remains
	# interactive while the selected model's resources finish loading.
	for resource_path in _hero_resource_paths(style):
		while true:
			var status := ResourceLoader.load_threaded_get_status(resource_path)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				ResourceLoader.load_threaded_get(resource_path)
				break
			if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				Log.w("lobby", "threaded hero load failed for %s; setup will use the normal loader" % resource_path)
				break
			await get_tree().process_frame
	_hero_time = 0.0
	_hero_rig = CharacterRig.create(style)
	if _hero_rig is MeshyRig:
		(_hero_rig as MeshyRig).full_detail = true
	$Backdrop.set_hero(_hero_rig)
	_hero_rig.setup(_hero_color())
	if _hero_rig is ArmoredRig:
		(_hero_rig as ArmoredRig).display_pose = true
	if _hero_rig is MeshyRig:
		# Close the left fingers around the fore-end.
		MeshyRig._curl((_hero_rig as MeshyRig)._skeleton, "Left", MeshyRig.FP_SUPPORT_CURL)
	# The shader tints the light armour plates with the player colour; in the
	# lobby only the light strips should take it, so the armour stays dark.
	if _hero_darken == null:
		_hero_darken = StandardMaterial3D.new()
		_hero_darken.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_hero_darken.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_hero_darken.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		_hero_darken.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	for mesh: MeshInstance3D in _hero_rig.find_children("*", "MeshInstance3D", true, false):
		var hero_material := mesh.material_override as ShaderMaterial
		if hero_material != null:
			hero_material.set_shader_parameter("plate_tint", 0.08)
			hero_material.set_shader_parameter("rim", 0.22)
		# Darkens the pale armour textures for the lobby (multiply overlay).
		mesh.material_overlay = _hero_darken
	var primary_index := clampi(MatchConfig.profile_primary(), 0, Loadouts.PRIMARIES.size() - 1)
	_hero_rig.set_weapon(Loadouts.PRIMARIES[primary_index].id)
	# The selectable Meshy rigs face the opposite direction from the camera in
	# their imported rest orientation; turn the operator towards us.
	_hero_rig.rotation.y = PI


func _home_icon_button(icon_name: String, tooltip: String, action: Callable) -> Button:
	var button := Button.new()
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(38, 38)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.icon = _Icons.texture(icon_name, 24.0)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 22)
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", _Chamfer.make(Color(HUD_CYAN, 0.16), Color(HUD_CYAN, 0.8), 5.0, 6.0))
	button.add_theme_stylebox_override("pressed", _Chamfer.make(Color(HUD_CYAN, 0.32), HUD_CYAN, 5.0, 6.0))
	button.add_theme_stylebox_override("focus", _Chamfer.make(Color.TRANSPARENT, Color.WHITE, 5.0, 6.0))
	button.pressed.connect(action)
	return button


func _home_panel(panel_name: String, margin: float = 11.0) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = panel_name
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.add_theme_stylebox_override("panel",
			_Chamfer.make(Color(0.043, 0.075, 0.106, 0.85), Color("253748"), 8.0, margin))
	return panel


func _home_label(value: String, font_size: int, bright: bool) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_override("font", UiStyle.font_display_bold if bright else UiStyle.font_display)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", UiStyle.TEXT if bright else UiStyle.TEXT_DIM)
	label.clip_text = true
	# Thin dark outline so captions stay readable over the bright painted floor.
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.02, 0.04, 0.9))
	label.add_theme_constant_override("outline_size", 3)
	return label


func _home_action_button(caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_override("font", UiStyle.font_display_bold)
	button.add_theme_font_size_override("font_size", 16)
	var normal := _Chamfer.make(Color(0.03, 0.09, 0.12, 0.92), Color(HUD_CYAN, 0.8), 6.0, 10.0)
	normal.border_width = 1.5
	var hover := _Chamfer.make(Color(HUD_CYAN, 0.2), HUD_CYAN, 6.0, 10.0)
	hover.border_width = 2.0
	var pressed := _Chamfer.make(Color(HUD_CYAN, 0.38), Color.WHITE, 6.0, 10.0)
	var focus := _Chamfer.make(Color(HUD_CYAN, 0.2), Color.WHITE, 6.0, 10.0)
	focus.border_width = 2.0
	var disabled := _Chamfer.make(Color(0.03, 0.06, 0.08, 0.7), Color("253748"), 6.0, 10.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", UiStyle.TEXT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)
	button.pressed.connect(action)
	return button


func _build_weapon_stage() -> void:
	_weapon_stage = Node3D.new()
	_weapon_viewport.add_child(_weapon_stage)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.background_color = Color(0.008, 0.02, 0.035, 0.0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.58, 0.72, 0.84)
	env.environment.ambient_light_energy = 1.7
	_weapon_stage.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-24, -32, 0)
	key.light_energy = 2.8
	_weapon_stage.add_child(key)
	var rim := OmniLight3D.new()
	rim.position = Vector3(0.7, 0.5, -0.35)
	rim.light_color = UiStyle.ACCENT
	rim.light_energy = 1.4
	rim.omni_range = 2.5
	_weapon_stage.add_child(rim)
	# Side view of the weapon, centred on its middle (it extends from the
	# grip at the origin towards -Z). The camera joins the tree BEFORE
	# look_at: look_at needs the node inside the tree, and called before that
	# it failed silently, leaving the camera facing -Z and the preview empty.
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 0.32
	camera.near = 0.05
	camera.far = 10.0
	_weapon_stage.add_child(camera)
	camera.position = Vector3(1.65, 0.1, -0.3)
	camera.look_at(Vector3(0.0, 0.0, -0.3), Vector3.UP)
	camera.current = true


func _refresh_weapon_preview() -> void:
	if _weapon_stage == null:
		return
	if _weapon_model != null and is_instance_valid(_weapon_model):
		_weapon_model.queue_free()
	_weapon_model = WeaponModels.instantiate(Loadouts.PRIMARIES[clampi(MatchConfig.profile_primary(), 0,
			Loadouts.PRIMARIES.size() - 1)].id)
	if _weapon_model != null:
		_weapon_model.scale = Vector3.ONE * 1.8
		_weapon_model.rotation.y = 0.12
		_weapon_stage.add_child(_weapon_model)


func _update_home_map() -> void:
	if _map_image == null or _map_label == null:
		return
	var config := MatchConfig.make(MatchConfig.Mode.OFFLINE, "", MatchConfig.profile_bots())
	var info: Dictionary = Maps.LIST.get(config.map, Maps.LIST[Maps.DEFAULT])
	var thumb: String = str(info.get("thumb", ""))
	_map_image.texture = load(thumb) as Texture2D if not thumb.is_empty() and ResourceLoader.exists(thumb) else null
	var map_name := tr(str(info.get("name", config.map))).to_upper()
	var mode_name := tr(GameMode.NAME_KEYS[clampi(config.game_mode, 0, GameMode.NAME_KEYS.size() - 1)]).to_upper()
	_map_label.text = "%s - %s" % [map_name, mode_name]


func _update_home_weapon() -> void:
	var index := clampi(MatchConfig.profile_primary(), 0, Loadouts.PRIMARIES.size() - 1)
	var weapon: WeaponData = Loadouts.PRIMARIES[index]
	if _weapon_label != null:
		_weapon_label.text = weapon.display_name.to_upper()
	if _dmg_bar != null:
		# Bars are relative to the best of the primaries, so they compare.
		var best_damage := 1.0
		var best_mag := 1.0
		var fastest := 9999.0
		for other: WeaponData in Loadouts.PRIMARIES:
			best_damage = maxf(best_damage, other.damage)
			best_mag = maxf(best_mag, float(other.mag_size))
			fastest = minf(fastest, float(other.ticks_between_shots))
		_dmg_bar.value = weapon.damage / best_damage
		_mag_bar.value = float(weapon.mag_size) / best_mag
		_rate_bar.value = fastest / maxf(float(weapon.ticks_between_shots), 1.0)
	if _weapon_stats_label != null:
		_weapon_stats_label.text = "DMG  %.0f   ·   MAG  %d   ·   FIRE  %d TICKS" % [weapon.damage, weapon.mag_size, weapon.ticks_between_shots]
	_refresh_weapon_preview()
	_refresh_hero_rig()
	_refresh_pick_pages()


func _refresh_hero_rig() -> void:
	if _hero_rig == null or not is_instance_valid(_hero_rig):
		return
	_hero_rig.queue_free()
	_spawn_hero_rig()


func _build_pick_page(page: int, operators: bool) -> void:
	var column := _page_root(page)
	var heading := "LOBBY_OPERATORS" if operators else "LOBBY_LOADOUT"
	column.add_child(MenuKit.header(heading, "MENU_BACK", _go_back))
	var intro := _home_label(tr("LOBBY_OPERATOR_INTRO") if operators else tr("LOBBY_LOADOUT_INTRO"), 16, false)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(intro)
	var grid := GridContainer.new()
	grid.columns = 4 if operators or not Platform.is_mobile() else 2
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	column.add_child(grid)
	if operators:
		for i in CharacterRig.SELECTABLE.size():
			var index := i
			var button := _home_action_button(tr(CharacterRig.SELECTABLE_KEYS[i]), _select_operator.bind(index))
			button.custom_minimum_size = Vector2(180, 86)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(button)
			_operator_buttons.append(button)
	else:
		for i in Loadouts.PRIMARIES.size():
			var index := i
			var weapon: WeaponData = Loadouts.PRIMARIES[i]
			var card := _home_panel("WeaponChoice_%s" % str(weapon.id))
			card.custom_minimum_size = Vector2(190, 170)
			grid.add_child(card)
			var card_box := VBoxContainer.new()
			card_box.add_theme_constant_override("separation", 8)
			card.add_child(card_box)
			var stats := _home_label("DMG  %.0f   ·   MAG  %d" % [weapon.damage, weapon.mag_size], 12, false)
			stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			card_box.add_child(stats)
			var button := _home_action_button(weapon.display_name, _select_primary.bind(index))
			button.custom_minimum_size = Vector2(0, 52)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_box.add_child(button)
			_loadout_buttons.append(button)
	var note := _home_label(tr("LOBBY_OPERATOR_NOTE") if operators else tr("LOBBY_LOADOUT_NOTE"), 13, false)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)
	var back := UiStyle.menu_button("MENU_BACK", &"GhostButton")
	back.pressed.connect(_go_back)
	column.add_child(back)
	_first[page] = back
	_refresh_pick_pages()


func _select_operator(index: int) -> void:
	if index < 0 or index >= CharacterRig.SELECTABLE.size():
		return
	var style: String = CharacterRig.SELECTABLE[index]
	if Unlocks.character_level(style) > Unlocks.level():
		return
	Settings.set_value("profile", "character", style)
	Settings.save_settings()
	_refresh_pick_pages()
	_update_home_weapon()


func _select_primary(index: int) -> void:
	if index < 0 or index >= Loadouts.PRIMARIES.size():
		return
	Settings.set_value("profile", "primary", index)
	Settings.save_settings()
	_refresh_pick_pages()
	_update_home_weapon()


func _refresh_pick_pages() -> void:
	var selected_operator := MatchConfig.profile_character()
	for i in _operator_buttons.size():
		var style: String = CharacterRig.SELECTABLE[i]
		var need := Unlocks.character_level(style)
		_operator_buttons[i].disabled = need > Unlocks.level()
		_operator_buttons[i].text = tr(CharacterRig.SELECTABLE_KEYS[i]) + ("  ·  " + (tr("CUSTOMIZE_LOCKED") % need) if need > Unlocks.level() else ("  ✓" if i == selected_operator else ""))
		_operator_buttons[i].modulate = UiStyle.ACCENT if i == selected_operator else Color.WHITE
	var selected_primary := MatchConfig.profile_primary()
	for i in _loadout_buttons.size():
		_loadout_buttons[i].text = Loadouts.PRIMARIES[i].display_name + ("  ✓" if i == selected_primary else "")
		_loadout_buttons[i].modulate = UiStyle.ACCENT if i == selected_primary else Color.WHITE


func _build_empty_section(page: int, title: String) -> void:
	var column := _page_root(page)
	column.add_child(MenuKit.header(title, "MENU_BACK", _go_back))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	var message := UiStyle.label("LOBBY_CONTENT_UNAVAILABLE", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
	message.add_theme_font_size_override("font_size", 28)
	column.add_child(message)
	var sub := UiStyle.label("LOBBY_CONTENT_NOTE", &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(sub)
	var after := Control.new()
	after.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(after)
	var back := UiStyle.menu_button("MENU_BACK", &"PrimaryButton")
	back.pressed.connect(_go_back)
	column.add_child(back)
	_first[page] = back


func _card(row: HBoxContainer, title: String, subtitle: String, icon: String, action: Callable) -> MenuTile:
	var tile := MenuTile.make(title, subtitle, icon)
	if Platform.is_mobile():
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		tile.custom_minimum_size = CARD_DESKTOP
	tile.pressed.connect(action)
	row.add_child(tile)
	return tile


## Level badge, name and XP; opens the profile.
func _player_card() -> Button:
	# One flat strip: the shield sits inside it on the left, directly followed
	# by the name and XP (top), rank and next level (middle) and the slanted XP
	# segments (bottom). Nothing overflows the card.
	var card := Button.new()
	card.custom_minimum_size = Vector2(300, 82)
	card.set_meta("ui_key", "MENU_PROFILE")
	var normal := _Chamfer.make(Color(0.03, 0.07, 0.10, 0.88), Color(HUD_CYAN, 0.55), 12.0, 8.0, Color(0, 0, 0, 0), Color(HUD_CYAN, 0.18))
	normal.cut_top_left = false
	normal.cut_bottom_right = false
	normal.cut_top_right = true
	normal.cut_bottom_left = false
	var hover := normal.duplicate() as StyleBox
	hover.set("fill_top", Color(0.05, 0.12, 0.16, 0.95))
	hover.set("border_color", HUD_CYAN)
	var pressed := normal.duplicate() as StyleBox
	pressed.set("fill_top", Color(0.08, 0.2, 0.26, 0.97))
	pressed.set("border_color", HUD_CYAN)
	card.add_theme_stylebox_override("normal", normal)
	card.add_theme_stylebox_override("hover", hover)
	card.add_theme_stylebox_override("pressed", pressed)
	card.add_theme_stylebox_override("hover_pressed", pressed)
	card.add_theme_stylebox_override("focus", hover)
	card.tooltip_text = "MENU_PROFILE"
	card.pressed.connect(func() -> void: _profile_panel.open(_player_name()))

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_right = -14.0
	row.offset_top = 6.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)

	var crest := Control.new()
	crest.custom_minimum_size = Vector2(62, 70)
	crest.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(crest)
	var crest_icon := _Icons.art("res://art/ui/rank_shield.png", 70.0, "shield")
	crest_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	crest_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.add_child(crest_icon)
	_badge = _home_label("1", 30, true)
	_badge.clip_text = false
	_badge.set_anchors_preset(Control.PRESET_FULL_RECT)
	_badge.offset_top = -2.0
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge.add_theme_color_override("font_color", Color.WHITE)
	crest.add_child(_badge)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 1)
	row.add_child(info)
	var top_row := HBoxContainer.new()
	info.add_child(top_row)
	_chip_name = _home_label("", 21, true)
	_chip_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(_chip_name)
	_xp_label = _home_label("", 12, true)
	_xp_label.clip_text = false
	_xp_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	top_row.add_child(_xp_label)
	var mid_row := HBoxContainer.new()
	mid_row.add_theme_constant_override("separation", 6)
	info.add_child(mid_row)
	_rank_label = _home_label("", 11, false)
	_rank_label.clip_text = false
	_rank_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rank_label.add_theme_color_override("font_color", Color("94A3B8"))
	mid_row.add_child(_rank_label)
	_next_level_label = _home_label("", 10, false)
	_next_level_label.clip_text = false
	mid_row.add_child(_next_level_label)
	var rank_badge := _Icons.rect("bp_badge", 18.0)
	mid_row.add_child(rank_badge)
	_xp_bar = _Segment.new(8.0)
	_xp_bar.segments = 22
	_xp_bar.slant = 5.0
	info.add_child(_xp_bar)

	var ignore: Array[Control] = [row, crest, crest_icon, _badge, info, top_row, _chip_name,
			_xp_label, mid_row, _rank_label, _next_level_label, rank_badge, _xp_bar]
	for c in ignore:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


func _build_solo() -> void:
	var column := _page_root(Page.SOLO)
	column.add_child(MenuKit.header("MENU_SINGLE_PLAYER", "MENU_BACK", _go_back))
	var c := MatchConfig.make(MatchConfig.Mode.OFFLINE, "", MatchConfig.profile_bots())
	column.add_child(MenuKit.section("MENU_SECTION_MAP"))
	var maps := HBoxContainer.new()
	maps.add_theme_constant_override("separation", 18)
	maps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(maps)
	for id: String in Maps.PLAYABLE:
		var tile := MenuTile.make(Maps.LIST[id].name, Maps.LIST[id].blurb, "", load(Maps.LIST[id].thumb))
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.selected = id == c.map
		tile.pressed.connect(_save_choice.bind("map", id))
		maps.add_child(tile)
		_map_tiles.append(tile)
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 40)
	column.add_child(options)
	_mode_chips = _option(options, "MENU_SECTION_MODE", GameMode.CHIP_KEYS, c.game_mode,
			func(i: int) -> void: _save_choice("mode", GameMode.IDS[i]))
	_duration_chips = _option(options, "MENU_SECTION_DURATION", MenuKit.duration_labels(),
			LobbySession.DURATIONS.find(c.minutes),
			func(i: int) -> void: _save_choice("minutes", LobbySession.DURATIONS[i]))
	var bot_options := HBoxContainer.new()
	bot_options.add_theme_constant_override("separation", 40)
	column.add_child(bot_options)
	_bot_stepper = _stepper(bot_options, "MENU_SECTION_BOTS", Stepper.new(1, c.max_bots(), c.clamp_bots(c.bots, false)),
			func(n: int) -> void: _save_choice("bots", n))
	_difficulty_chips = _option(bot_options, "MENU_SECTION_BOT_DIFFICULTY", MenuKit.difficulty_labels(),
			c.bot_difficulty, func(i: int) -> void: _save_choice("bot_difficulty", BotBrain.DIFFICULTY_IDS[i]))
	_ff_chips = _option(bot_options, "MENU_SECTION_FRIENDLY_FIRE", ["MENU_OFF", "MENU_ON"], 1 if c.friendly_fire else 0,
			func(i: int) -> void: _save_choice("friendly_fire", i == 1))
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	column.add_child(bottom)
	var hint := UiStyle.label("", &"DimLabel")
	_solo_hint = hint
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bottom.add_child(hint)
	# Multiplayer remains on the PLAY setup page; no duplicate shortcuts on Home.
	var host := UiStyle.menu_button("MENU_HOST", &"GhostButton")
	host.custom_minimum_size = Vector2(170, 58)
	host.pressed.connect(func() -> void: _show(Page.HOST))
	bottom.add_child(host)
	var join := UiStyle.menu_button("MENU_JOIN", &"GhostButton")
	join.custom_minimum_size = Vector2(170, 58)
	join.pressed.connect(func() -> void: _show(Page.JOIN))
	bottom.add_child(join)
	# Spectator mode: the same match with bots only, watched from their eyes.
	var watch := UiStyle.menu_button("MENU_WATCH", &"GhostButton")
	watch.custom_minimum_size = Vector2(170, 58)
	watch.alignment = HORIZONTAL_ALIGNMENT_CENTER
	watch.pressed.connect(_start_solo.bind(true))
	bottom.add_child(watch)
	var start := UiStyle.menu_button("MENU_START", &"PrimaryButton")
	start.custom_minimum_size = Vector2(260, 58)
	start.alignment = HORIZONTAL_ALIGNMENT_CENTER
	start.pressed.connect(_start_solo)
	bottom.add_child(start)
	_first[Page.SOLO] = start
	_update_solo()


## A captioned chip row in `parent`.
func _option(parent: Control, caption: String, labels: Array, selected: int, on_select: Callable) -> HBoxContainer:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	parent.add_child(box)
	box.add_child(MenuKit.section(caption))
	var chips := MenuKit.chips(labels, selected, on_select)
	box.add_child(chips)
	return chips


## A captioned stepper in `parent`; `on_change(value)`.
func _stepper(parent: Control, caption: String, stepper: Stepper, on_change: Callable) -> Stepper:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	parent.add_child(box)
	box.add_child(MenuKit.section(caption))
	box.add_child(stepper)
	stepper.changed.connect(on_change)
	return stepper


func _build_host() -> void:
	var column := _page_root(Page.HOST)
	column.add_child(MenuKit.header("MENU_HOST", "MENU_BACK", _go_back))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.custom_minimum_size.y = 300 if Platform.is_mobile() else HOST_CARD_DESKTOP.y
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	var lan := _card(row, "MENU_HOST_LAN", "MENU_HOST_LAN_SUB", "lan", _host_lobby.bind(false))
	lan.accent = UiStyle.GOOD
	var online := _card(row, "MENU_HOST_ONLINE", "MENU_HOST_ONLINE_SUB", "online", _host_lobby.bind(true))
	if not Platform.is_mobile():
		lan.custom_minimum_size = HOST_CARD_DESKTOP
		online.custom_minimum_size = HOST_CARD_DESKTOP
	_first[Page.HOST] = lan
	var after := Control.new()
	after.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(after)
	column.add_child(UiStyle.label("MENU_HOST_HINT", &"DimLabel"))


func _build_join() -> void:
	var column := _page_root(Page.JOIN)
	column.add_child(MenuKit.header("MENU_JOIN", "MENU_BACK", _go_back))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	# Left: every game we can see.
	var games := PanelContainer.new()
	games.theme_type_variation = &"CardPanel"
	games.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	games.size_flags_stretch_ratio = 1.8
	row.add_child(games)
	var list_box := VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 10)
	games.add_child(list_box)
	_games_label = MenuKit.section("MENU_GAMES_SEARCHING")
	list_box.add_child(_games_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_box.add_child(scroll)
	_game_list = VBoxContainer.new()
	_game_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_game_list)
	# Right: join by address or invite code.
	var direct := PanelContainer.new()
	direct.theme_type_variation = &"CardPanel"
	direct.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direct.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(direct)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	direct.add_child(box)
	box.add_child(MenuKit.section("MENU_JOIN_DIRECT"))
	var hint_key := "MENU_JOIN_DIRECT_HINT" if Online.available() else "MENU_JOIN_DIRECT_HINT_LAN"
	var hint := UiStyle.label("MENU_JOIN_DIRECT_HINT_WEB" if Platform.is_web() else hint_key, &"DimLabel")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	_address_edit = LineEdit.new()
	_address_edit.placeholder_text = "MENU_ADDRESS_PLACEHOLDER" if Online.available() else "MENU_ADDRESS_PLACEHOLDER_LAN"
	_address_edit.select_all_on_focus = true
	_address_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
	_address_edit.custom_minimum_size.y = 52
	var last: Variant = Settings.get_value("profile", "last_address")
	_address_edit.text = last if last is String else ""
	if Platform.is_web() and _address_edit.text.is_empty():
		# The page usually comes from the host itself.
		var page_host: Variant = JavaScriptBridge.eval("location.hostname")
		_address_edit.text = page_host if page_host is String else ""
	_address_edit.text_submitted.connect(func(_t: String) -> void: _join_manual())
	box.add_child(_address_edit)
	var connect := UiStyle.menu_button("MENU_CONNECT", &"PrimaryButton")
	connect.alignment = HORIZONTAL_ALIGNMENT_CENTER
	connect.pressed.connect(_join_manual)
	box.add_child(connect)
	# Spectate: games already playing are joined as a watcher.
	_watch_toggle = CheckButton.new()
	_watch_toggle.text = "MENU_JOIN_WATCH"
	_watch_toggle.button_pressed = Platform.user_args.has("--spectate")
	_watch_toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_watch_toggle)
	_join_status = UiStyle.label("")
	_join_status.add_theme_color_override("font_color", UiStyle.DANGER)
	_join_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_join_status)
	_first[Page.JOIN] = _address_edit


## Shows a page with a short slide-in; sub-pages dim the backdrop.
func _show(page: int, animate: bool = true) -> void:
	_page = page
	for p: int in _pages:
		(_pages[p] as Control).visible = p == page
	_set_browsing(page == Page.JOIN)
	if page == Page.SOLO:
		_update_solo()
	var root: Control = _pages[page]
	var tween := create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_dim, "modulate:a", 0.0 if page == Page.HOME else 0.62, 0.3)
	if animate:
		# Slide by the margin: moving an anchored page would break its size.
		root.modulate.a = 0.0
		tween.tween_property(root, "modulate:a", 1.0, 0.25)
		tween.tween_method(func(v: float) -> void: root.add_theme_constant_override("margin_left", roundi(v)),
				MARGIN.x + 48.0, MARGIN.x, 0.3)
	(_first[page] as Control).grab_focus.call_deferred()


func _go_back() -> void:
	if _page == Page.HOME:
		return
	var from := _page
	_show(Page.HOME)
	if _opener.has(from):  # focus the card that led here
		(_opener[from] as Control).grab_focus.call_deferred()


## Escape / Android back: up to the home page, then asks to quit.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or _settings.visible or _profile_panel.visible \
			or _account_panel.visible or (_update_notice.dialog != null and _update_notice.dialog.visible):
		return
	get_viewport().set_input_as_handled()
	if _quit_panel.visible:
		_quit_panel.visible = false
		(_first[Page.HOME] as Control).grab_focus()
	elif _page != Page.HOME:
		_go_back()
	elif not Platform.is_web():
		_quit_panel.visible = true


func _make_quit_panel() -> Control:
	var parts := UiStyle.menu_overlay()
	var root: Control = parts[0]
	var box: VBoxContainer = parts[1]
	root.visible = false
	var text := UiStyle.label("QUIT_CONFIRM", &"HeaderLabel")
	text.add_theme_font_size_override("font_size", 30)
	box.add_child(text)
	var stay := UiStyle.menu_button("LEAVE_CONFIRM_NO", &"PrimaryButton")
	stay.pressed.connect(func() -> void:
		root.visible = false
		(_first[Page.HOME] as Control).grab_focus())
	box.add_child(stay)
	var quit := UiStyle.menu_button("MENU_QUIT")
	quit.pressed.connect(get_tree().quit)
	box.add_child(quit)
	root.visibility_changed.connect(func() -> void:
		if root.visible:
			stay.grab_focus())
	return root


## Entrance: the title slides in and the cards fade up one after another.
func _animate_in() -> void:
	var home: Control = _pages[Page.HOME]
	var nav: Control = home.find_child("TopNavigation", true, false)
	var title: Control = home.find_child("IONFALL", true, false)
	if nav != null:
		nav.modulate.a = 0.0
		create_tween().tween_property(nav, "modulate:a", 1.0, 0.45)
	if title != null:
		title.modulate.a = 0.0
		create_tween().tween_property(title, "modulate:a", 1.0, 0.5)


func _show_status(text: String) -> void:
	_status.text = text
	_status.visible = true
	_join_status.text = text if _page == Page.JOIN else ""


# --- Player card ---

func _process(delta: float) -> void:
	if _hero_rig != null and is_instance_valid(_hero_rig):
		_hero_time += delta
		_hero_rig.rotation.y = PI + hero_yaw
		# Settle into the pose, then hold perfectly still.
		_hero_rig.animate(_hero_idle, delta if _hero_time < 0.6 else 0.0, 1.8)
	if _weapon_model != null and is_instance_valid(_weapon_model):
		_weapon_time += delta
		_weapon_model.rotation.y = 0.12 + sin(_weapon_time * 0.35) * 0.035


## Level badge and XP progress from the local profile (PLAN §3.13).
func _update_player_card() -> void:
	var lv := ProfileData.level_for(Profile.data.xp())
	_badge.text = str(lv.level)
	_chip_name.text = _player_name()
	_rank_label.text = "%s  %s" % [CLAN_TAG, RANK_LADDER[clampi((lv.level - 1) / 3, 0, RANK_LADDER.size() - 1)]]
	_xp_label.text = "%d / %d XP" % [lv.into, lv.needed]
	_next_level_label.text = "NEXT LEVEL: LVL %d" % (lv.level + 1)
	_xp_bar.ratio = float(lv.into) / maxf(float(lv.needed), 1.0)


## The profile name, or a dev `--name` for this session.
func _player_name() -> String:
	return ServerSession.sanitize_name(Platform.get_user_arg("--name", MatchConfig.profile_name()))


# --- Single player: map, mode, duration and bots (saved for next time) ---

func _save_choice(key: String, value: Variant) -> void:
	Settings.set_value("profile", key, value)
	Settings.save_settings()
	_update_solo()


func _update_solo() -> void:
	var c := MatchConfig.make(MatchConfig.Mode.OFFLINE, "", MatchConfig.profile_bots())
	_update_home_map()
	MatchPreload.prefetch(c.map)
	for i in _map_tiles.size():
		_map_tiles[i].selected = Maps.PLAYABLE[i] == c.map
	MenuKit.select_chip(_mode_chips, c.game_mode)
	var bots := c.clamp_bots(c.bots, false)
	if c.game_mode == GameMode.WAVES:
		_solo_hint.text = tr("MENU_SOLO_HINT_WAVES")
	else:
		_solo_hint.text = tr("MENU_SOLO_HINT_ONE") if bots == 1 else tr("MENU_SOLO_HINT") % bots
	MenuKit.select_chip(_duration_chips, LobbySession.DURATIONS.find(c.minutes))
	_bot_stepper.set_value(bots)
	MenuKit.select_chip(_difficulty_chips, c.bot_difficulty)
	MenuKit.select_chip(_ff_chips, 1 if c.friendly_fire else 0)
	# Co-op waves bring their own bots; friendly fire needs teams.
	_bot_stepper.set_enabled(c.game_mode != GameMode.WAVES)
	MenuKit.set_chips_enabled(_ff_chips, MatchConfig.friendly_fire_applies(c.game_mode))


## After a match was lost to the network, a button rejoins it with our
## token while the server keeps our place (PLAN §3.4: 60 s).
func _offer_rejoin() -> void:
	var offer := MatchConfig.open_rejoin()
	if offer.is_empty():
		return
	var button := UiStyle.menu_button("MENU_REJOIN", &"PrimaryButton")
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.custom_minimum_size = Vector2(320, 54)
	_notices.add_child(button)
	button.pressed.connect(func() -> void:
		var config: MatchConfig = offer.config
		config.reconnect_token = offer.token
		config.map_retried = false
		config.from_lobby = false
		MatchConfig.rejoin = {}
		MatchConfig.pending = config
		LoadingCover.change_scene(get_tree(), MATCH))
	get_tree().create_timer((int(offer.until_ms) - Time.get_ticks_msec()) / 1000.0).timeout.connect(func() -> void:
		if is_instance_valid(button):
			button.queue_free())
	_first[Page.HOME] = button


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_node_ready():
		_try_join_link()


## daki://join?host=…&port=… (PLAN §3.6): from the command line or an
## Android intent.
func _try_join_link() -> bool:
	var link := Platform.take_join_link()
	if link.is_empty():
		return false
	var config := _config(MatchConfig.Mode.JOIN)
	config.address = link.host
	config.port = link.port
	_go(LOBBY, config)
	return true


# --- Join: LAN and online games, or an address / invite code ---

## While the join screen is open, LAN beacons are heard and online games are
## listed every few seconds (PLAN §3.6).
func _set_browsing(on: bool) -> void:
	if Platform.is_web():
		_games_label.text = tr("MENU_LAN_UNAVAILABLE_WEB")  # no UDP broadcast in browsers
		return
	if on and _browser == null:
		_browser = Discovery.Browser.new()
		_browser.changed.connect(_refresh_games)
		add_child(_browser)
		_refresh_games()
		if Online.available():
			_list_online()
	elif not on and _browser != null:
		_browser.queue_free()
		_browser = null


func _list_online() -> void:
	if _listing:
		return
	_listing = true
	while _browser != null and is_inside_tree():
		var listed: Dictionary = await Online.list_games(_player_name())
		if not is_inside_tree():
			return
		_online_games = listed.get("games", [])
		_online_error = listed.get("error", "")
		_refresh_games()
		await get_tree().create_timer(ONLINE_LIST_INTERVAL_S).timeout
	_listing = false


func _refresh_games() -> void:
	for child in _game_list.get_children():
		child.queue_free()
	var lan := _browser.sorted() if _browser != null else []
	var count := lan.size() + _online_games.size()
	if _browser != null and not _browser.listening and _online_games.is_empty():
		_games_label.text = tr("MENU_LAN_UNAVAILABLE")
	else:
		_games_label.text = tr("MENU_GAMES_SEARCHING") if count == 0 else tr("MENU_GAMES") % count
	if not _online_error.is_empty():
		_games_label.text += " · " + tr("NET_ONLINE_ERROR") % _online_error
	if count == 0:
		var empty := UiStyle.label("MENU_GAMES_EMPTY", &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.custom_minimum_size.y = 160
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_game_list.add_child(empty)
	for b: Discovery.Beacon in lan:
		var lobby := b.flags & Discovery.FLAG_LOBBY != 0
		var row := _game_row("lan", b.name, b.mode, b.map, b.combatants, b.max_combatants, lobby)
		if not b.compatible():
			row.subtitle += " · " + tr("MENU_LAN_OTHER_VERSION") % b.build
			row.disabled = true
		var address := b.address
		var port := b.game_port
		var map := b.map
		row.pressed.connect(func() -> void:
			var config := _config(MatchConfig.Mode.JOIN)
			config.address = address
			config.port = port
			config.spectate = _watch_toggle.button_pressed and not lobby
			if Maps.has(map):
				config.map = map
			_go(LOBBY if lobby else MATCH, config))
	for g: Dictionary in _online_games:
		var lobby: bool = g.get("state", "") == "lobby"
		var row := _game_row("online", str(g.get("name", g.code)), str(g.get("mode", "ffa")),
				str(g.get("map", "")), int(g.get("players", 0)), int(g.get("max", 0)), lobby)
		var host_id: String = g.host_id
		var code: String = g.code
		var map := str(g.get("map", ""))
		row.pressed.connect(func() -> void:
			var config := _config(MatchConfig.Mode.JOIN)
			config.online = true
			config.online_code = code
			config.online_host = host_id
			config.spectate = _watch_toggle.button_pressed and not lobby
			if Maps.has(map):
				config.map = map
			_go(LOBBY if lobby else MATCH, config))


## A game card over its map's picture: "Name's game · 2/8" above
## "LAN · In lobby · Mode · Map"; green while in the lobby, orange playing.
func _game_row(kind: String, title: String, mode: String, map: String, players: int, max_players: int,
		lobby: bool) -> MenuTile:
	var map_name := tr(Maps.LIST[map].name) if Maps.has(map) else map
	var mode_name := tr(GameMode.NAME_KEYS[GameMode.from_id(mode)])
	var heading := title + ("  ·  %d/%d" % [players, max_players] if max_players > 0 else "")
	var details := " · ".join(PackedStringArray([tr("MENU_TAG_LAN" if kind == "lan" else "MENU_TAG_ONLINE"),
			tr("MENU_IN_LOBBY" if lobby else "MENU_IN_MATCH"), mode_name, map_name]))
	var thumb: Texture2D = load(Maps.LIST[map].thumb) if Maps.has(map) and Maps.LIST[map].has("thumb") else null
	var row := MenuTile.make(heading, details, kind, thumb)
	row.set_meta("ui_key", heading + " · " + details)
	row.accent = UiStyle.GOOD if lobby else UiStyle.WARN
	row.custom_minimum_size.y = 96
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game_list.add_child(row)
	return row


## Address (optionally :port) or invite code from the field: into the
## host's lobby (or its match, if it already started).
func _join_manual() -> void:
	var config := _config(MatchConfig.Mode.JOIN)
	config.spectate = _watch_toggle.button_pressed
	var code := Online.parse_code(_address_edit.text)
	if not code.is_empty() and Online.available():
		config.online = true
		config.online_code = code
		Settings.set_value("profile", "last_address", code)
	else:
		var address := _address_edit.text.strip_edges()
		var colon := address.rfind(":")
		if colon > 0 and address.count(":") == 1 and address.substr(colon + 1).is_valid_int():
			config.port = clampi(address.substr(colon + 1).to_int(), 1, 65535)
			address = address.left(colon)
		# Browsers resolve names themselves (the page's own host is prefilled).
		var web_name := Platform.is_web() and not address.is_empty() and not " " in address
		if not address.is_valid_ip_address() and not web_name:
			_show_status(tr("MENU_BAD_ADDRESS"))
			return
		config.address = address
		Settings.set_value("profile", "last_address", address)
	Settings.save_settings()
	_go(LOBBY, config)


# --- Starting ---

## `watch`: spectator mode, bots only (a bot fills our place).
func _start_solo(watch: bool = false) -> void:
	var config := _config(MatchConfig.Mode.OFFLINE, MatchConfig.profile_bots())
	config.bots = config.clamp_bots(config.bots, false)
	config.spectate = watch or Platform.user_args.has("--spectate")
	_go(MATCH, config)


func _host_lobby(online: bool) -> void:
	var config := _config(MatchConfig.Mode.HOST, MatchConfig.profile_bots())
	config.online = online
	config.bots = config.clamp_bots(config.bots, true)
	_go(LOBBY, config)


## Dev quick launch: a hosted match without a lobby (soak tests).
func _host_match(online: bool) -> void:
	var config := _config(MatchConfig.Mode.HOST, MatchConfig.profile_bots())
	config.online = online
	config.bots = config.clamp_bots(config.bots, true)
	_go(MATCH, config)


func _config(mode: int, bots: int = 0) -> MatchConfig:
	return MatchConfig.make(mode, _player_name(), bots)


func _go(scene: String, config: MatchConfig) -> void:
	MatchConfig.pending = config
	if scene == MATCH:
		LoadingCover.change_scene(get_tree(), scene)
	else:
		get_tree().change_scene_to_file(scene)
