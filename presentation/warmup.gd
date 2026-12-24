class_name Warmup
extends Node3D
## Shader warm-up (PLAN §3.9; cold-start stutter, §5): at map load, every
## selectable character (with its hit and shield effects), every weapon
## model and every effect is drawn for a few frames in front of the camera,
## behind the loading cover, so their pipelines compile before play instead
## of on first use mid-fight. The release exports also pre-compile shader
## code with the shader baker; pipelines still need a first draw.
##
## With a cold driver cache a pipeline can take a long time to compile.
## The map and warm-up set are held back on a render layer and revealed in
## small geometry batches under an overview camera. Never reveal every mesh
## sharing one material in a single frame: large shared groups can contain
## hundreds of instances and stall low-end phones at the start of warm-up.

signal finished
## 0..1 through the warm-up, for the loading cover.
signal progress(fraction: float)
## A reveal frame was slow: the driver's shader cache is cold.
signal slow

const FRAMES := 8
## Held-back geometry sits on this render layer (the last one) until shown.
const HOLD_LAYER := 1 << 19
## Reveal frames faster than this double the batch; one slower frame (a cold
## cache) keeps it at one for the rest.
const QUICK_MS := 250

var _hid_3d := false


func start(camera: Camera3D, effects: Effects) -> void:
	var eye := camera.global_transform
	# The cover's first frame without 3D, so it shows before any compiling.
	get_viewport().disable_3d = true
	_hid_3d = true
	await get_tree().process_frame
	var fronts: Array[Vector3] = []
	var character_count := 0
	for style: String in CharacterRig.SELECTABLE:
		if not MeshyRig.MIXAMO.has(style):
			character_count += 1
	# The loading bar now accounts for the expensive scene construction too.
	# Previously all preview characters and weapons were instantiated in one
	# uninterrupted main-thread block while the cover sat at 30–33%.
	var total_items := 2 * (character_count + Weapons.ALL.size() + 1)
	var completed_items := 0
	progress.emit(0.0)
	# Two sets: one lit by an omni light, one not. Moving objects pick up
	# the map's (baked) accent lights at runtime, and on the Mobile renderer
	# an object first lit by an omni light compiles another pipeline
	# specialization (M4 hitch log, docs/perf/m4.md).
	for lit in [true, false]:
		var front := eye * Vector3(-1.6 if lit else 1.6, -0.4, -4.0)
		fronts.append(front)
		if lit:
			# Also around the camera, for the first-person arms and weapon.
			for at: Vector3 in [front + Vector3.UP, eye.origin]:
				var light := OmniLight3D.new()
				add_child(light)
				light.omni_range = 2.5
				light.light_bake_mode = Light3D.BAKE_DISABLED
				light.global_position = at
		completed_items = await _draw_set(front, eye.basis.x, completed_items, total_items)
	await _reveal(camera)
	for i in fronts.size():
		effects.warm_up(fronts[i])
		progress.emit(0.85 + 0.02 * float(i + 1) / fronts.size())
		await get_tree().process_frame
	for f in FRAMES:
		await get_tree().process_frame
	progress.emit(0.93)
	# The arms and weapon unlit too.
	for light in find_children("*", "OmniLight3D", false, false):
		light.queue_free()
	for f in FRAMES:
		await get_tree().process_frame
	progress.emit(1.0)
	# Present the completed bar before the owner is allowed to start play and
	# remove the cover. This is a render-frame boundary, not a timed delay.
	await _wait_for_render_frame()
	finished.emit()
	# Stays, hidden, until the match ends: freeing the set right away froze
	# a cold-cache client for 8-15 s on its first frame of play (some
	# compile restarting once the set's last users were gone).
	visible = false


## Headless CI has no render loop, so frame_post_draw never arrives there.
## A process-frame boundary keeps the coroutine/test progressing; real clients
## still wait for an actual completed draw before advancing warm-up.
func _wait_for_render_frame() -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw


func _exit_tree() -> void:
	if _hid_3d:  # left during the first frame
		get_viewport().disable_3d = false


## Holds back every visible piece of the match (map, warm-up set) and shows
## a batch of materials a frame, seen from above through an orthographic
## camera so the whole map is in view (only what is in view gets drawn, and
## compiled). Reflection probes come last, so they capture the whole map.
func _reveal(camera: Camera3D) -> void:
	var root := get_parent()
	var held_geometry: Array = []
	var pending: Array = []
	var sampled: Dictionary = {}  # exact mesh/material/render variant -> one representative
	var bounds := AABB()
	for g: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if (g.layers & ~HOLD_LAYER) == 0 or not g.is_visible_in_tree():
			continue
		var held := [g, g.layers]
		held_geometry.append(held)
		var key := _materials_of(g)
		# Identical mesh resources with identical active materials and render
		# state use the same shader pipeline. Compile that variant once, not
		# once for every placed copy across the map.
		if not sampled.has(key):
			sampled[key] = true
			pending.append(held)
		g.layers = HOLD_LAYER
		var box := g.global_transform * g.get_aabb()
		bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
	var probes: Array[ReflectionProbe] = []
	for probe: ReflectionProbe in root.find_children("*", "ReflectionProbe", true, false):
		if probe.visible:
			probe.visible = false
			probes.append(probe)
	var overview := _overview(bounds, camera.cull_mask & ~HOLD_LAYER)
	add_child(overview)
	overview.make_current()
	get_viewport().disable_3d = false
	_hid_3d = false
	# Airport contains thousands of placed geometry instances. Re-drawing every
	# copy is redundant: a pipeline is keyed by mesh layout, material and render
	# state, not by the object's world transform. Draw one representative of
	# each exact variant, then hide it again so prior samples do not accumulate
	# into an increasingly expensive full-map draw during warm-up.
	var total := maxi(pending.size(), 1)
	var batch := 1
	var cold := false
	progress.emit(0.15)
	while not pending.is_empty():
		var count := mini(batch, pending.size())
		var active_batch: Array = pending.slice(0, count)
		for held: Array in active_batch:
			if is_instance_valid(held[0]):
				(held[0] as GeometryInstance3D).layers = held[1]
		pending = pending.slice(count)
		var started := Time.get_ticks_msec()
		await _wait_for_render_frame()
		for held: Array in active_batch:
			if is_instance_valid(held[0]):
				(held[0] as GeometryInstance3D).layers = HOLD_LAYER
		if Time.get_ticks_msec() - started >= QUICK_MS and not cold:
			cold = true
			slow.emit()
		progress.emit(0.15 + 0.70 * (1.0 - float(pending.size()) / total))
		batch = 1 if cold else mini(batch * 2, 8)
	# Restore every map object together only after the pipeline samples finish.
	for held: Array in held_geometry:
		if is_instance_valid(held[0]):
			(held[0] as GeometryInstance3D).layers = held[1]
	for probe in probes:
		if is_instance_valid(probe):
			probe.visible = true
	camera.make_current()
	overview.queue_free()
	await RenderingServer.frame_post_draw
	progress.emit(0.85)


## A camera looking straight down on `bounds`, all of it in view.
static func _overview(bounds: AABB, cull_mask: int) -> Camera3D:
	var cam := Camera3D.new()
	cam.top_level = true
	cam.cull_mask = cull_mask
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = maxf(maxf(bounds.size.x, bounds.size.z), 1.0) * 1.05
	cam.near = 0.05
	cam.far = bounds.size.y + 20.0
	var top := bounds.get_center() + Vector3.UP * (bounds.size.y * 0.5 + 10.0)
	cam.transform = Transform3D(Basis.looking_at(Vector3.DOWN, Vector3.FORWARD), top)
	return cam


## What a geometry draws with: geometries sharing one compile together.
static func _materials_of(g: GeometryInstance3D) -> String:
	var parts := PackedStringArray([
		g.get_class(),
		str(g.material_override.get_instance_id() if g.material_override else 0),
		str(g.cast_shadow),
		str(g.gi_mode),
		str(g.visibility_range_fade_mode)
	])
	var mesh: Mesh
	if g is MeshInstance3D:
		var instance := g as MeshInstance3D
		mesh = instance.mesh
		parts.append(str(instance.skin != null))
	elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
		var multi := (g as MultiMeshInstance3D).multimesh
		mesh = multi.mesh
		parts.append(str(multi.transform_format))
		parts.append(str(multi.use_colors))
		parts.append(str(multi.use_custom_data))
	if mesh != null:
		parts.append(str(mesh.get_instance_id()))
		for i in mesh.get_surface_count():
			var material: Material
			if g is MeshInstance3D:
				material = (g as MeshInstance3D).get_active_material(i)
			elif g.material_override != null:
				material = g.material_override
			else:
				material = mesh.surface_get_material(i)
			parts.append(str(material.get_instance_id() if material else 0))
	else:
		# Unknown GeometryInstance3D subclasses may carry their own mesh
		# layout, so do not merge them based on material alone.
		parts.append(str(g.get_instance_id()))
	return ",".join(parts)


func _draw_set(front: Vector3, right: Vector3, completed: int, total: int) -> int:
	var i := 0
	for style: String in CharacterRig.SELECTABLE:
		# The .glb characters use plain materials and bake their clips on first
		# use: too heavy to build all at once behind the loading screen.
		if MeshyRig.MIXAMO.has(style):
			continue
		var v := PlayerVisual.new()
		add_child(v)
		v.setup("", false, GameMode.team_color(i % 2), 0, style)
		v.global_position = front + right * (i - 1) * 0.5 - Vector3.UP
		v.flash_hit(true)
		i += 1
		completed += 1
		progress.emit(0.15 * float(completed) / total)
		await get_tree().process_frame
	var w := 0
	for data: WeaponData in Weapons.ALL:
		var model := WeaponModels.instantiate(data.id)
		if model != null:
			add_child(model)
			model.global_position = front + right * (w - 3) * 0.2 + Vector3.UP * 0.8
			w += 1
		completed += 1
		progress.emit(0.15 * float(completed) / total)
		await get_tree().process_frame
	# Contact shadows (BlobShadows, when realtime shadows are off): their
	# instanced pipeline, compiled here rather than when the first one shows.
	var blobs := BlobShadows.new()
	blobs.floor_at_feet = true
	add_child(blobs)
	blobs.visible = true
	blobs.show_at(PackedVector3Array([front - Vector3.UP]))
	completed += 1
	progress.emit(0.15 * float(completed) / total)
	await get_tree().process_frame
	return completed