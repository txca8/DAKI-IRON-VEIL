@tool
class_name MeshyRig
extends ArmoredRig
## The selectable characters (Sentinel, Vanguard, Operative, Spacer):
## models generated for IONFALL with Meshy and auto-rigged by Meshy (24-bone
## humanoid, centimetres, A- or T-pose), plus 30 finger bones added by
## tools/rig_meshy_fingers.gd. They reuse ArmoredRig's AnimationTree with the
## Universal Animation Library clips, retargeted in model space: each bone
## takes the source bone's rotation relative to its rest, after a per-bone
## correction from the source's T-pose rest to this rest. The armour's light
## plates and glowing strips take the player's colour
## (meshy_character.gdshader).

const DIR := "res://art/characters/meshy/"
const SHADER := preload("res://presentation/characters/meshy_character.gdshader")
## Quality tiers (Settings preset "detail"), each its own mesh and
## material baked from the one source model (tools/bake_character_tiers.gd):
## high = full mesh, 2K PBR textures; medium = half the triangles, 1K
## textures; low = a quarter, one 1K albedo with scalar PBR values.
const TIERS := ["high", "medium", "low"]
## Phase 2 retarget-cache scope: only the four primary selectable characters.
const CORE_CHARACTERS := ["sentinel", "vanguard", "operative", "spacer"]
## High keeps the full mesh's finer levels further out (its LODs dropped to
## a quarter of the triangles from 4 m).
const HIGH_LOD_BIAS := 3.0
## Characters used straight from their .glb (own materials, Mixamo-style
## skeleton with fingers, metres), with the model's height for scaling.
const MIXAMO := {"soldier": 1.804, "medic": 1.938, "police": 1.974, "hacker": 1.515}
## Mixamo bone -> the name this rig uses. The order matters: Spine first.
const MIXAMO_RENAME := [["Spine", "Spine02"], ["Spine1", "Spine01"], ["Spine2", "Spine"], ["Neck", "neck"]]
## Animation-library bone -> Meshy bone.
const BONE_MAP := {
	"pelvis": "Hips", "spine_01": "Spine02", "spine_02": "Spine01", "spine_03": "Spine", "neck_01": "neck",
	"Head": "Head",
	"clavicle_l": "LeftShoulder", "upperarm_l": "LeftArm", "lowerarm_l": "LeftForeArm", "hand_l": "LeftHand",
	"clavicle_r": "RightShoulder", "upperarm_r": "RightArm", "lowerarm_r": "RightForeArm", "hand_r": "RightHand",
	"thigh_l": "LeftUpLeg", "calf_l": "LeftLeg", "foot_l": "LeftFoot", "ball_l": "LeftToeBase",
	"thigh_r": "RightUpLeg", "calf_r": "RightLeg", "foot_r": "RightFoot", "ball_r": "RightToeBase",
}
## The next bone along each chain, which gives a bone's direction; bones
## without one (head, hands, toes) take their parent's rest correction.
const CHAIN := {
	"pelvis": "spine_01", "spine_01": "spine_02", "spine_02": "spine_03", "spine_03": "neck_01", "neck_01": "Head",
	"clavicle_l": "upperarm_l", "upperarm_l": "lowerarm_l", "lowerarm_l": "hand_l",
	"clavicle_r": "upperarm_r", "upperarm_r": "lowerarm_r", "lowerarm_r": "hand_r",
	"thigh_l": "calf_l", "calf_l": "foot_l", "foot_l": "ball_l",
	"thigh_r": "calf_r", "calf_r": "foot_r", "foot_r": "ball_r",
}
## Full mapped hierarchy, including torso-to-arm and pelvis-to-leg branches.
## Values are the expected nearest mapped parent for each child.
const MAPPED_PARENTS := {
	"spine_01": "pelvis", "spine_02": "spine_01", "spine_03": "spine_02", "neck_01": "spine_03", "Head": "neck_01",
	"clavicle_l": "spine_03", "upperarm_l": "clavicle_l", "lowerarm_l": "upperarm_l", "hand_l": "lowerarm_l",
	"clavicle_r": "spine_03", "upperarm_r": "clavicle_r", "lowerarm_r": "upperarm_r", "hand_r": "lowerarm_r",
	"thigh_l": "pelvis", "calf_l": "thigh_l", "foot_l": "calf_l", "ball_l": "foot_l",
	"thigh_r": "pelvis", "calf_r": "thigh_r", "foot_r": "calf_r", "ball_r": "foot_r",
}
const MESHY_UPPER := ["Spine01", "Spine", "neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand"]
const SAMPLE_FPS := 30.0
## Increment whenever retarget mapping, rest correction, sampling, or output semantics change.
const RETARGET_VERSION := 3
## Finger curl in degrees per joint (base, middle, tip), towards the palm:
## the right hand closes around the grip (the index finger less, on the
## trigger), the left cups the fore-end.
const GRIP_CURL := {"Thumb": [15.0, 30.0, 25.0], "Index": [25.0, 50.0, 35.0], "Middle": [70.0, 80.0, 50.0],
		"Ring": [75.0, 80.0, 50.0], "Pinky": [80.0, 80.0, 50.0]}
const SUPPORT_CURL := {"Thumb": [16.0, 28.0, 20.0], "Index": [48.0, 56.0, 36.0], "Middle": [56.0, 62.0, 42.0],
		"Ring": [45.0, 45.0, 30.0], "Pinky": [50.0, 45.0, 30.0]}
## First person the left hand cradles the fore-end from below
## (ArmoredRig.FP_SUPPORT_PALM): its fingers close further, round the far
## side.
const FP_SUPPORT_CURL := {"Thumb": [14.0, 28.0, 21.0], "Index": [49.0, 56.0, 35.0], "Middle": [56.0, 63.0, 42.0],
		"Ring": [63.0, 63.0, 42.0], "Pinky": [70.0, 63.0, 42.0]}
## Where the palm's centre is from the hand bone (cm), along the hand
## frame's axes (_hand_frame: thumb side, fingers, palm normal).
const FP_PALM_CENTRE := Vector3(1.0, 8.0, 2.0)
const MESHY_GRIP_SCALE := 2.0  ## a touch smaller than ArmoredRig: slimmer hands
## First person: how far the arms sit ahead of where the head bone puts them
## (metres). The Spacer's head bone sits forward in its big helmet, which
## left its shoulders too far back to reach the handle.
const FP_FORWARD := {"spacer": 0.05}
## Third person: the slim characters bring a long gun back a little for the
## left hand to reach its fore-end (ArmoredRig.MAX_PULL_BACK, metres).
const PULL_BACK := {"operative": 0.16, "spacer": 0.16}
## First person: the Spacer's long, spiked glove fingers stood out past the
## weapon even closed; its hands are drawn smaller still
## (ArmoredRig.FP_HAND_SCALE).
const FP_HAND_SCALES := {"spacer": 0.65}

static var _libraries := {}  ## character -> AnimationLibrary, baked once
static var _grips := {}  ## character -> GRIP in its hand space

var character: String
## The high tier whatever the quality: set before setup() for close-ups
## (the character screen); first person switches by itself.
var full_detail := false
## The tier this rig was built with (TIERS).
var tier := "high"
var _mat: ShaderMaterial
## Original finger rests, cached before procedural curl so perspective changes
## can rebuild the intended grip without accumulating rotations.
var _finger_rest_poses: Dictionary = {}


func _init(p_character: String = "sentinel") -> void:
	character = p_character


## Every file the selectable characters load, for loading ahead of a match.
static func paths() -> PackedStringArray:
	var out := PackedStringArray()
	for c: String in CharacterRig.SELECTABLE:
		if MIXAMO.has(c):
			out.append(scene_path(c))
			continue
		out.append_array([rig_scene_path(c), tier_mesh_path(c, current_tier()), tier_material_path(c, current_tier()),
				finger_skin_path(c), anims_path(c)])
	return out


## The tier the current quality settings draw characters at.
static func current_tier() -> String:
	# Looked up, not named: tools and the editor run without the autoload.
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Settings") \
			if Engine.get_main_loop() is SceneTree and not Engine.is_editor_hint() else null
	if settings == null:
		return "high"
	var t := str(settings.call("video", "detail"))
	return t if TIERS.has(t) else "high"


## The model without mesh or material (tools/bake_character_tiers.gd).
static func rig_scene_path(c: String) -> String:
	return DIR + c + "/" + c + "_rig.scn"


static func tier_mesh_path(c: String, t: String) -> String:
	return DIR + c + "/" + c + "_mesh_" + t + ".res"


## Builds that leave the 2K textures out (the Android presets) have no
## high material: high detail falls back to the 1K medium one.
static func tier_material_path(c: String, t: String) -> String:
	var path := DIR + c + "/" + c + "_mat_" + t + ".tres"
	if t == "high" and not ResourceLoader.exists(path):
		return tier_material_path(c, "medium")
	return path


static func scene_path(c: String) -> String:
	if MIXAMO.has(c):
		# Outside meshy/: the export presets leave that folder's .glb files out.
		return "res://art/characters/heroes/%s/%s.glb" % [c, c]
	return DIR + c + "/" + c + ".glb"


## The mesh and skin with finger binds: Meshy resources are baked by
## tools/rig_meshy_fingers.gd; native GLB resources by
## tools/bake_native_character_meshes.gd.
static func finger_mesh_path(c: String) -> String:
	if MIXAMO.has(c):
		return "res://art/characters/heroes/%s/%s_fingers_mesh.res" % [c, c]
	return DIR + c + "/" + c + "_fingers_mesh.res"


static func finger_skin_path(c: String) -> String:
	if MIXAMO.has(c):
		return "res://art/characters/heroes/%s/%s_fingers_skin.tres" % [c, c]
	return DIR + c + "/" + c + "_fingers_skin.tres"


## The retargeted clips, baked ahead by tools/rig_meshy_fingers.gd: baking
## takes ~0.4 s per character on a laptop, several times that on a phone.
static func anims_path(c: String) -> String:
	return DIR + c + "/" + c + "_anims.res"


static func retarget_cache_path(c: String) -> String:
	return "user://hero_anims_v3_%s.res" % c


static func retarget_cache_manifest_path(c: String) -> String:
	return "user://hero_anims_v3_%s.cfg" % c


static func baked_retarget_manifest_path(c: String) -> String:
	return anims_path(c) + ".retarget.cfg"


## Persist retarget identity separately: Object metadata is runtime state, not
## a reliable serialized manifest for an AnimationLibrary resource.
static func _save_retarget_manifest(library: AnimationLibrary, skel_path: String, manifest_path: String) -> Error:
	if library == null or not library.has_meta("grip") or typeof(library.get_meta("grip")) != TYPE_TRANSFORM3D:
		return ERR_INVALID_DATA
	var config := ConfigFile.new()
	config.set_value("retarget", "version", RETARGET_VERSION)
	config.set_value("retarget", "source", ANIM_SOURCE)
	config.set_value("retarget", "skeleton_path", skel_path)
	config.set_value("retarget", "grip", library.get_meta("grip"))
	return config.save(manifest_path)


## Restore the manifest into the loaded library before validating or using it.
static func _load_retarget_manifest(library: AnimationLibrary, manifest_path: String) -> PackedStringArray:
	var errors := PackedStringArray()
	if library == null:
		errors.append("animation library is null")
		return errors
	var config := ConfigFile.new()
	var load_error := config.load(manifest_path)
	if load_error != OK:
		errors.append("retarget manifest '%s' could not be loaded: %s" % [manifest_path, error_string(load_error)])
		return errors
	if not config.has_section_key("retarget", "version"):
		errors.append("manifest has no retarget version")
	else:
		var version: Variant = config.get_value("retarget", "version", -1)
		if typeof(version) != TYPE_INT:
			errors.append("manifest has an invalid retarget version")
		else:
			library.set_meta("retarget_version", version)
	if not config.has_section_key("retarget", "source"):
		errors.append("manifest has no retarget source")
	else:
		var source: Variant = config.get_value("retarget", "source", "")
		if typeof(source) != TYPE_STRING or String(source).is_empty():
			errors.append("manifest has an invalid retarget source")
		else:
			library.set_meta("retarget_source", source)
	if not config.has_section_key("retarget", "skeleton_path"):
		errors.append("manifest has no target skeleton path")
	else:
		var skeleton_path: Variant = config.get_value("retarget", "skeleton_path", "")
		if typeof(skeleton_path) != TYPE_STRING or String(skeleton_path).is_empty():
			errors.append("manifest has an invalid target skeleton path")
		else:
			library.set_meta("skeleton_path", skeleton_path)
	if not config.has_section_key("retarget", "grip"):
		errors.append("manifest has no weapon grip transform")
	else:
		var grip: Variant = config.get_value("retarget", "grip", Transform3D.IDENTITY)
		if typeof(grip) != TYPE_TRANSFORM3D:
			errors.append("manifest has an invalid weapon grip transform")
		else:
			library.set_meta("grip", grip)
	return errors


## Builds a per-character material without mutating the shared tier resource.
## Low keeps its lightweight 1K albedo but uses the same PBR shader as High
## and Medium, avoiding a stylized lighting downgrade on mobile.
static func make_tier_material(c: String, t: String, team_color: Color) -> ShaderMaterial:
	var material: ShaderMaterial
	if t == "low":
		# Build Low directly so the legacy posterized material/texture is never loaded.
		material = ShaderMaterial.new()
		material.shader = SHADER
		var albedo_path := DIR + c + "/" + c + "_albedo_1k.png"
		var albedo := load(albedo_path) as Texture2D
		if albedo == null:
			push_error("MeshyRig: missing low-tier albedo '%s'." % albedo_path)
			return null
		material.set_shader_parameter("albedo_tex", albedo)
		material.set_shader_parameter("use_pbr_maps", false)
		material.set_shader_parameter("fallback_roughness", 0.72)
		material.set_shader_parameter("fallback_metallic", 0.35)
	else:
		var source := load(tier_material_path(c, t)) as ShaderMaterial
		if source == null:
			return null
		material = source.duplicate() as ShaderMaterial
	material.set_shader_parameter("team_color", team_color)
	return material


func setup(color: Color) -> void:
	_finger_rest_poses.clear()
	# The aim-up clip retargets badly onto these skeletons (the right hand
	# drops to the hip): looking up keeps the level aim pose; the weapon
	# still tilts.
	_aim_up = 0.0
	_color = color
	tier = "high" if full_detail else current_tier()
	if MIXAMO.has(character):
		_setup_mixamo()
		return
	_model = (load(rig_scene_path(character)) as PackedScene).instantiate()
	_model.rotation.y = PI  # faces +Z; Godot forward is -Z
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	var skin: Skin = load(finger_skin_path(character))
	_add_finger_bones(_skeleton, skin)
	_curl_hands()
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mi.mesh = load(tier_mesh_path(character, tier))
		mi.skin = skin
		_mat = make_tier_material(character, tier, color)
		if _mat == null:
			push_error("MeshyRig: missing material resources for '%s' tier '%s'." % [character, tier])
			continue
		mi.material_override = _mat
		if tier == "high":
			mi.lod_bias = HIGH_LOD_BIAS
	for a: AnimationPlayer in _model.find_children("*", "AnimationPlayer", true, false):
		a.queue_free()  # Meshy's rig-check clip; the tree drives the skeleton
	var library := _retarget_to(character, _skeleton, String(_model.get_path_to(_skeleton)))
	if library == null:
		push_error("MeshyRig: animation retargeting was stopped for character '%s'." % character)
		return
	_build_tree(library, MESHY_UPPER)


func _setup_mixamo() -> void:
	_model = (load(scene_path(character)) as PackedScene).instantiate()
	_model.rotation.y = PI
	_model.scale = Vector3.ONE * (1.8 / float(MIXAMO[character]))
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	for pair: Array in MIXAMO_RENAME:
		var bone := _skeleton.find_bone(pair[0])
		if bone >= 0:
			_skeleton.set_bone_name(bone, pair[1])
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		if mi.skin == null:
			continue
		# Named binds must follow the renamed bones (on a copy: the skin is shared).
		var skin: Skin = mi.skin.duplicate()
		for b in skin.get_bind_count():
			for pair: Array in MIXAMO_RENAME:
				if skin.get_bind_name(b) == StringName(pair[0]):
					skin.set_bind_name(b, pair[1])
					break
		mi.skin = skin
	for a: AnimationPlayer in _model.find_children("*", "AnimationPlayer", true, false):
		a.free()
	_curl_hands()
	var library := _retarget_to(character, _skeleton, String(_model.get_path_to(_skeleton)))
	if library == null:
		push_error("MeshyRig: animation retargeting was stopped for character '%s'." % character)
		return
	_build_tree(library, MESHY_UPPER)


## The animations don't move the fingers, so the curl goes into the finger
## bones' rests: the tree's pose resets then leave them curled, with nothing
## to redo each frame. Restore the original rests before changing the left-hand
## support curl for first person; otherwise repeated calls compound rotations.
func _curl_hands() -> void:
	if _finger_rest_poses.is_empty():
		for side: String in ["Right", "Left"]:
			for finger: String in GRIP_CURL:
				for joint in 3:
					var bone := _skeleton.find_bone("%sHand%s%d" % [side, finger, joint + 1])
					if bone >= 0:
						_finger_rest_poses[bone] = _skeleton.get_bone_rest(bone)
	for bone: int in _finger_rest_poses:
		_skeleton.set_bone_rest(bone, _finger_rest_poses[bone])
	_curl(_skeleton, "Right", GRIP_CURL)
	_curl(_skeleton, "Left", SUPPORT_CURL if _tree == null or _tree.active else FP_SUPPORT_CURL)


## `side`'s hand frame in its bone's space, from the finger bones: columns
## thumb side, fingers, palm normal. The auto-rig orients each character's
## hand bones differently (the Operative's palm faces about 140° from the
## Sentinel's), so no one axis is the palm for all of them.
static func _hand_frame(sk: Skeleton3D, side: String) -> Basis:
	var at := func(f: String) -> Vector3:
		return sk.get_bone_rest(sk.find_bone("%sHand%s1" % [side, f])).origin
	var fingers: Vector3 = (at.call("Index") + at.call("Middle") + at.call("Ring") + at.call("Pinky")).normalized()
	var thumb: Vector3 = at.call("Index") - at.call("Pinky")
	thumb = (thumb - fingers * thumb.dot(fingers)).normalized()
	# Mirrored hands: the right palm is thumb × fingers, the left fingers × thumb.
	var palm := thumb.cross(fingers) if side == "Right" else fingers.cross(thumb)
	return Basis(thumb, fingers, palm)


## Bends each joint of `side`'s fingers by `curl` degrees towards the palm:
## about the hand's knuckle line (the fingers' direction × the palm normal),
## the thumb about its own direction × the palm normal. The auto-rig's
## finger joints zigzag (the Spacer's point half into the palm), so one
## joint's own direction would bend it sideways. Set in the rest as well as
## the pose, so pose resets (the tree's each frame) keep it.
static func _curl(sk: Skeleton3D, side: String, curl: Dictionary) -> void:
	var frame := _hand_frame(sk, side)
	for finger: String in curl:
		for k in 3:
			var bone := sk.find_bone("%sHand%s%d" % [side, finger, k + 1])
			if bone < 0:
				continue
			var axis := frame.y.cross(frame.z)
			if finger == "Thumb":
				var next := sk.find_bone("%sHand%s%d" % [side, finger, k + 2])
				axis = sk.get_bone_rest(next if next >= 0 else bone).origin.normalized().cross(frame.z)
			var q := Quaternion(axis.normalized(), deg_to_rad(curl[finger][k]))
			var rest := sk.get_bone_rest(bone)
			sk.set_bone_rest(bone, Transform3D(Basis(q).scaled_local(rest.basis.get_scale()), rest.origin))
			sk.set_bone_pose_rotation(bone, q)


## First person: the arms are cut from the full mesh (the camera is
## centimetres from them), and the left hand cradles the fore-end
## (FP_SUPPORT_CURL).
func make_first_person() -> bool:
	if not MIXAMO.has(character):
		for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			mi.mesh = load(tier_mesh_path(character, "high"))
	var ok := super()
	_curl_hands()
	return ok


## Adds the skin's binds that `sk` lacks as bones: "<Side>Hand<Finger><n>",
## parented to joint n-1 (the first to the hand). Rests come from the bind
## poses: parent bind × child bind⁻¹.
static func _add_finger_bones(sk: Skeleton3D, skin: Skin) -> void:
	var poses := {}
	for b in skin.get_bind_count():
		poses[String(skin.get_bind_name(b))] = skin.get_bind_pose(b)
	for b in skin.get_bind_count():
		var name := String(skin.get_bind_name(b))
		if sk.find_bone(name) >= 0:
			continue
		var n := name.right(1).to_int()
		var parent := name.left(-1) + str(n - 1) if n > 1 else name.left(name.find("Hand") + 4)
		var bone := sk.add_bone(name)
		sk.set_bone_parent(bone, sk.find_bone(parent))
		sk.set_bone_rest(bone, poses[parent] * (poses[name] as Transform3D).affine_inverse())
	sk.reset_bone_poses()


func head_position() -> Vector3:
	return super() + Vector3(0.0, 0.0, FP_FORWARD.get(character, 0.0))


func _fp_hand_scale() -> float:
	return FP_HAND_SCALES.get(character, super())


func _max_pull_back() -> float:
	return PULL_BACK.get(character, super())


func _grip_local() -> Transform3D:
	return _grips[character]


## First person: the palm against the handle, fingers curled round it
## (GRIP_CURL), in this character's hand frames.
func _fp_hand() -> Array:
	var h := _hand_frame(_skeleton, "Right")
	var l := _hand_frame(_skeleton, "Left")
	var scale := 0.01 if MIXAMO.has(character) else 1.0
	return [h.y, h.z, h * FP_PALM_CENTRE * scale, Basis(-l.x, l.y, l.z), l * FP_PALM_CENTRE * scale]


func _arm_chains() -> Array:
	return [["RightArm", "RightForeArm", "RightHand"], ["LeftArm", "LeftForeArm", "LeftHand"]]


## Meshy characters keep their native Mixamo bone names; map the directional
## gait generator to those actual bones instead of ArmoredRig's mannequin names.
func _leg_bones() -> Dictionary:
	return {
		"hips": "Hips",
		"legs": [["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase"],
				["RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]],
	}


func _chest_bone() -> String:
	return "Spine"


func _grip_scale() -> float:
	return MESHY_GRIP_SCALE


func _apply_emission() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter("glow", _glow)
	_mat.set_shader_parameter("flash", _flash)


## The animation-library clips for `target` (`c`'s skeleton, reached from the
## model root by `skel_path`), baked at SAMPLE_FPS unless already baked to
## anims_path (`rebake` ignores that file).
static func _retarget_to(c: String, target: Skeleton3D, skel_path: String, rebake := false) -> AnimationLibrary:
	var target_errors := _target_skeleton_errors(target)
	if not target_errors.is_empty():
		push_error("MeshyRig: invalid target skeleton for '%s': %s" % [c, "; ".join(target_errors)])
		return null
	if _libraries.has(c):
		return _libraries[c]
	# Reuse a validated per-user cache after the initial retarget or legacy-resource fallback.
	var cached := retarget_cache_path(c) if CORE_CHARACTERS.has(c) else "user://hero_anims_v1_%s.res" % c
	if not rebake and (CORE_CHARACTERS.has(c) or MIXAMO.has(c)) and ResourceLoader.exists(cached):
		var saved := load(cached) as AnimationLibrary
		var saved_errors := PackedStringArray()
		if CORE_CHARACTERS.has(c):
			saved_errors.append_array(_load_retarget_manifest(saved, retarget_cache_manifest_path(c)))
		saved_errors.append_array(_animation_library_errors(saved, skel_path, CORE_CHARACTERS.has(c)))
		if saved_errors.is_empty():
			_grips[c] = saved.get_meta("grip")
			_libraries[c] = saved
			return saved
		push_warning("MeshyRig: ignoring invalid retarget cache '%s': %s" % [cached, "; ".join(saved_errors)])
	if not rebake and ResourceLoader.exists(anims_path(c)):
		var baked := load(anims_path(c)) as AnimationLibrary
		var baked_errors := PackedStringArray()
		if CORE_CHARACTERS.has(c):
			baked_errors.append_array(_load_retarget_manifest(baked, baked_retarget_manifest_path(c)))
		baked_errors.append_array(_animation_library_errors(baked, skel_path, CORE_CHARACTERS.has(c)))
		if baked_errors.is_empty():
			_grips[c] = baked.get_meta("grip")
			_libraries[c] = baked
			return baked
		push_warning("MeshyRig: ignoring invalid baked animation library '%s': %s" % [anims_path(c), "; ".join(baked_errors)])
	var source_scene := load(ANIM_SOURCE) as PackedScene
	if source_scene == null:
		push_error("MeshyRig: missing animation source scene '%s'." % ANIM_SOURCE)
		return null
	var src: Node = source_scene.instantiate()
	var source_players := src.find_children("*", "AnimationPlayer", true, false)
	var source_skeletons := src.find_children("*", "Skeleton3D", true, false)
	if source_players.is_empty() or source_skeletons.is_empty():
		push_error("MeshyRig: animation source '%s' has no AnimationPlayer or Skeleton3D." % ANIM_SOURCE)
		src.free()
		return null
	var src_player := source_players[0] as AnimationPlayer
	var src_skel := source_skeletons[0] as Skeleton3D
	var source_errors := _source_skeleton_errors(src_skel)
	if not source_errors.is_empty():
		push_error("MeshyRig: invalid animation source skeleton: %s" % "; ".join(source_errors))
		src.free()
		return null
	var src_rest := _global_rests(src_skel)
	var dst_rest := _global_rests(target)
	var sb := func(n: String) -> int: return src_skel.find_bone(n)
	var tb := func(n: String) -> int: return target.find_bone(BONE_MAP[n])
	# Per-bone rest correction: turns this skeleton's bone direction into the
	# source's (A-pose arms to T-pose), so source-rest maps to target T-pose.
	var fix := {}
	for s: String in BONE_MAP:
		if CHAIN.has(s):
			var a: Vector3 = src_rest[sb.call(CHAIN[s])].origin - src_rest[sb.call(s)].origin
			var b: Vector3 = dst_rest[tb.call(CHAIN[s])].origin - dst_rest[tb.call(s)].origin
			fix[s] = Quaternion(b.normalized(), a.normalized())
	for s: String in BONE_MAP:
		if not fix.has(s):
			fix[s] = fix[MAPPED_PARENTS[s]]
	var hips_ratio: float = dst_rest[tb.call("pelvis")].origin.y / src_rest[sb.call("pelvis")].origin.y
	# The weapon grip, carried into this skeleton's hand space.
	var hand_fix: Basis = dst_rest[tb.call("hand_r")].basis.orthonormalized().inverse() \
			* Basis(fix["hand_r"]).inverse() * src_rest[sb.call("hand_r")].basis.orthonormalized()
	var unit: float = 1.0 / (target.get_parent() as Node3D).scale.x if target.get_parent() is Node3D else 1.0
	_grips[c] = Transform3D(hand_fix * Basis.from_euler(GRIP_EULER) * (MESHY_GRIP_SCALE * unit), hand_fix * GRIP_OFFSET * unit)

	var library := AnimationLibrary.new()
	library.set_meta("grip", _grips[c])
	library.set_meta("retarget_version", RETARGET_VERSION)
	library.set_meta("skeleton_path", skel_path)
	library.set_meta("retarget_source", ANIM_SOURCE)
	for clip: String in CLIPS:
		if not src_player.has_animation(clip):
			continue
		var a: Animation = src_player.get_animation(clip)
		var tracks := {}  ## source bone index -> [rotation track, position track]
		for t in a.get_track_count():
			var bi := src_skel.find_bone(String(a.track_get_path(t).get_concatenated_subnames()))
			if bi < 0:
				continue
			if not tracks.has(bi):
				tracks[bi] = [-1, -1]
			if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				tracks[bi][0] = t
			elif a.track_get_type(t) == Animation.TYPE_POSITION_3D:
				tracks[bi][1] = t
		var out := Animation.new()
		out.length = a.length
		var out_rot := {}
		for s: String in BONE_MAP:
			var t := out.add_track(Animation.TYPE_ROTATION_3D)
			out.track_set_path(t, NodePath(skel_path + ":" + BONE_MAP[s]))
			out_rot[s] = t
		var hips_pos := out.add_track(Animation.TYPE_POSITION_3D)
		out.track_set_path(hips_pos, NodePath(skel_path + ":" + BONE_MAP["pelvis"]))
		var frames := maxi(ceili(a.length * SAMPLE_FPS), 1)
		for f in frames + 1:
			var time := minf(f / SAMPLE_FPS, a.length)
			var pose := _sample_globals(src_skel, a, tracks, time)
			var dst_global := {}
			for s: String in BONE_MAP:
				var i: int = sb.call(s)
				var delta: Basis = pose[i].basis.orthonormalized() * src_rest[i].basis.orthonormalized().inverse()
				dst_global[s] = delta * Basis(fix[s]) * dst_rest[tb.call(s)].basis.orthonormalized()
			for s: String in BONE_MAP:
				var parent := target.get_bone_parent(tb.call(s))
				var parent_basis: Basis = _animated_bone_global_basis(target, parent, dst_global) if parent >= 0 else Basis.IDENTITY.orthonormalized()
				out.rotation_track_insert_key(out_rot[s], time, (parent_basis.inverse() * dst_global[s]).get_rotation_quaternion())
			var i_p: int = sb.call("pelvis")
			var hips: Vector3 = dst_rest[tb.call("pelvis")].origin + (pose[i_p].origin - src_rest[i_p].origin) * hips_ratio
			out.position_track_insert_key(hips_pos, time, hips)
		if clip in LOOPING:
			out.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(clip, out)
	src.free()
	var library_errors := _animation_library_errors(library, skel_path, CORE_CHARACTERS.has(c))
	if not library_errors.is_empty():
		push_error("MeshyRig: generated animation library for '%s' is incomplete: %s" % [c, "; ".join(library_errors)])
		return null
	if CORE_CHARACTERS.has(c) or MIXAMO.has(c):
		var save_error := ResourceSaver.save(library, cached)
		if save_error != OK:
			push_warning("MeshyRig: could not save retarget cache '%s': %s" % [cached, error_string(save_error)])
		elif CORE_CHARACTERS.has(c):
			var manifest_error := _save_retarget_manifest(library, skel_path, retarget_cache_manifest_path(c))
			if manifest_error != OK:
				push_warning("MeshyRig: could not save retarget cache manifest '%s': %s" % [retarget_cache_manifest_path(c), error_string(manifest_error)])
	_libraries[c] = library
	return library


## Reject a cache or baked library unless every runtime clip and the weapon grip
## transform are present and usable before the AnimationTree consumes them.
static func _animation_library_errors(library: AnimationLibrary, expected_skeleton_path: String = "", require_retarget_metadata: bool = true) -> PackedStringArray:
	var errors := PackedStringArray()
	if library == null:
		errors.append("resource is not an AnimationLibrary")
		return errors
	if require_retarget_metadata:
		if not library.has_meta("retarget_version") or typeof(library.get_meta("retarget_version")) != TYPE_INT:
			errors.append("missing or invalid retarget_version metadata")
		elif int(library.get_meta("retarget_version")) != RETARGET_VERSION:
			errors.append("retarget version %d does not match current version %d" % [int(library.get_meta("retarget_version")), RETARGET_VERSION])
		if not library.has_meta("retarget_source") or typeof(library.get_meta("retarget_source")) != TYPE_STRING:
			errors.append("missing or invalid retarget_source metadata")
		elif String(library.get_meta("retarget_source")) != ANIM_SOURCE:
			errors.append("retarget source does not match '%s'" % ANIM_SOURCE)
		if expected_skeleton_path != "":
			if not library.has_meta("skeleton_path") or typeof(library.get_meta("skeleton_path")) != TYPE_STRING:
				errors.append("missing or invalid skeleton_path metadata")
			elif String(library.get_meta("skeleton_path")) != expected_skeleton_path:
				errors.append("skeleton path '%s' does not match '%s'" % [String(library.get_meta("skeleton_path")), expected_skeleton_path])
	for clip: String in ArmoredRig.CLIPS:
		if not library.has_animation(clip):
			errors.append("missing required animation '%s'" % clip)
	if not library.has_meta("grip") or typeof(library.get_meta("grip")) != TYPE_TRANSFORM3D:
		errors.append("missing or invalid grip Transform3D metadata")
	else:
		var grip: Transform3D = library.get_meta("grip")
		if not grip.origin.is_finite() or not grip.basis.is_finite() or absf(grip.basis.determinant()) < 1e-8:
			errors.append("grip Transform3D contains a non-finite or singular transform")
	return errors


## Validate every destination bone and rest segment before reading mapped
## indices or returning a cached library for this character.
static func _target_skeleton_errors(target: Skeleton3D) -> PackedStringArray:
	var errors := PackedStringArray()
	if target == null:
		errors.append("target Skeleton3D is null")
		return errors
	var seen := {}
	for source_name: String in BONE_MAP:
		var target_name: String = BONE_MAP[source_name]
		if seen.has(target_name):
			errors.append("multiple source bones map to target '%s'" % target_name)
		seen[target_name] = true
		var bone := target.find_bone(target_name)
		if bone < 0:
			errors.append("missing target bone '%s' (source '%s')" % [target_name, source_name])
			continue
		var rest := target.get_bone_global_rest(bone)
		if not rest.origin.is_finite() or not rest.basis.is_finite() or absf(rest.basis.determinant()) < 1e-8:
			errors.append("invalid global rest transform for target bone '%s'" % target_name)
		if CHAIN.has(source_name):
			var child_name: String = BONE_MAP.get(CHAIN[source_name], "")
			var child := target.find_bone(child_name)
			if child < 0:
				continue
			var direction := target.get_bone_global_rest(child).origin - rest.origin
			if not direction.is_finite() or direction.length_squared() < 1e-8:
				errors.append("degenerate rest segment '%s' -> '%s'" % [target_name, child_name])
	errors.append_array(_mapped_parent_errors(target, BONE_MAP, "target"))
	var pelvis := target.find_bone(BONE_MAP["pelvis"])
	if pelvis >= 0:
		var pelvis_y := target.get_bone_global_rest(pelvis).origin.y
		if not is_finite(pelvis_y) or absf(pelvis_y) < 1e-6:
			errors.append("target pelvis rest height is zero or non-finite")
	return errors


## The source rest map also drives the per-bone correction. A missing parent
## on a leaf bone would otherwise index the correction dictionary with no key.
static func _source_skeleton_errors(source: Skeleton3D) -> PackedStringArray:
	var errors := PackedStringArray()
	if source == null:
		errors.append("source Skeleton3D is null")
		return errors
	for source_name: String in BONE_MAP:
		var bone := source.find_bone(source_name)
		if bone < 0:
			errors.append("missing source bone '%s'" % source_name)
			continue
		var rest := source.get_bone_global_rest(bone)
		if not rest.origin.is_finite() or not rest.basis.is_finite() or absf(rest.basis.determinant()) < 1e-8:
			errors.append("invalid global rest transform for source bone '%s'" % source_name)
		if CHAIN.has(source_name):
			var child_name: String = CHAIN[source_name]
			var child := source.find_bone(child_name)
			if child < 0:
				errors.append("missing source chain bone '%s'" % child_name)
				continue
			var direction := source.get_bone_global_rest(child).origin - rest.origin
			if not direction.is_finite() or direction.length_squared() < 1e-8:
				errors.append("degenerate source rest segment '%s' -> '%s'" % [source_name, child_name])
	var source_map := {}
	for source_name: String in BONE_MAP:
		source_map[source_name] = source_name
	errors.append_array(_mapped_parent_errors(source, source_map, "source"))
	var pelvis := source.find_bone("pelvis")
	if pelvis >= 0:
		var pelvis_y := source.get_bone_global_rest(pelvis).origin.y
		if not is_finite(pelvis_y) or absf(pelvis_y) < 1e-6:
			errors.append("source pelvis rest height is zero or non-finite")
	return errors


## Validate mapped ancestry while allowing unmapped helper/twist bones between
## mapped joints. The nearest mapped ancestor must match the declared chain.
static func _mapped_parent_errors(skeleton: Skeleton3D, mapped_names: Dictionary, rig_label: String) -> PackedStringArray:
	var errors := PackedStringArray()
	var mapped_source_by_name := {}
	for source_name: String in mapped_names:
		mapped_source_by_name[String(mapped_names[source_name])] = source_name
		if source_name != "pelvis" and not MAPPED_PARENTS.has(source_name):
			errors.append("%s mapped bone '%s' has no declared parent" % [rig_label, source_name])
	for child_source: String in MAPPED_PARENTS:
		var parent_source: String = String(MAPPED_PARENTS[child_source])
		var parent_name: String = String(mapped_names.get(parent_source, ""))
		var child_name: String = String(mapped_names.get(child_source, ""))
		if parent_name.is_empty() or child_name.is_empty():
			errors.append("%s chain map is incomplete for '%s' -> '%s'" % [rig_label, parent_source, child_source])
			continue
		var parent := skeleton.find_bone(parent_name)
		var child := skeleton.find_bone(child_name)
		if parent < 0 or child < 0:
			continue
		var ancestor := skeleton.get_bone_parent(child)
		var nearest_mapped_ancestor := ""
		while ancestor >= 0:
			var ancestor_name: String = skeleton.get_bone_name(ancestor)
			if mapped_source_by_name.has(ancestor_name):
				nearest_mapped_ancestor = String(mapped_source_by_name[ancestor_name])
				break
			var helper_rest := skeleton.get_bone_rest(ancestor)
			if not helper_rest.origin.is_finite() or not helper_rest.basis.is_finite() or absf(helper_rest.basis.determinant()) < 1e-8:
				errors.append("%s helper bone '%s' has an invalid rest transform" % [rig_label, ancestor_name])
			ancestor = skeleton.get_bone_parent(ancestor)
		if nearest_mapped_ancestor != parent_source:
			errors.append("%s topology mismatch: '%s' must descend from mapped bone '%s'; nearest mapped ancestor is '%s'" % [
					rig_label, child_name, parent_name, nearest_mapped_ancestor if not nearest_mapped_ancestor.is_empty() else "<none>"])
	return errors


## Resolve the animated global basis of a mapped bone's actual parent.
## Unmapped helper/twist bones inherit the animated basis of their nearest
## mapped ancestor multiplied by each helper's local rest basis.
static func _animated_bone_global_basis(skeleton: Skeleton3D, bone_index: int, mapped_global: Dictionary) -> Basis:
	var source_name := _source_of(skeleton.get_bone_name(bone_index))
	if source_name != "" and mapped_global.has(source_name):
		return mapped_global[source_name]
	var local_basis := skeleton.get_bone_rest(bone_index).basis
	var parent := skeleton.get_bone_parent(bone_index)
	if parent < 0:
		return local_basis
	return _animated_bone_global_basis(skeleton, parent, mapped_global) * local_basis


static func _source_of(target_bone: String) -> String:
	for s: String in BONE_MAP:
		if BONE_MAP[s] == target_bone:
			return s
	return ""


static func _global_rests(sk: Skeleton3D) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for b in sk.get_bone_count():
		out.append(sk.get_bone_global_rest(b))
	return out


## Skeleton-space transforms of every source bone at `time`.
static func _sample_globals(sk: Skeleton3D, a: Animation, tracks: Dictionary, time: float) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	out.resize(sk.get_bone_count())
	var done := PackedByteArray()
	done.resize(sk.get_bone_count())
	for b in sk.get_bone_count():
		_resolve(sk, a, tracks, time, b, out, done)
	return out


static func _resolve(sk: Skeleton3D, a: Animation, tracks: Dictionary, time: float, b: int,
		out: Array[Transform3D], done: PackedByteArray) -> void:
	if done[b]:
		return
	var local := sk.get_bone_rest(b)
	if tracks.has(b):
		var rot: int = tracks[b][0]
		var pos: int = tracks[b][1]
		var scale := local.basis.get_scale()
		var q := local.basis.get_rotation_quaternion() if rot < 0 else a.rotation_track_interpolate(rot, time)
		local.basis = Basis(q).scaled(scale)
		if pos >= 0:
			local.origin = a.position_track_interpolate(pos, time)
	var parent := sk.get_bone_parent(b)
	if parent >= 0:
		_resolve(sk, a, tracks, time, parent, out, done)
		local = out[parent] * local
	out[b] = local
	done[b] = 1
