class_name MatchPreload
extends RefCounted
## Loads a match's meshes one file at a time while the worker pool is idle,
## behind the loading cover, before the match scene is built.
##
## Godot 4.7.2's Mobile renderer can deadlock (godotengine/godot#123060,
## fixed for 4.8 by #123312): a load that compiles a new shader holds the
## renderer's shader lock while it waits for the compile on the worker pool,
## and pipeline compiles already queued there take every worker and wait for
## that lock. With a cold shader cache the menu's backdrop still has pipelines
## compiling when a quick join loads the map, and the client froze for good
## (4 of 4 cold joins on an AMD laptop). Waiting for the pool to go idle
## before each file leaves it free to run the compile, and the match then
## finds every file in the resource cache.

## A posted no-op that runs within this long finds the pool idle.
const IDLE_US := 3000

## The files, kept loaded until the match has built its scene.
static var _held: Array[Resource] = []
## The last map's scenes, kept between matches so a rematch starts at once.
static var _warm := {}
static var _wanted := ""


## Starts reading `map_id` in the background while the menu is up. Not on the
## Mobile renderer, where a background load can deadlock (see above).
static func prefetch(map_id: String) -> void:
	if map_id == _wanted or not Maps.has(map_id) \
			or RenderingServer.get_current_rendering_method() == "mobile":
		return
	_wanted = map_id
	_warm.clear()
	var info: Dictionary = Maps.LIST[map_id]
	for scene: String in [info.gameplay, info.presentation]:
		var error := ResourceLoader.load_threaded_request(scene)
		if error != OK and ResourceLoader.load_threaded_get_status(scene) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			Log.w("preload", "could not start background preload for %s: %s" % [scene, error_string(error)])


## Every file a match on `map_id` loads meshes or materials from, the map's
## own pieces before the map scene.
static func paths(map_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	var seen := {}
	if Maps.has(map_id):
		var info: Dictionary = Maps.LIST[map_id]
		for scene: String in [info.gameplay, info.presentation]:
			for dep: String in _dependencies(scene):
				if dep.get_extension() in ["res", "tres", "glb", "gltf", "fbx", "tscn", "scn", "mesh"]:
					_append_path(out, seen, dep)
			_append_path(out, seen, scene)
	_append_unique(out, seen, WeaponModels.paths())
	# Only the selectable characters: their clips are baked (MeshyRig
	# anims_path), so the older rigs and the animation library they were
	# retargeted from never load in a match.
	_append_unique(out, seen, MeshyRig.paths())
	return out


## Loads unique `paths`, waiting for an idle pool before each; returns an
## error string on failure. `progress` advances only after a successful load.
static func run(tree: SceneTree, files: PackedStringArray, progress: Callable = Callable()) -> String:
	var unique_files := PackedStringArray()
	var seen := {}
	for path: String in files:
		if seen.has(path):
			continue
		seen[path] = true
		unique_files.append(path)
	for path: String in unique_files:
		if not ResourceLoader.exists(path):
			var missing := "Required match resource does not exist: %s" % path
			Log.e("preload", missing)
			return missing

	# Finish what the menu started first, with the screen still animating.
	for f: String in unique_files:
		if not f.begins_with("res://maps/") or f.get_extension() != "tscn":
			continue
		var status := ResourceLoader.load_threaded_get_status(f)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.process_frame
			status = ResourceLoader.load_threaded_get_status(f)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var warmed := ResourceLoader.load_threaded_get(f)
			if warmed != null:
				_warm[f] = warmed
			else:
				Log.w("preload", "background preload returned no resource for %s; retrying synchronously" % f)
		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			Log.w("preload", "background preload failed for %s; retrying synchronously" % f)

	var threaded := RenderingServer.get_current_rendering_method() != "mobile"
	var threaded_paths := {}
	if threaded:
		for path: String in unique_files:
			if ResourceLoader.has_cached(path):
				continue
			var status := ResourceLoader.load_threaded_get_status(path)
			if status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				var request_error := ResourceLoader.load_threaded_request(path)
				if request_error != OK:
					var failure := "Could not start background load for %s: %s" % [
							path, error_string(request_error)]
					Log.e("preload", failure)
					return failure
			threaded_paths[path] = true

	var total_started := Time.get_ticks_usec()
	var group := ""
	var group_started := total_started
	var group_wait_usec := 0
	var group_loaded := 0
	for i in unique_files.size():
		var path := unique_files[i]
		var next_group := _group_for(path)
		if next_group != group:
			if not group.is_empty():
				_log_group(group, group_loaded, group_wait_usec, Time.get_ticks_usec() - group_started)
			group = next_group
			group_started = Time.get_ticks_usec()
			group_wait_usec = 0
			group_loaded = 0
		var resource: Resource
		if threaded_paths.has(path):
			var status := ResourceLoader.load_threaded_get_status(path)
			while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await tree.process_frame
				status = ResourceLoader.load_threaded_get_status(path)
			if status != ResourceLoader.THREAD_LOAD_LOADED:
				var failure := "Background load failed for %s (status %d)" % [path, status]
				Log.e("preload", failure)
				_log_group(group, group_loaded, group_wait_usec, Time.get_ticks_usec() - group_started)
				release()
				return failure
			resource = ResourceLoader.load_threaded_get(path)
		else:
			var wait_started := Time.get_ticks_usec()
			await wait_for_idle_pool(tree)
			group_wait_usec += Time.get_ticks_usec() - wait_started
			resource = load(path)
		if resource == null:
			var failure := "Could not load required match resource: %s" % path
			Log.e("preload", failure)
			_log_group(group, group_loaded, group_wait_usec, Time.get_ticks_usec() - group_started)
			release()
			return failure
		_held.append(resource)
		group_loaded += 1
		if path.begins_with("res://maps/") and path.get_extension() == "tscn":
			for old: String in _warm.keys():
				if old.get_base_dir() != path.get_base_dir():
					_warm.erase(old)
			_warm[path] = _held.back()
		if progress.is_valid():
			progress.call(float(i + 1) / unique_files.size())
	if not group.is_empty():
		_log_group(group, group_loaded, group_wait_usec, Time.get_ticks_usec() - group_started)
	Log.i("preload", "loaded %d unique match resources in %.1f ms" % [
			unique_files.size(), (Time.get_ticks_usec() - total_started) / 1000.0])
	if unique_files.is_empty() and progress.is_valid():
		progress.call(1.0)
	return ""


## Lets the match's own loads go back to the cache's normal lifetime.
static func release() -> void:
	_held.clear()


## Returns once a task posted to the worker pool runs within a few
## milliseconds: no queue ahead of it and a thread free. Frames keep running
## while the pool is busy.
static func wait_for_idle_pool(tree: SceneTree) -> void:
	while true:
		var task := WorkerThreadPool.add_task(func() -> void: pass, true)
		var posted := Time.get_ticks_usec()
		while not WorkerThreadPool.is_task_completed(task) and Time.get_ticks_usec() - posted < IDLE_US:
			OS.delay_usec(100)
		var idle := WorkerThreadPool.is_task_completed(task)
		while not WorkerThreadPool.is_task_completed(task):
			await tree.process_frame
		WorkerThreadPool.wait_for_task_completion(task)
		if idle:
			return
		await tree.process_frame


static func _dependencies(path: String) -> PackedStringArray:
	var out := PackedStringArray()
	for dep in ResourceLoader.get_dependencies(path):
		# "uid://…::Type::res://path" (or just the path in older formats).
		var file := dep.get_slice("::", dep.get_slice_count("::") - 1)
		if file.begins_with("uid://"):
			file = ResourceUID.uid_to_path(file)
		if file.begins_with("res://"):
			out.append(file)
	return out


static func _append_unique(out: PackedStringArray, seen: Dictionary, paths_to_add: PackedStringArray) -> void:
	for path: String in paths_to_add:
		_append_path(out, seen, path)


static func _append_path(out: PackedStringArray, seen: Dictionary, path: String) -> void:
	if seen.has(path):
		return
	seen[path] = true
	out.append(path)


static func _group_for(path: String) -> String:
	if path.begins_with("res://maps/"):
		return "map"
	if path.begins_with("res://art/weapons/"):
		return "weapons"
	if path.begins_with("res://art/characters/"):
		return "characters"
	return "other"


static func _log_group(group: String, loaded: int, worker_wait_usec: int, total_usec: int) -> void:
	Log.i("preload", "%s resources %d loaded, worker wait %.1f ms, group total %.1f ms" % [
			group, loaded, worker_wait_usec / 1000.0, total_usec / 1000.0])
