@tool
class_name WeaponModels
extends RefCounted
## Weapon meshes (generated for IONFALL with Meshy, packed by
## tools/pack_meshy_glb.py) and how each sits in the first-person view.
## Presentation only.
##
## Meshy models come normalised to ±0.95 along their length (x), muzzle at
## -x, top +y. instantiate() turns them to point down -Z, scales them to
## LENGTH and moves them so every handle sits at REFERENCE_GRIP: the rigs and
## the first-person view hold all weapons the same way.

const DIR := "res://art/weapons/daki/"
const SOURCE_HALF := 0.95  ## half the source models' length
## Where every model's handle sits, in its root's space (the old CC0 pulse
## rifle's, which the rigs' grips were tuned on).
const REFERENCE_GRIP := Vector3(0.0, -0.048, 0.023)
## id -> [length, hip offset from the camera, muzzle, handle, support];
## muzzle, handle and support (where the other hand's wrist goes: under the
## handguard or pump, on a front grip, or by the gun hand for the pistol) are
## (fraction of the length from the muzzle end, height) in the source
## model's units.
const MODELS := {
	&"pulse_rifle": [0.38, Vector3(0.2, -0.175, -0.495), Vector2(0.0, 0.09), Vector2(0.697, -0.18), Vector2(0.4, -0.11)],
	&"mag_pistol": [0.14, Vector3(0.17, -0.16, -0.36), Vector2(0.0, 0.36), Vector2(0.85, -0.31), Vector2(0.8, -0.68)],
	&"arc_launcher": [0.41, Vector3(0.21, -0.2, -0.46), Vector2(0.0, 0.17), Vector2(0.69, -0.19), Vector2(0.27, -0.22)],
	&"burst_rifle": [0.39, Vector3(0.2, -0.2, -0.46), Vector2(0.0, 0.03), Vector2(0.625, -0.2), Vector2(0.38, -0.08)],
	&"rail_sniper": [0.58, Vector3(0.19, -0.19, -0.48), Vector2(0.0, 0.04), Vector2(0.72, -0.17), Vector2(0.47, -0.13)],
	&"scatter_gun": [0.41, Vector3(0.2, -0.19, -0.44), Vector2(0.0, 0.16), Vector2(0.71, -0.15), Vector2(0.28, -0.07)],
	&"flux_smg": [0.3, Vector3(0.2, -0.2, -0.458), Vector2(0.0, 0.26), Vector2(0.665, -0.15), Vector2(0.3, 0.08)],
}
const GRENADE := "frag_grenade"
## Past this distance (metres) a model shows its stand-in (far_path, built
## by tools/bake_weapon_proxies.gd: ~1k triangles instead of 6-8k), for
## other players' weapons and pickups; a held rifle is ~40 px across there
## on a phone. Only one of the two draws at a time.
const FAR_RANGE := 5.0
const FAR_MARGIN := 0.5
const FAR_RANGE_BY_DETAIL := {"low": 4.0, "medium": FAR_RANGE, "high": 8.0}


## Every model file, for loading ahead of a match.
static func paths() -> PackedStringArray:
	var out := PackedStringArray()
	for id: StringName in MODELS:
		out.append(DIR + String(id) + ".glb")
	out.append(DIR + GRENADE + ".glb")
	for p in out.duplicate():
		out.append(far_path(p))
	return out


## The low-detail stand-in of the model at `model_path`.
static func far_path(model_path: String) -> String:
	return model_path.get_basename() + "_far.res"


static func has(id: StringName) -> bool:
	return MODELS.has(id)


## Resolve one uniquely named Node3D marker anywhere below a weapon root.
## Nested markers are supported; duplicate names are rejected as ambiguous.
static func find_marker(root: Node3D, marker_name: String) -> Node3D:
	if root == null or marker_name.is_empty():
		return null
	var found: Node3D
	for candidate: Node3D in root.find_children("*", "Node3D", true, false):
		if String(candidate.name) != marker_name:
			continue
		if found != null:
			return null
		found = candidate
	return found


## The marker transform relative to the weapon root, composed from local
## transforms. This also works before the candidate is added to a SceneTree.
static func marker_transform_in_root(root: Node3D, marker: Node3D) -> Transform3D:
	if root == null or marker == null:
		return Transform3D.IDENTITY
	var relative := Transform3D.IDENTITY
	var current: Node = marker
	while current != root:
		if current == null:
			return Transform3D.IDENTITY
		if current is Node3D:
			relative = (current as Node3D).transform * relative
		current = current.get_parent()
	return relative


## The presentation contract shared by third-person rigs and the first-person
## viewmodel. Every weapon must expose exactly one finite Muzzle, Grip and
## Support marker; malformed models are rejected before replacing a held gun.
static func marker_errors(root: Node3D) -> PackedStringArray:
	var errors := PackedStringArray()
	if root == null:
		errors.append("weapon root is null")
		return errors
	var root_transform := root.transform
	if not root_transform.origin.is_finite() or not root_transform.basis.is_finite() \
				or absf(root_transform.basis.determinant()) < 1e-8:
		errors.append("weapon root has a non-finite or singular transform")
		return errors
	for marker_name: String in ["Muzzle", "Grip", "Support"]:
		var marker := find_marker(root, marker_name)
		if marker == null:
			errors.append("weapon must contain exactly one Node3D marker named '%s'" % marker_name)
			continue
		var local_transform := marker_transform_in_root(root, marker)
		if not local_transform.origin.is_finite() or not local_transform.basis.is_finite() \
					or absf(local_transform.basis.determinant()) < 1e-8:
			errors.append("weapon marker '%s' has a non-finite or singular transform" % marker_name)
	return errors

## A ready-to-add model for `id` (markers as children "Muzzle", "Grip", the
## middle of the handle, and "Support", for the other hand), or null.
static func instantiate(id: StringName) -> Node3D:
	if not MODELS.has(id):
		return null
	var def: Array = MODELS[id]
	return instantiate_with(id, def[2], def[3], def[4])


## instantiate() with the muzzle, handle and support points given (as in
## MODELS) rather than taken from MODELS: tools/hold_preview tries them out.
static func instantiate_with(id: StringName, p_muzzle: Vector2, p_handle: Vector2, p_support: Vector2) -> Node3D:
	var s: float = float(MODELS[id][0]) / (SOURCE_HALF * 2.0)
	var root := Node3D.new()
	var model := _load(String(id))
	model.rotation.y = -PI * 0.5  # source -x (muzzle) to -Z
	model.scale = Vector3.ONE * s
	model.position = REFERENCE_GRIP - model.basis * _source_point(p_handle)
	root.add_child(model)
	var muzzle := Node3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = model.transform * _source_point(p_muzzle)
	root.add_child(muzzle)
	var grip := Node3D.new()
	grip.name = "Grip"
	grip.position = REFERENCE_GRIP
	root.add_child(grip)
	var support := Node3D.new()
	support.name = "Support"
	support.position = model.transform * _source_point(p_support)
	root.add_child(support)
	RenderLayers.mark_dynamic(root)
	return root


## The frag grenade, `height` metres tall, standing on its origin.
static func grenade(height: float) -> Node3D:
	var root := Node3D.new()
	var model := _load(GRENADE)
	model.scale = Vector3.ONE * height / (SOURCE_HALF * 2.0)
	model.position.y = height * 0.5
	root.add_child(model)
	RenderLayers.mark_dynamic(root)
	return root


## Read the runtime detail tier without a compile-time autoload dependency.
## @tool scripts must also compile in the editor, where project autoloads are
## not available as global identifiers.
static func _current_detail() -> String:
	var main_loop := Engine.get_main_loop()
	if not main_loop is SceneTree or Engine.is_editor_hint():
		return "high"
	var settings := (main_loop as SceneTree).root.get_node_or_null("Settings")
	if settings == null:
		return "high"
	var detail := str(settings.call("video", "detail"))
	return detail if FAR_RANGE_BY_DETAIL.has(detail) else "high"


static func _load(name: String) -> Node3D:
	var model: Node3D = (load(DIR + name + ".glb") as PackedScene).instantiate()
	var far_mesh: Mesh = load(far_path(DIR + name + ".glb")) if ResourceLoader.exists(far_path(DIR + name + ".glb")) else null
	var detail := _current_detail()
	var far_range := float(FAR_RANGE_BY_DETAIL.get(detail, FAR_RANGE))
	var material_copies := {}
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.mesh != null and detail != "high":
			for surface in mi.mesh.get_surface_count():
				var source := mi.get_active_material(surface) as BaseMaterial3D
				if source == null:
					continue
				if not material_copies.has(source):
					material_copies[source] = MapDetail.simplified(source, detail)
				mi.set_surface_override_material(surface, material_copies[source])
		if far_mesh == null:
			continue
		var far := MeshInstance3D.new()
		far.name = String(mi.name) + "Far"
		far.mesh = far_mesh
		far.transform = mi.transform
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		far.set_surface_override_material(0, mi.get_active_material(0))
		far.visibility_range_begin = far_range
		far.visibility_range_begin_margin = FAR_MARGIN
		mi.visibility_range_end = far_range
		mi.visibility_range_end_margin = FAR_MARGIN
		mi.add_sibling(far)
	return model


## (fraction from the muzzle end, height) -> source model space.
static func _source_point(p: Vector2) -> Vector3:
	return Vector3(-SOURCE_HALF + p.x * SOURCE_HALF * 2.0, p.y, 0.0)


## How far to move model `w` (from instantiate) so its handle sits where the
## pulse rifle's does. Every model is built that way, so this is zero; the
## rigs that hold a weapon by its origin still ask.
static func grip_shift(w: Node3D) -> Vector3:
	var grip := find_marker(w, "Grip")
	return reference_grip() - marker_transform_in_root(w, grip).origin if grip != null else Vector3.ZERO


## The pulse rifle's Grip in its model root's space.
static func reference_grip() -> Vector3:
	return REFERENCE_GRIP


static func hip_offset(id: StringName) -> Vector3:
	return MODELS[id][1] if MODELS.has(id) else Vector3(0.17, -0.16, -0.5)
