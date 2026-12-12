class_name ResourceManager
extends Node
## Independent runtime resource coordinator. No autoload registration and no
## boot.gd integration are performed in this delivery.

signal status_changed(message: String)
signal progress_changed(done: int, total: int)
signal finished(result: Dictionary)

const LOCAL_MANIFEST := "res://intro_system/resources/pack_manifest.json"
const MANIFEST_URL := "" # Set only when a verified HTTPS manifest host is ready.
const STATE_SCHEMA := 1

var _downloader: PackDownloader
var _verifier: PackVerifier
var _state: Dictionary
var _work_done: int = 0
var _work_total: int = 0
var _progress_base: int = 0


func _ready() -> void:
    _downloader = PackDownloader.new()
    _verifier = PackVerifier.new()
    add_child(_downloader)
    add_child(_verifier)
    _downloader.progress.connect(_on_download_progress)
    _verifier.progress.connect(_on_verify_progress)


func run_startup() -> Dictionary:
    _work_done = 0
    _work_total = 0
    _progress_base = 0
    PackStore.ensure_directory()
    _state = PackStateFile.read_state()
    status_changed.emit("Checking installed resources")
    var manifest_result := await _get_manifest()
    var manifest: Dictionary
    if manifest_result.ok:
        manifest = manifest_result.manifest
    else:
        status_changed.emit("Offline: checking local resources")
        var local := _parse_local_manifest()
        if not local.ok:
            return _fail("Manifest unavailable and no valid local manifest: %s" % manifest_result.error)
        manifest = local.manifest
    var old_paths: Array[String] = []
    var newly_installed: Array[String] = []
    var install_backups: Dictionary = {}
    for pack: Dictionary in manifest.packs:
        var compatible := _version_at_least(str(BuildInfo.version).trim_suffix("-dev"), str(pack.min_game_version))
        if not compatible:
            return _fail("Pack %s requires game version %s." % [pack.id, pack.min_game_version])
        var path := PackStore.pack_path(pack.id, pack.version)
        var record: Dictionary = _state.get("packs", {}).get(pack.id, {})
        var valid := false
        var size_ok := false
        var local_exists := FileAccess.file_exists(path)
        if local_exists:
            var existing_file := FileAccess.open(path, FileAccess.READ)
            var local_size := int(existing_file.get_length()) if existing_file != null else -1
            size_ok = local_size == int(pack.size)
            if existing_file != null:
                existing_file.close()
            var mtime_ok := int(record.get("modified", -1)) == FileAccess.get_modified_time(path)
            var record_ok := (
                str(record.get("version", "")) == str(pack.version)
                and str(record.get("sha256", "")) == str(pack.sha256)
            )
            if size_ok and mtime_ok and record_ok:
                valid = true
            else:
                _work_total += maxi(local_size, 0)
                _progress_base = _work_done
                _emit_progress()
                status_changed.emit("Verifying %s" % pack.id)
                var check: Dictionary = await _verifier.verify_file(path, str(pack.sha256))
                _work_done += maxi(local_size, 0)
                _emit_progress()
                valid = check.ok and size_ok
        if not valid:
            if PlatformCaps.is_web() or not PlatformCaps.supports_pack_downloads():
                return _fail("Resource %s is missing or damaged; downloads are disabled on Web." % pack.id)
            if MANIFEST_URL.is_empty() and not manifest_result.ok:
                return _fail("Resource %s is unavailable offline." % pack.id)
            _work_total += int(pack.size) * 2 + 1
            _progress_base = _work_done
            _emit_progress()
            status_changed.emit("Downloading %s" % pack.id)
            var part := PackStore.part_path(pack.id, pack.version)
            var downloaded: Dictionary = await _downloader.download_pack(pack, part)
            if not downloaded.ok:
                return _fail("Download failed for %s: %s" % [pack.id, downloaded.error])
            _work_done += int(pack.size)
            _emit_progress()
            _progress_base = _work_done
            status_changed.emit("Verifying %s" % pack.id)
            var verified: Dictionary = await _verifier.verify_file(part, str(pack.sha256))
            _work_done += int(pack.size)
            _emit_progress()
            if not verified.ok:
                return _fail("Verification failed for %s: %s" % [pack.id, verified.error])
        else:
            _work_total += 1
            _emit_progress()
            var target_abs := ProjectSettings.globalize_path(path)
            var part_abs := ProjectSettings.globalize_path(part)
            var backup_abs := target_abs + ".previous"
            var had_target := FileAccess.file_exists(target_abs)
            if had_target:
                PackStore.remove_file(path + ".previous")
                var backup_err := DirAccess.rename_absolute(target_abs, backup_abs)
                if backup_err != OK:
                    return _fail("Could not preserve the previous %s pack." % pack.id)
            var rename_err := DirAccess.rename_absolute(part_abs, target_abs)
            if rename_err != OK:
                if had_target:
                    DirAccess.rename_absolute(backup_abs, target_abs)
                return _fail("Could not install %s: %s" % [pack.id, error_string(rename_err)])
            newly_installed.append(path)
            if had_target:
                install_backups[path] = path + ".previous"
        if not ProjectSettings.load_resource_pack(path, true):
            if install_backups.has(path):
                PackStore.remove_file(path)
                DirAccess.rename_absolute(ProjectSettings.globalize_path(install_backups[path]), ProjectSettings.globalize_path(path))
            return _fail("Godot rejected resource pack %s. Verified files are retained for safe retry." % pack.id)
        _work_done += 1
        _emit_progress()
        var previous_path := str(record.get("path", ""))
        if not previous_path.is_empty() and previous_path != path:
            old_paths.append(previous_path)
        _state.packs[pack.id] = {
            "version": pack.version,
            "sha256": pack.sha256,
            "size": int(pack.size),
            "modified": FileAccess.get_modified_time(path),
            "path": path
        }
    if not manifest.packs.is_empty():
        _work_total += 1
        _emit_progress()
    var write_err := PackStateFile.write_state(_state)
    if write_err != OK:
        return _fail("Could not save resource state: %s" % error_string(write_err))
    if not manifest.packs.is_empty():
        _work_done += 1
        _emit_progress()
    for backup_path in install_backups.values():
        PackStore.remove_file(str(backup_path))
    for old_path in old_paths:
        if not old_path.is_empty() and old_path not in newly_installed:
            PackStore.remove_file(old_path)
    return {"ok": true, "packs_checked": manifest.packs.size(), "offline": not manifest_result.ok}


func _get_manifest() -> Dictionary:
    if MANIFEST_URL.is_empty():
        return _parse_local_manifest()
    if PlatformCaps.is_web():
        return {"ok": false, "error": "Manifest requests are disabled on Web pending CORS validation."}
    var request := HTTPRequest.new()
    request.timeout = 8.0
    add_child(request)
    var err := request.request(MANIFEST_URL, PackedStringArray(["Accept: application/json"]))
    if err != OK:
        request.queue_free()
        return {"ok": false, "error": "Manifest request could not start."}
    var response: Array = await request.request_completed
    request.queue_free()
    if int(response[0]) != HTTPRequest.RESULT_SUCCESS or int(response[1]) != 200:
        return {"ok": false, "error": "Manifest request failed (result %s, HTTP %s)." % [response[0], response[1]]}
    var source := (response[3] as PackedByteArray).get_string_from_utf8()
    var parsed := PackManifest.parse_text(source)
    if not parsed.ok:
        return parsed
    return parsed


func _parse_local_manifest() -> Dictionary:
    if not FileAccess.file_exists(LOCAL_MANIFEST):
        return {"ok": false, "error": "Local manifest is missing."}
    return PackManifest.parse_text(FileAccess.get_file_as_string(LOCAL_MANIFEST))


func _version_at_least(current: String, required: String) -> bool:
    var a := current.split(".")
    var b := required.split(".")
    for i in range(maxi(a.size(), b.size())):
        var av := int(a[i]) if i < a.size() and a[i].is_valid_int() else 0
        var bv := int(b[i]) if i < b.size() and b[i].is_valid_int() else 0
        if av > bv:
            return true
        if av < bv:
            return false
    return true


func _fail(message: String) -> Dictionary:
    status_changed.emit(message)
    return {"ok": false, "error": message}


func _on_download_progress(_id: String, received: int, _total: int) -> void:
    progress_changed.emit(_progress_base + received, _work_total)

func _on_verify_progress(done: int, _total: int) -> void:
    progress_changed.emit(_progress_base + done, _work_total)

func _emit_progress() -> void:
    progress_changed.emit(_work_done, _work_total)
