class_name PackStore
extends RefCounted

const ROOT := "user://packs"

static func ensure_directory() -> Error:
    return DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))

static func pack_path(pack_id: String, version: String) -> String:
    var safe_id := pack_id.validate_filename()
    var safe_version := version.validate_filename()
    return ROOT.path_join("%s-%s.pck" % [safe_id, safe_version])

static func part_path(pack_id: String, version: String) -> String:
    return pack_path(pack_id, version) + ".part"

static func remove_file(path: String) -> void:
    var absolute := ProjectSettings.globalize_path(path)
    if FileAccess.file_exists(absolute):
        DirAccess.remove_absolute(absolute)
