class_name Maps
extends RefCounted
## Map registry. A map is a gameplay scene (collision + spawn_points(); all
## the dedicated server loads) and a presentation scene (meshes, lights,
## baked lightmap; clients only), PLAN §3.1.

const DEFAULT := "station"
## Maps offered in the menu, in order.
const PLAYABLE := ["station", "spire", "foundry", "airport"]
const LIST := {
	"station": {
		"name": "MAP_STATION",
		"blurb": "MAP_STATION_BLURB",
		"thumb": "res://ui/maps/station.png",
		"gameplay": "res://maps/station/gameplay.tscn",
		"presentation": "res://maps/station/presentation.tscn",
		"exposure": 0.85,  ## MapDetail: tonemap exposure
	},
	"spire": {
		"name": "MAP_SPIRE",
		"blurb": "MAP_SPIRE_BLURB",
		"thumb": "res://ui/maps/spire.png",
		"gameplay": "res://maps/spire/gameplay.tscn",
		"presentation": "res://maps/spire/presentation.tscn",
		"exposure": 1.35,  ## MapDetail: tonemap exposure
	},
	"foundry": {
		"name": "MAP_FOUNDRY",
		"blurb": "MAP_FOUNDRY_BLURB",
		"thumb": "res://ui/maps/foundry.png",
		"gameplay": "res://maps/foundry/gameplay.tscn",
		"presentation": "res://maps/foundry/presentation.tscn",
		"exposure": 1.3,  ## MapDetail: tonemap exposure
	},
	"airport": {
		"name": "MAP_AIRPORT",
		"blurb": "MAP_AIRPORT_BLURB",
		"thumb": "res://ui/maps/station.png",
		"gameplay": "res://maps/airport/gameplay.tscn",
		"presentation": "res://maps/airport/presentation.tscn",
		"exposure": 1.1,
	},
	"test_arena": {
		"name": "MAP_TEST_ARENA",
		"gameplay": "res://maps/test_arena/gameplay.tscn",
		"presentation": "res://maps/test_arena/presentation.tscn",
	},
}


static func has(id: String) -> bool:
	return LIST.has(id)


static func gameplay(id: String) -> Node3D:
	return _instantiate(LIST[id].gameplay)


## Null when the scene (or a file it needs) is missing; the caller reports it
## instead of crashing half way through building the match.
static func presentation(id: String) -> Node3D:
	return _instantiate(LIST[id].presentation)


## Every file `scene_path` depends on that is not in the project, so a map
## shipped without its art says which files, once, in the log.
static func missing_files(scene_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not ResourceLoader.exists(scene_path):
		out.append(scene_path)
		return out
	for dep in ResourceLoader.get_dependencies(scene_path):
		var file := dep.get_slice("::", dep.get_slice_count("::") - 1)
		if file.begins_with("uid://"):
			file = ResourceUID.uid_to_path(file) if ResourceUID.has_id(ResourceUID.text_to_id(file)) else ""
		if file.begins_with("res://") and not ResourceLoader.exists(file):
			out.append(file)
	return out


static func _instantiate(scene_path: String) -> Node3D:
	var scene := load(scene_path) as PackedScene
	if scene == null:
		var missing := missing_files(scene_path)
		Log.e("maps", "%s did not load; missing %d file(s), first: %s" % [scene_path, missing.size(),
				", ".join(missing.slice(0, 5))])
		return null
	return scene.instantiate()


## `--map ID` from the command line if valid, else `fallback` (if valid),
## else DEFAULT.
static func from_args(fallback: String = DEFAULT) -> String:
	var id := Platform.get_user_arg("--map", fallback)
	return id if has(id) else DEFAULT
