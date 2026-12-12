class_name PackManifest
extends RefCounted

var schema_version: int = 1
var manifest_version: int = 0
var game_version: String = ""
var packs: Array[Dictionary] = []

static func parse_text(source: String) -> Dictionary:
    var parsed: Variant = JSON.parse_string(source)
    if not parsed is Dictionary:
        return {"ok": false, "error": "Manifest root must be an object."}
    if int(parsed.get("schema_version", 0)) != 1:
        return {"ok": false, "error": "Unsupported manifest schema."}
    var raw_packs: Variant = parsed.get("packs", [])
    if not raw_packs is Array:
        return {"ok": false, "error": "Manifest packs must be an array."}
    var ids := {}
    var clean: Array[Dictionary] = []
    for raw: Variant in raw_packs:
        if not raw is Dictionary:
            return {"ok": false, "error": "Pack entry must be an object."}
        var id := str(raw.get("id", "")).strip_edges()
        var version := str(raw.get("version", "")).strip_edges()
        var url := str(raw.get("url", "")).strip_edges()
        var digest := str(raw.get("sha256", "")).to_lower()
        var raw_size: Variant = raw.get("size", -1)
        var size := int(raw_size)
        if id.is_empty() or ids.has(id) or not _matches(id, "^[A-Za-z0-9_-]+$"):
            return {"ok": false, "error": "Pack IDs must be unique and use only letters, digits, _ or -."}
        if (
            version.is_empty()
            or not _matches(version, "^[0-9A-Za-z._-]+$")
            or typeof(raw_size) != TYPE_INT
            or size < 0
            or digest.length() != 64
            or not _is_hex(digest)
        ):
            return {"ok": false, "error": "Invalid version, size, or SHA-256 for pack %s." % id}
        if not url.begins_with("https://"):
            return {"ok": false, "error": "Pack %s must use HTTPS." % id}
        ids[id] = true
        clean.append({
            "id": id, "version": version, "url": url, "sha256": digest,
            "size": size, "min_game_version": str(raw.get("min_game_version", "0.0.0"))
        })
    return {"ok": true, "manifest": {
        "schema_version": 1,
        "manifest_version": int(parsed.get("manifest_version", 0)),
        "game_version": str(parsed.get("game_version", "")),
        "packs": clean
    }}

static func _matches(value: String, pattern: String) -> bool:
    var regex := RegEx.new()
    regex.compile(pattern)
    return regex.search(value) != null

static func _is_hex(value: String) -> bool:
    for c in value:
        if not "0123456789abcdef".contains(c):
            return false
    return true
