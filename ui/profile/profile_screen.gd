class_name ProfileScreen
extends Control
## The operator profile: a screen of its own (the menu leaves, this scene
## opens, Back returns), not a panel over the menu.
##
## Left: the chosen operator on a pedestal (drag to turn). Right: the service
## record - level, headline numbers, kill/death balance, accuracy meters and
## the figures. "Operator" swaps in the character editor; "Armory" goes back
## to the menu's loadout page.

const SCENE := "res://ui/profile/profile_screen.tscn"
const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const CLAN_TAG := "[ION]"
const RANKS: Array[String] = ["RECRUIT", "CADET", "STRIKER", "VANGUARD", "SENTINEL", "COMMANDER"]
const AMBER := Color(1.0, 0.72, 0.28)
const RED := Color("ff5a4f")

## Set by the Armory entry; the menu opens its loadout page once.
static var open_loadout := false

enum Tab { RECORD, OPERATOR }

var _customize := CustomizeView.new()
var _record: Control
var _stage: _Stage
var _nav := {}  ## Tab -> Button
var _values := {}  ## stat id -> Label
var _cards: Array[Control] = []
var _tab := Tab.RECORD
var _callsign: Label
var _hex_level: Label
var _name: Label
var _rank: Label
var _xp_bar: ProgressBar
var _xp_label: Label
var _next_label: Label
var _balance: _Balance
var _hs_meter: _Meter
var _acc_meter: _Meter
var _hs_value: Label
var _acc_value: Label
var _notes: Label
var _operator_name: Label
var _leaving := false


## The screen's own backdrop: dark gradient, fine diagonal lines, amber
## hazard bands low on the left and edge shading.
class _Backdrop extends Control:
	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var top := Color(0.032, 0.05, 0.078)
		var bottom := Color(0.008, 0.014, 0.026)
		draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, 0), r.end, Vector2(0, r.end.y)]),
				PackedColorArray([top, top, bottom, bottom]))
		# Cool light behind the stage.
		var glow := Color(UiStyle.ACCENT, 0.07)
		var c := Vector2(size.x * 0.27, size.y * 0.55)
		for i in 7:
			var rad := size.y * (0.18 + 0.1 * i)
			draw_circle(c, rad, Color(glow.r, glow.g, glow.b, 0.018))
		# Fine diagonal lines.
		var step := 46.0
		var x := -size.y
		while x < size.x:
			draw_line(Vector2(x, size.y), Vector2(x + size.y, 0), Color(1, 1, 1, 0.018), 1.0)
			x += step
		# Hazard bands, bottom left.
		var band := 34.0
		for i in 4:
			var x0 := i * band * 2.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(x0, size.y), Vector2(x0 + band, size.y),
				Vector2(x0 + band + 150.0, size.y - 150.0), Vector2(x0 + 150.0, size.y - 150.0)]),
				Color(AMBER, 0.075 - i * 0.015))
		# Edge shading.
		var dark := Color(0, 0, 0, 0.55)
		var none := Color(0, 0, 0, 0)
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(size.x * 0.12, 0), Vector2(size.x * 0.12, size.y), Vector2(0, size.y)]),
				PackedColorArray([dark, none, none, dark]))
		draw_polygon(PackedVector2Array([Vector2(size.x * 0.88, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(size.x * 0.88, size.y)]),
				PackedColorArray([none, dark, dark, none]))


## A thin accent rule that fades out to the right.
class _Rule extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(0, 3)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(0, size.y)]),
				PackedColorArray([UiStyle.ACCENT, Color(UiStyle.ACCENT, 0.0), Color(UiStyle.ACCENT, 0.0), UiStyle.ACCENT]))
		draw_rect(Rect2(0, 0, 96, size.y), UiStyle.ACCENT)


## Dotted line between a figure's name and its value.
class _Leader extends Control:
	func _init() -> void:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(24, 22)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y * 0.7
		draw_dashed_line(Vector2(0, y), Vector2(size.x, y), Color(UiStyle.TEXT_DIM, 0.35), 1.0, 3.0)


## A flat meter: a track and a filled part, `value` 0..1.
class _Meter extends Control:
	var value := 0.0:
		set(v):
			value = clampf(v, 0.0, 1.0)
			queue_redraw()
	var color := UiStyle.ACCENT

	func _init() -> void:
		custom_minimum_size = Vector2(0, 12)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var h := size.y
		draw_rect(Rect2(0, 0, size.x, h), Color(1, 1, 1, 0.07))
		var w := size.x * value
		if w > 0.0:
			draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(maxf(w - h, 0.0), h), Vector2(0, h)]),
					PackedColorArray([color]))
		draw_rect(Rect2(0, 0, size.x, h), Color(1, 1, 1, 0.12), false, 1.0)


## Kills against deaths as one bar split in two.
class _Balance extends Control:
	var kills := 0
	var deaths := 0

	func _init() -> void:
		custom_minimum_size = Vector2(0, 16)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_values(k: int, d: int) -> void:
		kills = k
		deaths = d
		queue_redraw()

	func _draw() -> void:
		var total := maxf(kills + deaths, 1)
		var split := size.x * float(kills) / total if kills + deaths > 0 else size.x * 0.5
		draw_rect(Rect2(0, 0, size.x, size.y), Color(1, 1, 1, 0.07))
		draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(maxf(split - 3.0, 0.0), 0), Vector2(maxf(split - 3.0 - size.y * 0.6, 0.0), size.y), Vector2(0, size.y)]),
				PackedColorArray([UiStyle.ACCENT]))
		var d0 := minf(split + 3.0, size.x)
		draw_polygon(PackedVector2Array([Vector2(d0, 0), Vector2(size.x, 0), Vector2(size.x, size.y), Vector2(minf(d0 - size.y * 0.6, size.x), size.y)]),
				PackedColorArray([RED]))


## The operator on a pedestal in a small 3D scene. Drag to turn; it also
## turns slowly by itself.
class _Stage extends SubViewportContainer:
	var viewport := SubViewport.new()
	var _world := Node3D.new()
	var _rig: CharacterRig
	var _idle := PlayerSimState.new()
	var _yaw := 0.5
	var _drag_until := 0.0

	func _init() -> void:
		stretch = true
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(0, 220)
		viewport.own_world_3d = true
		viewport.transparent_bg = true
		viewport.msaa_3d = Viewport.MSAA_2X
		add_child(viewport)
		viewport.add_child(_world)
		_build()

	func _build() -> void:
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_CLEAR_COLOR
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color(0.45, 0.52, 0.62)
		env.environment.ambient_light_energy = 0.8
		env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		_world.add_child(env)
		var key := DirectionalLight3D.new()
		key.rotation_degrees = Vector3(-35, 35, 0)
		key.light_energy = 1.25
		_world.add_child(key)
		var rim := OmniLight3D.new()
		rim.position = Vector3(-1.2, 1.9, -1.4)
		rim.light_color = UiStyle.ACCENT
		rim.light_energy = 2.8
		rim.omni_range = 4.0
		_world.add_child(rim)
		var camera := Camera3D.new()
		camera.fov = 32.0
		camera.transform = Transform3D.IDENTITY.looking_at(Vector3(0, -0.12, -3.9)).translated(Vector3(0, 1.1, 3.9))
		camera.current = true
		_world.add_child(camera)
		# Pedestal: a dark disc with a glowing ring.
		var disc := CylinderMesh.new()
		disc.top_radius = 0.72
		disc.bottom_radius = 0.8
		disc.height = 0.14
		disc.radial_segments = 48
		var disc_mat := StandardMaterial3D.new()
		disc_mat.albedo_color = Color(0.07, 0.09, 0.12)
		disc_mat.metallic = 0.8
		disc_mat.roughness = 0.45
		var base := MeshInstance3D.new()
		base.mesh = disc
		base.material_override = disc_mat
		base.position.y = -0.07
		_world.add_child(base)
		var torus := TorusMesh.new()
		torus.inner_radius = 0.66
		torus.outer_radius = 0.71
		torus.rings = 48
		torus.ring_segments = 6
		var ring_mat := StandardMaterial3D.new()
		ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring_mat.albedo_color = UiStyle.ACCENT
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = ring_mat
		ring.position.y = 0.004
		_world.add_child(ring)

	## Rebuilds the operator from the saved picks.
	func refresh() -> void:
		if _rig != null:
			_yaw = _rig.rotation.y
			_rig.queue_free()
		var color_pick := MatchConfig.profile_color()
		_rig = CharacterRig.create(CharacterRig.SELECTABLE[MatchConfig.profile_character()])
		if _rig is MeshyRig:
			(_rig as MeshyRig).full_detail = true
		_world.add_child(_rig)
		_rig.setup(PlayerVisual.PALETTE[color_pick] if color_pick > 0 else UiStyle.ACCENT)
		_rig.set_weapon(Loadouts.PRIMARIES[MatchConfig.profile_primary()].id)
		_rig.rotation.y = _yaw

	func release() -> void:
		if _rig != null:
			_rig.queue_free()
			_rig = null

	func _process(delta: float) -> void:
		if _rig == null:
			return
		if Time.get_ticks_msec() / 1000.0 > _drag_until:
			_rig.rotation.y += delta * 0.4
		_rig.animate(_idle, delta, 1.8)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT != 0 and _rig != null:
			_rig.rotation.y += (event as InputEventMouseMotion).relative.x * 0.012
			_drag_until = Time.get_ticks_msec() / 1000.0 + 2.5


func _ready() -> void:
	Settings.set_menu_mode(true)
	var music := AudioStreamPlayer.new()
	music.stream = load("res://audio/generated/menu_theme.wav")
	music.bus = "Music"
	music.volume_db = -14.0
	add_child(music)
	music.play()
	add_child(_Backdrop.new())
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 52)
	margin.add_theme_constant_override("margin_right", 52)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)
	root.add_child(_build_header())
	root.add_child(_Rule.new())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 30)
	root.add_child(body)
	body.add_child(_build_nav())
	var content := Control.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(content)
	_record = _build_record()
	_record.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(_record)
	_customize.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(_customize)
	var player := ServerSession.sanitize_name(Platform.get_user_arg("--name", MatchConfig.profile_name()))
	_customize.load_profile(player)
	_callsign.text = player
	_name.text = player
	_fill_stats()
	_show_tab(Tab.RECORD)
	_animate_in()


func _exit_tree() -> void:
	if _stage != null:
		_stage.release()


# --- Header and navigation ---

func _build_header() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var back := Button.new()
	back.icon = ProfileIcons.texture(&"back", 30, UiStyle.TEXT)
	back.add_theme_constant_override("icon_max_width", 30)
	back.custom_minimum_size = Vector2(60, 60)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_button(back, false)
	back.pressed.connect(_leave)
	row.add_child(back)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(titles)
	var title := UiStyle.label("PROFILE_FILE_TITLE", &"HeaderLabel")
	title.add_theme_font_size_override("font_size", 44)
	titles.add_child(title)
	var sub := UiStyle.label("PROFILE_SUBTITLE", &"DimLabel")
	sub.add_theme_color_override("font_color", AMBER)
	titles.add_child(sub)
	# The callsign as a name tag.
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override("panel", ChamferStyle.make(Color(0.04, 0.07, 0.11, 0.85), Color(UiStyle.ACCENT, 0.6), 10.0, 14.0))
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tag_row := HBoxContainer.new()
	tag_row.add_theme_constant_override("separation", 10)
	tag.add_child(tag_row)
	tag_row.add_child(ProfileIcons.rect(&"user", 22, UiStyle.ACCENT))
	_callsign = UiStyle.label("", &"HeaderLabel")
	_callsign.add_theme_font_size_override("font_size", 22)
	tag_row.add_child(_callsign)
	row.add_child(tag)
	return row


func _style_button(b: Button, active: bool) -> void:
	var normal := ChamferStyle.make(Color(0.04, 0.07, 0.11, 0.78), Color(0.2, 0.3, 0.4, 0.95), 10.0, 14.0)
	var lit := ChamferStyle.make(Color(0.07, 0.16, 0.22, 0.95), Color(UiStyle.ACCENT, 0.85), 10.0, 14.0)
	var on := ChamferStyle.make(Color(0.08, 0.22, 0.3, 0.98), UiStyle.ACCENT, 10.0, 14.0,
			Color(0, 0, 0, 0), Color(UiStyle.ACCENT, 0.5))
	b.add_theme_stylebox_override("normal", on if active else normal)
	b.add_theme_stylebox_override("hover", lit if not active else on)
	b.add_theme_stylebox_override("pressed", on)
	b.add_theme_stylebox_override("focus", lit)
	b.add_theme_color_override("font_color", UiStyle.TEXT if active else UiStyle.TEXT_DIM)
	b.add_theme_color_override("font_hover_color", UiStyle.TEXT)


func _build_nav() -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 250
	column.add_theme_constant_override("separation", 14)
	_add_nav(column, Tab.RECORD, &"home", "PROFILE_NAV_RECORD")
	_add_nav(column, Tab.OPERATOR, &"user", "PROFILE_NAV_OPERATOR")
	var armory := _nav_button(&"rifle", "PROFILE_NAV_ARMORY")
	armory.pressed.connect(func() -> void:
		open_loadout = true
		_leave())
	column.add_child(armory)
	return column


func _nav_button(icon_id: StringName, key: String) -> Button:
	var b := UiStyle.menu_button(key)
	b.icon = ProfileIcons.texture(icon_id, 26, UiStyle.ACCENT)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_constant_override("icon_max_width", 26)
	b.add_theme_constant_override("h_separation", 14)
	b.custom_minimum_size.y = 60
	_style_button(b, false)
	return b


func _add_nav(column: Control, tab: Tab, icon_id: StringName, key: String) -> void:
	var b := _nav_button(icon_id, key)
	b.pressed.connect(func() -> void: _show_tab(tab))
	column.add_child(b)
	_nav[tab] = b


func _show_tab(tab: Tab) -> void:
	if _tab == Tab.OPERATOR and tab != Tab.OPERATOR:
		_customize.save()
		_customize.release_focus_owner()
	_tab = tab
	_record.visible = tab == Tab.RECORD
	_customize.visible = tab == Tab.OPERATOR
	for t: Tab in _nav:
		_style_button(_nav[t], t == tab)
	if tab == Tab.RECORD:
		_stage.refresh()
		_update_operator_label()


# --- Record view ---

func _card(margin_h: float = 22.0, margin_v: float = 16.0) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", ChamferStyle.make(Color(0.04, 0.07, 0.11, 0.84), Color(0.17, 0.27, 0.36, 0.95), 12.0, margin_h))
	(card.get_theme_stylebox("panel") as StyleBox).content_margin_top = margin_v
	(card.get_theme_stylebox("panel") as StyleBox).content_margin_bottom = margin_v
	_cards.append(card)
	return card


func _build_record() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 26)
	# Left: the operator.
	var stage_card := PanelContainer.new()
	stage_card.add_theme_stylebox_override("panel", ChamferStyle.make(Color(0.03, 0.055, 0.085, 0.55), Color(0.17, 0.27, 0.36, 0.95), 14.0, 8.0))
	stage_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_card.size_flags_stretch_ratio = 0.85
	_cards.append(stage_card)
	row.add_child(stage_card)
	var stage_box := VBoxContainer.new()
	stage_box.add_theme_constant_override("separation", 4)
	stage_card.add_child(stage_box)
	_stage = _Stage.new()
	stage_box.add_child(_stage)
	_operator_name = UiStyle.label("", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_operator_name.add_theme_font_size_override("font_size", 34)
	stage_box.add_child(_operator_name)
	stage_box.add_child(UiStyle.label("PROFILE_SELECTED", &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER))
	# Right: the record.
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.5
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 14)
	scroll.add_child(column)
	column.add_child(_build_identity())
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 14)
	column.add_child(tiles)
	tiles.add_child(_tile(&"kills", &"crosshair", "PROFILE_KILLS"))
	tiles.add_child(_tile(&"kd", &"percent", "PROFILE_KD"))
	tiles.add_child(_tile(&"headshots", &"bullseye", "PROFILE_HEADSHOTS"))
	column.add_child(_build_meters())
	var lists := HBoxContainer.new()
	lists.add_theme_constant_override("separation", 14)
	column.add_child(lists)
	lists.add_child(_list([
		[&"deaths", &"heart", "PROFILE_DEATHS"],
		[&"playtime", &"clock", "PROFILE_PLAYTIME"],
		[&"assists", &"plus", "PROFILE_ASSISTS"],
		[&"matches", &"flag", "PROFILE_MATCHES"],
	]))
	lists.add_child(_list([
		[&"streak", &"flame", "PROFILE_BEST_STREAK"],
		[&"total_xp", &"star", "PROFILE_TOTAL_XP"],
		[&"shots", &"target", "PROFILE_SHOTS"],
		[&"hits", &"bullseye", "PROFILE_HITS"],
	]))
	_notes = UiStyle.label("", &"DimLabel")
	_notes.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(_notes)
	return row


## A hexagonal badge with `level_label` centred in it.
func _hex(px: int, level_label: Label) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	var icon := ProfileIcons.rect(&"hex", px, UiStyle.ACCENT)
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(icon)
	level_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", int(px * 0.42))
	holder.add_child(level_label)
	return holder


func _build_identity() -> Control:
	var card := _card(24, 18)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	card.add_child(row)
	_hex_level = UiStyle.label("1", &"HeaderLabel")
	row.add_child(_hex(96, _hex_level))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 6)
	row.add_child(info)
	_name = UiStyle.label("", &"HeaderLabel")
	_name.add_theme_font_size_override("font_size", 38)
	info.add_child(_name)
	_rank = UiStyle.label("", &"DimLabel")
	_rank.add_theme_color_override("font_color", AMBER)
	info.add_child(_rank)
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 14)
	info.add_child(xp_row)
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size.y = 10
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.show_percentage = false
	xp_row.add_child(_xp_bar)
	_xp_label = UiStyle.label("", &"HeaderLabel")
	_xp_label.add_theme_font_size_override("font_size", 20)
	xp_row.add_child(_xp_label)
	_next_label = UiStyle.label("", &"DimLabel")
	info.add_child(_next_label)
	return card


func _tile(id: StringName, icon_id: StringName, caption_key: String) -> Control:
	var card := _card(14, 18)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var icon := ProfileIcons.rect(icon_id, 34, UiStyle.ACCENT)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var value := UiStyle.label("0", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
	value.add_theme_font_size_override("font_size", 48)
	box.add_child(value)
	box.add_child(UiStyle.label(caption_key, &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER))
	_values[id] = value
	return card


func _build_meters() -> Control:
	var card := _card(24, 16)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var kills_label := UiStyle.label("PROFILE_KILLS", &"DimLabel")
	kills_label.add_theme_color_override("font_color", UiStyle.ACCENT)
	head.add_child(kills_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	var deaths_label := UiStyle.label("PROFILE_DEATHS", &"DimLabel")
	deaths_label.add_theme_color_override("font_color", RED)
	head.add_child(deaths_label)
	_balance = _Balance.new()
	box.add_child(_balance)
	var hs := _meter_row("PROFILE_HS_RATE")
	_hs_meter = hs[0]
	_hs_value = hs[1]
	box.add_child(hs[2])
	var acc := _meter_row("PROFILE_ACCURACY")
	_acc_meter = acc[0]
	_acc_value = acc[1]
	_acc_meter.color = AMBER
	box.add_child(acc[2])
	return card


func _meter_row(key: String) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var caption := UiStyle.label(key, &"DimLabel")
	caption.custom_minimum_size.x = 170
	row.add_child(caption)
	var meter := _Meter.new()
	row.add_child(meter)
	var value := UiStyle.label("0%", &"HeaderLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	value.add_theme_font_size_override("font_size", 22)
	value.custom_minimum_size.x = 70
	row.add_child(value)
	return [meter, value, row]


func _list(rows: Array) -> Control:
	var card := _card(20, 14)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	for entry: Array in rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(ProfileIcons.rect(entry[1], 24, UiStyle.ACCENT))
		row.add_child(UiStyle.label(entry[2], &"DimLabel"))
		row.add_child(_Leader.new())
		var value := UiStyle.label("0", &"HeaderLabel", HORIZONTAL_ALIGNMENT_RIGHT)
		value.add_theme_font_size_override("font_size", 22)
		row.add_child(value)
		_values[entry[0]] = value
		box.add_child(row)
	return card


static func _thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += ","
		out += s[i]
	return ("-" if n < 0 else "") + out


func _update_operator_label() -> void:
	_operator_name.text = tr(CharacterRig.SELECTABLE_KEYS[MatchConfig.profile_character()]).to_upper()


func _fill_stats() -> void:
	var d := Profile.data
	var s := d.stats()
	var lv := ProfileData.level_for(d.xp())
	_hex_level.text = str(lv.level)
	@warning_ignore("integer_division")
	_rank.text = "%s  %s" % [CLAN_TAG, RANKS[clampi((lv.level - 1) / 3, 0, RANKS.size() - 1)]]
	_xp_bar.max_value = lv.needed
	_xp_bar.value = lv.into
	_xp_label.text = "%d / %d XP" % [lv.into, lv.needed]
	_next_label.text = tr("PROFILE_TO_LEVEL") % [lv.level + 1, lv.needed - lv.into]
	var kills: int = s.vs_players.kills + s.vs_bots.kills
	var deaths: int = s.vs_players.deaths + s.vs_bots.deaths
	var assists: int = s.vs_players.assists + s.vs_bots.assists
	var minutes := floori(s.seconds_played / 60.0)
	_set_stat_value(&"kills", str(kills))
	_set_stat_value(&"kd", "%.2f" % (float(kills) / maxf(deaths, 1)))
	_set_stat_value(&"headshots", str(s.headshot_kills))
	_set_stat_value(&"deaths", str(deaths))
	_set_stat_value(&"playtime", ("%dh %dm" % [floori(minutes / 60.0), minutes % 60]) if minutes >= 60 else "%dm" % minutes)
	_set_stat_value(&"assists", str(assists))
	_set_stat_value(&"matches", str(s.matches))
	_set_stat_value(&"streak", str(s.best_streak))
	_set_stat_value(&"total_xp", _thousands(d.xp()))
	_set_stat_value(&"shots", _thousands(s.shots))
	_set_stat_value(&"hits", _thousands(s.hits))
	_balance.set_values(kills, deaths)
	var hs_rate := float(s.headshot_kills) / maxf(kills, 1)
	var accuracy := float(s.hits) / maxf(s.shots, 1)
	_hs_meter.value = hs_rate
	_hs_value.text = "%d%%" % roundi(100.0 * hs_rate)
	_acc_meter.value = accuracy
	_acc_value.text = "%d%%" % roundi(100.0 * accuracy)
	var notes := PackedStringArray()
	if d.data.unconfirmed_results > 0:
		notes.append(tr("PROFILE_UNCONFIRMED") % d.data.unconfirmed_results)
	if Profile.read_only:
		notes.append(tr("PROFILE_READ_ONLY"))
	_notes.text = "\n".join(notes)
	_notes.visible = not notes.is_empty()


func _set_stat_value(id: StringName, text: String) -> void:
	(_values[id] as Label).text = text


# --- Entering and leaving ---

func _animate_in() -> void:
	modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.22)
	for i in _cards.size():
		var card := _cards[i]
		card.modulate.a = 0.0
		tween.tween_property(card, "modulate:a", 1.0, 0.3).set_delay(0.06 * i)


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	_customize.save()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.16)
	await tween.finished
	get_tree().change_scene_to_file(MAIN_MENU)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()
