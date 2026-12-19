class_name ProfilePanel
extends Control
## Profile screen (PLAN §3.13): a left menu (Overview, Character, Guns) and,
## beside it, either the overview (level card, three headline numbers and two
## lists of figures) or the character editor (CustomizeView). Icons are
## vector (ProfileIcons). Back saves the callsign. Full-screen overlay in the
## menu's style.

signal closed
## The Guns entry: the menu closes this screen and opens the loadout page.
signal guns_requested

enum Tab { CUSTOMIZE, STATS }

const CLAN_TAG := "[ION]"
const RANKS: Array[String] = ["RECRUIT", "CADET", "STRIKER", "VANGUARD", "SENTINEL", "COMMANDER"]

var customize := CustomizeView.new()
var _overview := ScrollContainer.new()
var _nav := {}  ## Tab -> Button
var _values := {}  ## stat id -> Label
var _name: Label
var _rank: Label
var _badge_level: Label
var _hex_level: Label
var _xp_bar: ProgressBar
var _xp_label: Label
var _notes: Label
var _back: Button


## Dotted line between a figure's name and its value.
class _Leader extends Control:
	func _init() -> void:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(24, 20)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y * 0.66
		draw_dashed_line(Vector2(0, y), Vector2(size.x, y), Color(UiStyle.TEXT_DIM, 0.4), 1.0, 3.0)


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(UiStyle.BG, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 22)
	margin.add_child(root)
	root.add_child(_build_header())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 28)
	root.add_child(body)
	body.add_child(_build_nav())
	var content := Control.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(content)
	_overview.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overview.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(_overview)
	_overview.add_child(_build_overview())
	customize.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.add_child(customize)
	visible = false


func _build_header() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_back = Button.new()
	_back.icon = ProfileIcons.texture(&"back", 28, UiStyle.TEXT)
	_back.expand_icon = true
	_back.custom_minimum_size = Vector2(54, 54)
	_back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back.add_theme_constant_override("icon_max_width", 28)
	_back.pressed.connect(close)
	row.add_child(_back)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	row.add_child(titles)
	var title := UiStyle.label("MENU_PROFILE", &"HeaderLabel")
	title.add_theme_font_size_override("font_size", 40)
	titles.add_child(title)
	titles.add_child(UiStyle.label("PROFILE_SUBTITLE", &"DimLabel"))
	return row


func _build_nav() -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 236
	column.add_theme_constant_override("separation", 12)
	_add_nav(column, Tab.STATS, &"home", "PROFILE_NAV_OVERVIEW")
	_add_nav(column, Tab.CUSTOMIZE, &"user", "PROFILE_NAV_CHARACTER")
	var guns := _nav_button(&"rifle", "PROFILE_NAV_GUNS")
	guns.pressed.connect(func() -> void:
		close()
		guns_requested.emit())
	column.add_child(guns)
	return column


func _nav_button(icon_id: StringName, key: String) -> Button:
	var b := UiStyle.menu_button(key)
	b.icon = ProfileIcons.texture(icon_id, 26, UiStyle.ACCENT)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_constant_override("icon_max_width", 26)
	b.add_theme_constant_override("h_separation", 14)
	b.custom_minimum_size.y = 56
	return b


func _add_nav(column: Control, tab: Tab, icon_id: StringName, key: String) -> void:
	var b := _nav_button(icon_id, key)
	b.pressed.connect(func() -> void: _show_tab(tab))
	column.add_child(b)
	_nav[tab] = b


func _card(margin_h: float = 20.0, margin_v: float = 16.0) -> PanelContainer:
	var card := PanelContainer.new()
	var style := UiStyle.box(Color(0.045, 0.075, 0.115, 0.88), Color(UiStyle.ACCENT, 0.3), 1, 0.0, margin_h, margin_v)
	style.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", style)
	return card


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


func _build_overview() -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 16)

	# Level card.
	var card := _card(24, 18)
	column.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	card.add_child(row)
	_badge_level = UiStyle.label("1", &"HeaderLabel")
	row.add_child(_hex(92, _badge_level))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 6)
	row.add_child(info)
	_name = UiStyle.label("", &"HeaderLabel")
	_name.add_theme_font_size_override("font_size", 36)
	info.add_child(_name)
	_rank = UiStyle.label("", &"DimLabel")
	_rank.add_theme_color_override("font_color", UiStyle.ACCENT)
	info.add_child(_rank)
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 14)
	info.add_child(xp_row)
	xp_row.add_child(UiStyle.label("PROFILE_XP_PROGRESS", &"DimLabel"))
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size.y = 8
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.show_percentage = false
	xp_row.add_child(_xp_bar)
	_xp_label = UiStyle.label("", &"DimLabel")
	xp_row.add_child(_xp_label)
	var level_box := VBoxContainer.new()
	level_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	level_box.add_theme_constant_override("separation", 0)
	_hex_level = UiStyle.label("1", &"HeaderLabel")
	level_box.add_child(_hex(72, _hex_level))
	var lvl_caption := UiStyle.label("PROFILE_LEVEL", &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER)
	level_box.add_child(lvl_caption)
	row.add_child(level_box)

	# Three headline numbers.
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 16)
	column.add_child(tiles)
	tiles.add_child(_tile(&"kills", &"crosshair", "PROFILE_KILLS"))
	tiles.add_child(_tile(&"kd", &"percent", "PROFILE_KD"))
	tiles.add_child(_tile(&"headshots", &"bullseye", "PROFILE_HEADSHOTS"))

	# Two lists of figures.
	var lists := HBoxContainer.new()
	lists.add_theme_constant_override("separation", 16)
	column.add_child(lists)
	lists.add_child(_list([
		[&"deaths", &"heart", "PROFILE_DEATHS"],
		[&"playtime", &"clock", "PROFILE_PLAYTIME"],
		[&"hs_rate", &"target", "PROFILE_HS_RATE"],
		[&"assists", &"plus", "PROFILE_ASSISTS"],
	]))
	lists.add_child(_list([
		[&"matches", &"flag", "PROFILE_MATCHES"],
		[&"streak", &"flame", "PROFILE_BEST_STREAK"],
		[&"total_xp", &"star", "PROFILE_TOTAL_XP"],
		[&"accuracy", &"bullseye", "PROFILE_ACCURACY"],
	]))

	_notes = UiStyle.label("", &"DimLabel")
	_notes.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(_notes)
	return column


func _tile(id: StringName, icon_id: StringName, caption_key: String) -> Control:
	var card := _card(16, 18)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var icon := ProfileIcons.rect(icon_id, 34, UiStyle.ACCENT)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var value := UiStyle.label("0", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
	value.add_theme_font_size_override("font_size", 44)
	box.add_child(value)
	box.add_child(UiStyle.label(caption_key, &"DimLabel", HORIZONTAL_ALIGNMENT_CENTER))
	_values[id] = value
	return card


func _list(rows: Array) -> Control:
	var card := _card(20, 14)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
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


func _show_tab(tab: Tab) -> void:
	_overview.visible = tab == Tab.STATS
	customize.visible = tab == Tab.CUSTOMIZE
	for t: Tab in _nav:
		(_nav[t] as Button).theme_type_variation = &"PrimaryButton" if t == tab else &""
		(_nav[t] as Button).custom_minimum_size.y = 56


static func _thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += ","
		out += s[i]
	return ("-" if n < 0 else "") + out


## `player_name`: the callsign in the menu's name field.
func open(player_name: String, tab: Tab = Tab.STATS) -> void:
	customize.load_profile(player_name)
	var d := Profile.data
	var s := d.stats()
	var lv := ProfileData.level_for(d.xp())
	_name.text = player_name
	_badge_level.text = str(lv.level)
	_hex_level.text = str(lv.level)
	_rank.text = "%s  %s" % [CLAN_TAG, RANKS[clampi((lv.level - 1) / 3, 0, RANKS.size() - 1)]]
	_xp_bar.max_value = lv.needed
	_xp_bar.value = lv.into
	_xp_label.text = "%d / %d XP" % [lv.into, lv.needed]
	var kills: int = s.vs_players.kills + s.vs_bots.kills
	var deaths: int = s.vs_players.deaths + s.vs_bots.deaths
	var assists: int = s.vs_players.assists + s.vs_bots.assists
	var minutes := floori(s.seconds_played / 60.0)
	(_values[&"kills"] as Label).text = str(kills)
	(_values[&"kd"] as Label).text = "%.2f" % (float(kills) / maxf(deaths, 1))
	(_values[&"headshots"] as Label).text = str(s.headshot_kills)
	(_values[&"deaths"] as Label).text = str(deaths)
	(_values[&"playtime"] as Label).text = "%dh %dm" % [floori(minutes / 60.0), minutes % 60] if minutes >= 60 else "%dm" % minutes
	(_values[&"hs_rate"] as Label).text = "%d%%" % roundi(100.0 * s.headshot_kills / maxf(kills, 1))
	(_values[&"assists"] as Label).text = str(assists)
	(_values[&"matches"] as Label).text = str(s.matches)
	(_values[&"streak"] as Label).text = str(s.best_streak)
	(_values[&"total_xp"] as Label).text = _thousands(d.xp())
	(_values[&"accuracy"] as Label).text = "%d%%" % roundi(100.0 * s.hits / maxf(s.shots, 1))
	var notes := PackedStringArray()
	if d.data.unconfirmed_results > 0:
		notes.append(tr("PROFILE_UNCONFIRMED") % d.data.unconfirmed_results)
	if Profile.read_only:
		notes.append(tr("PROFILE_READ_ONLY"))
	_notes.text = "\n".join(notes)
	_notes.visible = not notes.is_empty()
	_show_tab(tab)
	visible = true
	(_nav[tab] as Button).grab_focus()


func close() -> void:
	customize.save()
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
