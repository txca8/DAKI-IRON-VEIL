class_name AccountPanel
extends Control
## Main-menu account overlay for Supabase Auth and the player's cloud snapshot.
## Credentials and session tokens are never written by this UI.

signal closed

var _email_label: Label
var _password_label: Label
var _display_name_label: Label
var _email := LineEdit.new()
var _password := LineEdit.new()
var _display_name := LineEdit.new()
var _status := Label.new()
var _snapshot := VBoxContainer.new()
var _mode_button := Button.new()
var _submit_button := Button.new()
var _save_name_button := Button.new()
var _sign_out_button := Button.new()
var _busy: bool = false
var _creating_account: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var parts := UiStyle.menu_overlay(520.0)
	var root: Control = parts[0]
	var column: VBoxContainer = parts[1]
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	var title := UiStyle.label("ACCOUNT_TITLE", &"HeaderLabel")
	title.add_theme_font_size_override("font_size", 34)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := UiStyle.menu_button("ACCOUNT_CLOSE")
	close_button.custom_minimum_size = Vector2(104, 48)
	close_button.pressed.connect(close)
	header.add_child(close_button)

	column.add_child(UiStyle.label("ACCOUNT_SUBTITLE", &"DimLabel"))

	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 8)
	column.add_child(form)

	_email_label = UiStyle.label("ACCOUNT_EMAIL", &"DimLabel")
	form.add_child(_email_label)
	_email.placeholder_text = tr("ACCOUNT_EMAIL_PLACEHOLDER")
	_email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	_email.text_submitted.connect(func(_value: String) -> void:
		if _creating_account:
			_display_name.grab_focus()
		else:
			_password.grab_focus())
	form.add_child(_email)

	_display_name_label = UiStyle.label("ACCOUNT_DISPLAY_NAME", &"DimLabel")
	form.add_child(_display_name_label)
	_display_name.max_length = 24
	_display_name.placeholder_text = tr("ACCOUNT_NAME_PLACEHOLDER")
	_display_name.text_submitted.connect(func(_value: String) -> void:
		if CloudAccount.has_session():
			await _save_display_name()
		else:
			_password.grab_focus())
	form.add_child(_display_name)

	_password_label = UiStyle.label("ACCOUNT_PASSWORD", &"DimLabel")
	form.add_child(_password_label)
	_password.secret = true
	_password.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	_password.placeholder_text = "••••••••"
	_password.text_submitted.connect(func(_value: String) -> void:
		await _submit())
	form.add_child(_password)

	_submit_button = UiStyle.menu_button("ACCOUNT_SIGN_IN", &"PrimaryButton")
	_submit_button.pressed.connect(_submit)
	form.add_child(_submit_button)

	_mode_button = UiStyle.menu_button("ACCOUNT_SWITCH_TO_SIGNUP", &"GhostButton")
	_mode_button.pressed.connect(_toggle_mode)
	form.add_child(_mode_button)

	_save_name_button = UiStyle.menu_button("ACCOUNT_SAVE_NAME")
	_save_name_button.pressed.connect(_save_display_name)
	form.add_child(_save_name_button)

	_sign_out_button = UiStyle.menu_button("ACCOUNT_SIGN_OUT")
	_sign_out_button.pressed.connect(_sign_out)
	form.add_child(_sign_out_button)

	var separator := HSeparator.new()
	column.add_child(separator)
	_status = UiStyle.label("", &"DimLabel")
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 42
	column.add_child(_status)

	_snapshot.add_theme_constant_override("separation", 5)
	_snapshot.visible = false
	column.add_child(_snapshot)
	visible = false


func open() -> void:
	visible = true
	_refresh_form()
	if not CloudAccount.is_configured():
		_set_status("ACCOUNT_NOT_CONFIGURED")
		return
	if CloudAccount.has_session():
		_set_status("ACCOUNT_LOADING")
		await _load_snapshot()
	else:
		_set_status("ACCOUNT_SIGNED_OUT")
		_email.grab_focus()


func close() -> void:
	_password.clear()
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _toggle_mode() -> void:
	if _busy or CloudAccount.has_session():
		return
	_creating_account = not _creating_account
	_password.clear()
	_refresh_form()
	_set_status("ACCOUNT_SIGNUP_HINT" if _creating_account else "ACCOUNT_SIGNIN_HINT")
	if _creating_account:
		_display_name.grab_focus()
	else:
		_email.grab_focus()



func _refresh_form() -> void:
	var signed_in := CloudAccount.has_session()
	_email.visible = not signed_in
	_email_label.visible = not signed_in
	_password.visible = not signed_in
	_password_label.visible = not signed_in
	_display_name.visible = signed_in or _creating_account
	_display_name_label.visible = _display_name.visible
	_submit_button.visible = not signed_in
	_mode_button.visible = not signed_in
	_save_name_button.visible = signed_in
	_sign_out_button.visible = signed_in
	_submit_button.text = tr("ACCOUNT_CREATE") if _creating_account else tr("ACCOUNT_SIGN_IN")
	_mode_button.text = tr("ACCOUNT_SWITCH_TO_SIGNIN") if _creating_account else tr("ACCOUNT_SWITCH_TO_SIGNUP")
	if not CloudAccount.is_configured():
		_email.editable = false
		_password.editable = false
		_display_name.editable = false
		_submit_button.disabled = true
		_mode_button.disabled = true
	else:
		_email.editable = not signed_in and not _busy
		_password.editable = not signed_in and not _busy
		_display_name.editable = not _busy
		_submit_button.disabled = _busy
		_mode_button.disabled = _busy
	_save_name_button.disabled = _busy
	_sign_out_button.disabled = _busy


func _submit() -> void:
	if _busy or CloudAccount.has_session():
		return
	var email := _email.text.strip_edges()
	var password := _password.text
	var result: Dictionary
	_set_busy(true)
	if _creating_account:
		result = await CloudAccount.sign_up(email, password, _display_name.text.strip_edges())
	else:
		result = await CloudAccount.sign_in(email, password)
	_set_busy(false)
	_password.clear()
	if not bool(result.get("ok", false)):
		_set_status_text(tr("ACCOUNT_ERROR") % str(result.get("error", "Unknown account error.")))
		return
	if _creating_account and bool(result.get("confirmation_required", false)):
		_creating_account = false
		_refresh_form()
		_set_status("ACCOUNT_CONFIRM_EMAIL")
		_email.grab_focus()
		return
	if CloudAccount.has_session():
		_refresh_form()
		await _load_snapshot()
	else:
		_set_status("ACCOUNT_SIGNED_OUT")


func _load_snapshot() -> void:
	if not CloudAccount.has_session():
		_refresh_form()
		return
	_snapshot.visible = false
	_set_busy(true)
	var result: Dictionary = await CloudAccount.get_player_snapshot()
	_set_busy(false)
	_snapshot.visible = bool(result.get("ok", false))
	if not bool(result.get("ok", false)):
		_set_status_text(tr("ACCOUNT_ERROR") % str(result.get("error", "Cloud profile could not be loaded.")))
		_refresh_form()
		return

	var profile: Dictionary = result.get("profile", {})
	var progression: Dictionary = result.get("progression", {})
	var wallet: Dictionary = result.get("wallet", {})
	_display_name.text = str(profile.get("display_name", ""))
	_clear_snapshot()
	_add_snapshot_line("ACCOUNT_PROFILE", str(profile.get("display_name", "Operator")))
	_add_snapshot_line("ACCOUNT_LEVEL_XP", "%s · %s XP" % [
		str(progression.get("player_level", 1)),
		str(progression.get("total_xp", 0)),
	])
	_add_snapshot_line("ACCOUNT_RATING", str(progression.get("ranked_rating", 0)))
	_add_snapshot_line("ACCOUNT_SOFT_CURRENCY", str(wallet.get("soft_currency", 0)))
	_add_snapshot_line("ACCOUNT_PREMIUM_CURRENCY", str(wallet.get("premium_currency", 0)))
	var inventory: Variant = result.get("inventory", [])
	_add_snapshot_line("ACCOUNT_INVENTORY_COUNT", str(inventory.size() if inventory is Array else 0))
	_set_status("ACCOUNT_SIGNED_IN")
	_refresh_form()


func _add_snapshot_line(key: String, value: String) -> void:
	var line := HBoxContainer.new()
	line.add_child(UiStyle.label(key, &"DimLabel"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(spacer)
	var content := UiStyle.label(value, &"HeaderLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	content.add_theme_font_size_override("font_size", 20)
	line.add_child(content)
	_snapshot.add_child(line)


func _clear_snapshot() -> void:
	for child in _snapshot.get_children():
		child.queue_free()


func _save_display_name() -> void:
	if _busy or not CloudAccount.has_session():
		return
	_set_busy(true)
	var result: Dictionary = await CloudAccount.update_display_name(_display_name.text.strip_edges())
	_set_busy(false)
	if not bool(result.get("ok", false)):
		_set_status_text(tr("ACCOUNT_ERROR") % str(result.get("error", "Display name update failed.")))
		return
	var profile: Dictionary = result.get("profile", {})
	_display_name.text = str(profile.get("display_name", _display_name.text.strip_edges()))
	_set_status("ACCOUNT_NAME_SAVED")
	await _load_snapshot()


func _sign_out() -> void:
	if _busy:
		return
	_set_busy(true)
	var result: Dictionary = await CloudAccount.sign_out()
	_set_busy(false)
	_creating_account = false
	_display_name.clear()
	_clear_snapshot()
	_snapshot.visible = false
	_refresh_form()
	if bool(result.get("ok", false)):
		_set_status("ACCOUNT_SIGNED_OUT")
	else:
		_set_status_text(tr("ACCOUNT_SIGNED_OUT") + " " + str(result.get("error", "")))
	_email.grab_focus()


func _set_busy(value: bool) -> void:
	_busy = value
	_refresh_form()
	if value:
		_set_status("ACCOUNT_LOADING")


func _set_status(key: String) -> void:
	_set_status_text(tr(key))


func _set_status_text(value: String) -> void:
	_status.text = value
