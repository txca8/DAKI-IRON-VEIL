class_name PackStateFile
extends RefCounted

const PATH := "user://packs/state.json"

static func read_state() -> Dictionary:
    var raw := AtomicFile.read_text(PATH, _valid_state)
    if raw.is_empty():
        return {"schema_version": 1, "packs": {}}
    var value: Variant = JSON.parse_string(raw)
    return value if value is Dictionary else {"schema_version": 1, "packs": {}}

static func write_state(state: Dictionary) -> Error:
    var copy := state.duplicate(true)
    copy.schema_version = 1
    return AtomicFile.write_text(PATH, JSON.stringify(copy, "\t"))

static func _valid_state(raw: String) -> bool:
    var value: Variant = JSON.parse_string(raw)
    return value is Dictionary and int(value.get("schema_version", 0)) == 1 and value.get("packs", {}) is Dictionary
