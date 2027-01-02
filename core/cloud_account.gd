extends Node
## Supabase Auth and player-data client.
## Access and refresh tokens remain memory-only until secure platform storage is approved.

signal session_changed(user_id: String, signed_in: bool)

const CREDENTIALS_PATH := "res://supabase_credentials.cfg"
const REQUEST_TIMEOUT_SECONDS := 12.0
const RESPONSE_BODY_LIMIT := 262144
const REFRESH_EARLY_SECONDS := 60

var _supabase_url: String = ""
var _publishable_key: String = ""
var _configuration_error: String = "Supabase credentials are not configured."
var _access_token: String = ""
var _refresh_token: String = ""
var _user_id: String = ""
var _expires_at_unix: int = 0
var _refresh_in_progress: bool = false
var _last_refresh_result: Dictionary = {}


func _ready() -> void:
	var config := ConfigFile.new()
	var config_error := config.load(CREDENTIALS_PATH)
	if config_error != OK:
		_configuration_error = "Missing %s." % CREDENTIALS_PATH
		return

	_supabase_url = str(config.get_value("supabase", "url", "")).trim_suffix("/")
	_publishable_key = str(config.get_value("supabase", "publishable_key", "")).strip_edges()
	if not _supabase_url.begins_with("https://") or not _publishable_key.begins_with("sb_publishable_"):
		_configuration_error = "Supabase URL or publishable key is invalid."
		return
	_configuration_error = ""


func is_configured() -> bool:
	return _configuration_error.is_empty()


func configuration_error() -> String:
	return _configuration_error


func has_session() -> bool:
	return not _access_token.is_empty() and not _refresh_token.is_empty() and not _user_id.is_empty()


func current_user_id() -> String:
	return _user_id


func access_token_expires_at() -> int:
	return _expires_at_unix


static func is_valid_display_name(display_name: String) -> bool:
	var normalized := display_name.strip_edges()
	return normalized.length() >= 2 and normalized.length() <= 24


static func is_valid_email(email: String) -> bool:
	var normalized := email.strip_edges()
	if normalized.is_empty() or normalized.contains(" "):
		return false
	var separator := normalized.find("@")
	return separator > 0 and separator == normalized.rfind("@") and separator < normalized.length() - 1


## Creates an account. Email confirmation may be required by the project's Auth settings.
func sign_up(email: String, password: String, display_name: String) -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": _configuration_error, "status": 0}
	if not is_valid_email(email):
		return {"ok": false, "error": "Enter a valid email address.", "status": 0}
	if password.is_empty():
		return {"ok": false, "error": "Password cannot be empty.", "status": 0}
	if not is_valid_display_name(display_name):
		return {"ok": false, "error": "Display name must contain 2–24 characters.", "status": 0}
	if has_session():
		return {"ok": false, "error": "Sign out before creating another account.", "status": 0}

	var result: Dictionary = await _request_json(
		"auth/v1/signup",
		HTTPClient.METHOD_POST,
		{
			"email": email.strip_edges(),
			"password": password,
			"data": {"display_name": display_name.strip_edges()},
		}
	)
	if not result.ok:
		return result

	var response_data: Variant = result.data
	if not response_data is Dictionary:
		return {"ok": false, "error": "Auth returned an invalid signup response.", "status": result.status}
	var session_created := false
	if response_data.has("access_token"):
		if not _apply_session(response_data):
			return {"ok": false, "error": "Auth returned an incomplete session.", "status": result.status}
		session_created = true

	var user_data: Variant = response_data.get("user", response_data)
	if not user_data is Dictionary:
		return {"ok": false, "error": "Auth returned an invalid user record.", "status": result.status}
	var created_user_id := str(user_data.get("id", _user_id))
	if created_user_id.is_empty():
		return {"ok": false, "error": "Auth did not return a user ID.", "status": result.status}
	return {
		"ok": true,
		"confirmation_required": not session_created,
		"user_id": created_user_id,
		"status": result.status,
	}


## Signs in with email and password. Passwords are never saved or logged.
func sign_in(email: String, password: String) -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": _configuration_error, "status": 0}
	if not is_valid_email(email) or password.is_empty():
		return {"ok": false, "error": "Email or password is invalid.", "status": 0}

	var result: Dictionary = await _request_json(
		"auth/v1/token?grant_type=password",
		HTTPClient.METHOD_POST,
		{"email": email.strip_edges(), "password": password}
	)
	if not result.ok:
		return result
	if not result.data is Dictionary or not _apply_session(result.data):
		return {"ok": false, "error": "Auth returned an incomplete session.", "status": result.status}
	return {"ok": true, "user_id": _user_id, "status": result.status}


## Refreshes the rotating refresh-token pair. A transient network failure keeps the current pair.
func refresh_session() -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": _configuration_error, "status": 0}
	if _refresh_token.is_empty():
		return {"ok": false, "error": "No refresh token is available.", "status": 0}

	if _refresh_in_progress:
		while _refresh_in_progress:
			await get_tree().process_frame
		return _last_refresh_result.duplicate(true)

	_refresh_in_progress = true
	var result: Dictionary = await _request_json(
		"auth/v1/token?grant_type=refresh_token",
		HTTPClient.METHOD_POST,
		{"refresh_token": _refresh_token}
	)
	if result.ok:
		if not result.data is Dictionary or not _apply_session(result.data):
			result = {"ok": false, "error": "Auth returned an incomplete refreshed session.", "status": result.status}
			_clear_session()
	elif result.status == 400 or result.status == 401:
		_clear_session()
	_refresh_in_progress = false
	if result.ok:
		result["user_id"] = _user_id
	_last_refresh_result = result.duplicate(true)
	return result


## Local-scope logout preserves sessions on the player's other devices.
## The local session is cleared even if the network request fails.
func sign_out() -> Dictionary:
	while _refresh_in_progress:
		await get_tree().process_frame
	var result := {"ok": true, "status": 204}
	if has_session():
		result = await _request_json(
			"auth/v1/logout?scope=local",
			HTTPClient.METHOD_POST,
			{},
			_access_token
		)
	_clear_session()
	return result


## Reads the authenticated player's own cloud-owned data. RLS remains the authority.
func get_player_snapshot() -> Dictionary:
	if not await _ensure_session():
		return {"ok": false, "error": "Sign in is required.", "status": 401}

	var user_filter := "&user_id=eq.%s" % _user_id
	var profile_task: Variant = _authorized_request(
		"rest/v1/player_profiles?select=user_id,display_name,avatar_key,created_at,updated_at" + user_filter,
		HTTPClient.METHOD_GET
	)
	var progression_task: Variant = _authorized_request(
		"rest/v1/player_progression?select=total_xp,player_level,ranked_rating,matches_played,wins,kills,deaths,updated_at" + user_filter,
		HTTPClient.METHOD_GET
	)
	var wallet_task: Variant = _authorized_request(
		"rest/v1/player_wallets?select=soft_currency,premium_currency,updated_at" + user_filter,
		HTTPClient.METHOD_GET
	)
	var inventory_task: Variant = _authorized_request(
		"rest/v1/player_inventory?select=item_id,quantity,acquired_at,updated_at" + user_filter + "&order=acquired_at.desc",
		HTTPClient.METHOD_GET
	)
	var matches_task: Variant = _authorized_request(
		"rest/v1/match_results?select=match_id,game_mode,map_id,placement,kills,deaths,xp_awarded,rating_delta,played_at" + user_filter + "&order=played_at.desc&limit=20",
		HTTPClient.METHOD_GET
	)
	var ledger_task: Variant = _authorized_request(
		"rest/v1/wallet_ledger?select=currency,amount,reason_code,created_at" + user_filter + "&order=created_at.desc&limit=50",
		HTTPClient.METHOD_GET
	)

	var profile_result: Dictionary = await profile_task
	var progression_result: Dictionary = await progression_task
	var wallet_result: Dictionary = await wallet_task
	var inventory_result: Dictionary = await inventory_task
	var matches_result: Dictionary = await matches_task
	var ledger_result: Dictionary = await ledger_task

	for result: Dictionary in [
		profile_result,
		progression_result,
		wallet_result,
		inventory_result,
		matches_result,
		ledger_result,
	]:
		if not result.ok:
			return result

	var profile_rows: Variant = profile_result.data
	var progression_rows: Variant = progression_result.data
	var wallet_rows: Variant = wallet_result.data
	if not profile_rows is Array or profile_rows.is_empty():
		return {"ok": false, "error": "Cloud player profile is missing.", "status": 404}
	if not progression_rows is Array or progression_rows.is_empty():
		return {"ok": false, "error": "Cloud progression record is missing.", "status": 404}
	if not wallet_rows is Array or wallet_rows.is_empty():
		return {"ok": false, "error": "Cloud wallet record is missing.", "status": 404}

	return {
		"ok": true,
		"profile": profile_rows[0],
		"progression": progression_rows[0],
		"wallet": wallet_rows[0],
		"inventory": inventory_result.data,
		"match_results": matches_result.data,
		"wallet_ledger": ledger_result.data,
	}


## Updates only the profile field explicitly granted to authenticated clients.
func update_display_name(display_name: String) -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": _configuration_error, "status": 0}
	if not is_valid_display_name(display_name):
		return {"ok": false, "error": "Display name must contain 2–24 characters.", "status": 0}
	if not await _ensure_session():
		return {"ok": false, "error": "Sign in is required.", "status": 401}

	var user_filter := "?user_id=eq.%s" % _user_id
	var result: Dictionary = await _authorized_request(
		"rest/v1/player_profiles" + user_filter,
		HTTPClient.METHOD_PATCH,
		{"display_name": display_name.strip_edges()},
		PackedStringArray(["Prefer: return=representation"])
	)
	if not result.ok:
		return result
	var rows: Variant = result.data
	if not rows is Array or rows.is_empty():
		return {"ok": false, "error": "Profile update returned no row.", "status": result.status}
	return {"ok": true, "profile": rows[0], "status": result.status}


func _ensure_session() -> bool:
	if not has_session():
		return false
	var now := int(Time.get_unix_time_from_system())
	if _expires_at_unix > now + REFRESH_EARLY_SECONDS:
		return true
	var refreshed: Dictionary = await refresh_session()
	return refreshed.ok


func _authorized_request(
	endpoint: String,
	method: int,
	payload: Dictionary = {},
	extra_headers: PackedStringArray = PackedStringArray()
) -> Dictionary:
	if not await _ensure_session():
		return {"ok": false, "error": "Sign in is required.", "status": 401}

	var result: Dictionary = await _request_json(endpoint, method, payload, _access_token, extra_headers)
	if result.status != 401:
		return result

	var refreshed: Dictionary = await refresh_session()
	if not refreshed.ok:
		return refreshed
	return await _request_json(endpoint, method, payload, _access_token, extra_headers)


func _request_json(
	endpoint: String,
	method: int,
	payload: Dictionary = {},
	bearer_token: String = "",
	extra_headers: PackedStringArray = PackedStringArray()
) -> Dictionary:
	if not is_configured():
		return {"ok": false, "error": _configuration_error, "status": 0}

	var request_node := HTTPRequest.new()
	request_node.timeout = REQUEST_TIMEOUT_SECONDS
	request_node.body_size_limit = RESPONSE_BODY_LIMIT
	add_child(request_node)

	var headers := PackedStringArray([
		"apikey: %s" % _publishable_key,
		"Accept: application/json",
	])
	if method != HTTPClient.METHOD_GET or not payload.is_empty():
		headers.append("Content-Type: application/json")
	if not bearer_token.is_empty():
		headers.append("Authorization: Bearer %s" % bearer_token)
	headers.append_array(extra_headers)

	var body_text := JSON.stringify(payload) if not payload.is_empty() else ""
	var request_error := request_node.request(
		"%s/%s" % [_supabase_url, endpoint.trim_prefix("/")],
		headers,
		method,
		body_text
	)
	if request_error != OK:
		request_node.queue_free()
		return {
			"ok": false,
			"error": "Could not start HTTPS request: %s" % error_string(request_error),
			"status": 0,
		}

	var completed: Array = await request_node.request_completed
	if not is_instance_valid(request_node):
		return {"ok": false, "error": "HTTP request node was freed before completion.", "status": 0}
	request_node.queue_free()
	if completed.size() < 4:
		return {"ok": false, "error": "HTTP request returned an incomplete result.", "status": 0}

	var network_result := int(completed[0])
	var response_code := int(completed[1])
	var response_body: PackedByteArray = completed[3]
	if network_result != HTTPRequest.RESULT_SUCCESS:
		return {
			"ok": false,
			"error": "HTTPS request failed (%d)." % network_result,
			"status": 0,
		}

	var response_data: Variant = {}
	if not response_body.is_empty():
		var json := JSON.new()
		var parse_error := json.parse(response_body.get_string_from_utf8())
		if parse_error != OK:
			return {
				"ok": false,
				"error": "Supabase returned an invalid JSON response.",
				"status": response_code,
			}
		response_data = json.data

	var succeeded := response_code >= 200 and response_code < 300
	return {
		"ok": succeeded,
		"status": response_code,
		"data": response_data,
		"error": "" if succeeded else _response_error(response_data, response_code),
	}


func _apply_session(response_data: Dictionary) -> bool:
	var user_data: Variant = response_data.get("user", response_data)
	if not user_data is Dictionary:
		return false

	var access := str(response_data.get("access_token", ""))
	var refresh := str(response_data.get("refresh_token", ""))
	var user_id := str(user_data.get("id", _user_id))
	if access.is_empty() or refresh.is_empty() or user_id.is_empty():
		return false

	_access_token = access
	_refresh_token = refresh
	_user_id = user_id
	_last_refresh_result = {}
	var expires_in := maxi(int(response_data.get("expires_in", 3600)), 1)
	_expires_at_unix = int(response_data.get(
		"expires_at",
		Time.get_unix_time_from_system() + expires_in
	))
	session_changed.emit(_user_id, true)
	return true


func _clear_session() -> void:
	var had_session := has_session()
	_access_token = ""
	_refresh_token = ""
	_user_id = ""
	_expires_at_unix = 0
	if had_session:
		session_changed.emit("", false)


static func _response_error(response_data: Variant, status: int) -> String:
	if response_data is Dictionary:
		var candidate: Variant = response_data.get(
			"msg",
			response_data.get("message", response_data.get("error_description", response_data.get("error", "")))
		)
		if candidate is Dictionary:
			candidate = candidate.get("message", "")
		if not str(candidate).is_empty():
			return str(candidate)
	return "Supabase request failed (HTTP %d)." % status
