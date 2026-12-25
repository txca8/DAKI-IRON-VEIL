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
const CORE_CHARACTERS := ["sentinel", "vanguard", "operative", "spacer"]
const MANTLE_SOURCE := "res://art/animations/generated/ual2_safety_vault_cc0_importfix.glb"
const MANTLE_SOURCE_CLIP := "SafetyVault"
const MANTLE_CACHE_VERSION := 2
const SHADER := preload("res://presentation/characters/meshy_character.gdshader")
## Quality tiers (Settings preset "detail"), each its own mesh and
## material baked from the one source model (tools/bake_character_tiers.gd):
## high = full mesh, 2K PBR textures; medium = half the triangles, 1K
## textures; low = a quarter, one 1K albedo with scalar PBR values.
const TIERS := ["high", "medium", "low"]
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
## Direct parent relationships observed in the four supplied core-character GLBs.
## Kept separate from CHAIN because the clavicles branch directly from the chest.
const PARENT := {
	"spine_01": "pelvis", "spine_02": "spine_01", "spine_03": "spine_02", "neck_01": "spine_03", "Head": "neck_01",
	"clavicle_l": "spine_03", "upperarm_l": "clavicle_l", "lowerarm_l": "upperarm_l", "hand_l": "lowerarm_l",
	"clavicle_r": "spine_03", "upperarm_r": "clavicle_r", "lowerarm_r": "upperarm_r", "hand_r": "lowerarm_r",
	"thigh_l": "pelvis", "calf_l": "thigh_l", "foot_l": "calf_l", "ball_l": "foot_l",
	"thigh_r": "pelvis", "calf_r": "thigh_r", "foot_r": "calf_r", "ball_r": "foot_r",
}
const MESHY_UPPER := ["Spine01", "Spine", "neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand"]
const SAMPLE_FPS := 30.0
## Increment whenever retarget sampling, mapping, rest correction, or grip math changes.
const RETARGET_CACHE_VERSION := 3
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
var _setup_ready := false
var _setup_error := ""


func _init(p_character: String = "sentinel") -> void:
	character = p_character


## Every file the selectable characters load, for loading ahead of a match.
static func paths() -> PackedStringArray:
	var out := PackedStringArray()
	var selected_tier := current_tier()
	for c: String in CharacterRig.SELECTABLE:
		if MIXAMO.has(c):
			out.append(scene_path(c))
			continue
		out.append(rig_scene_path(c))
		out.append_array(tier_mesh_preload_paths(c, selected_tier))
		out.append_array([tier_appearance_preload_path(c, selected_tier), finger_skin_path(c), anims_path(c)])
	return out


## First-person arms always switch to the full High mesh, even when the body
## uses Low or Medium; preload both resources before the match starts.
static func tier_mesh_preload_paths(c: String, t: String) -> PackedStringArray:
	var out := PackedStringArray([tier_mesh_path(c, t)])
	if t != "high":
		out.append(tier_mesh_path(c, "high"))
	return out


## Preload the exact appearance resource used by make_tier_material().
## Low builds its PBR material at runtime and needs only the 1K albedo;
## its legacy *_mat_low.tres is intentionally not part of the live path.
static func tier_appearance_preload_path(c: String, t: String) -> String:
	if t == "low":
		return DIR + c + "/" + c + "_albedo_1k.png"
	return tier_material_path(c, t)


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

## Preferred tier first, then progressively safer available tiers.
static func _tier_fallback_order(preferred: String) -> PackedStringArray:
	var out := PackedStringArray()
	for candidate: String in [preferred, "medium", "high", "low"]:
		if TIERS.has(candidate) and not out.has(candidate):
			out.append(candidate)
	return out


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
	_setup_ready = false
	_setup_error = ""
	_finger_rest_poses.clear()
	_aim_up = 0.0
	_color = color
	tier = "high" if full_detail else current_tier()
	if MIXAMO.has(character):
		_setup_mixamo()
		return
	if not CORE_CHARACTERS.has(character):
		_fail_setup("unsupported Meshy character '%s'" % character)
		return
	if is_instance_valid(_model):
		if _model.get_parent() == self:
			remove_child(_model)
		_model.free()
	_model = null
	_skeleton = null
	_tree = null
	_hold = null
	_mat = null
	var rig_path := rig_scene_path(character)
	var rig_scene := load(rig_path) as PackedScene
	if rig_scene == null:
		_fail_setup("missing or invalid rig scene '%s'" % rig_path)
		return
	_model = rig_scene.instantiate() as Node3D
	if _model == null:
		_fail_setup("rig scene '%s' did not instantiate a Node3D root" % rig_path)
		return
	var skeletons := _model.find_children("*", "Skeleton3D", true, false)
	if skeletons.size() != 1:
		_fail_setup("expected exactly one Skeleton3D in '%s', found %d" % [rig_path, skeletons.size()])
		return
	_skeleton = skeletons[0] as Skeleton3D
	var skin_path := finger_skin_path(character)
	var skin := load(skin_path) as Skin
	var finger_errors := _finger_skin_errors(_skeleton, skin)
	if not finger_errors.is_empty():
		_fail_setup("invalid finger/body Skin '%s': %s" % [skin_path, "; ".join(finger_errors)])
		return
	if not _add_finger_bones(_skeleton, skin):
		_fail_setup("failed to add validated finger bones from '%s'" % skin_path)
		return
	var meshes := _model.find_children("*", "MeshInstance3D", true, false)
	if meshes.size() != 1:
		_fail_setup("expected exactly one skinned MeshInstance3D for '%s', found %d" % [character, meshes.size()])
		return
	var mesh_instance := meshes[0] as MeshInstance3D
	# A device may not contain the preferred quality tier (for example, an
	# Android export can omit the High material). Select the first complete
	# mesh/material pair instead of discarding the entire character.
	var tier_mesh: Mesh
	for candidate_tier: String in _tier_fallback_order(tier):
		var candidate_mesh_path := tier_mesh_path(character, candidate_tier)
		var candidate_appearance_path := tier_appearance_preload_path(character, candidate_tier)
		if not ResourceLoader.exists(candidate_mesh_path) or not ResourceLoader.exists(candidate_appearance_path):
			continue
		var candidate_mesh := load(candidate_mesh_path) as Mesh
		if candidate_mesh == null:
			continue
		var candidate_material := make_tier_material(character, candidate_tier, color)
		if candidate_material == null:
			continue
		tier = candidate_tier
		tier_mesh = candidate_mesh
		_mat = candidate_material
		break
	if tier_mesh == null or _mat == null:
		_fail_setup("no complete mesh/material tier is available for '%s' (requested '%s')" % [character, tier])
		return
	mesh_instance.mesh = tier_mesh
	mesh_instance.skin = skin
	mesh_instance.material_override = _mat
	mesh_instance.visible = true
	if tier == "high":
		mesh_instance.lod_bias = HIGH_LOD_BIAS
	_model.rotation.y = PI
	_model.visible = true
	add_child(_model)
	# The body is a valid visual independently of animation. Commit it before
	# loading/building animation so an animation-resource failure cannot hide
	# every player and bot on the device.
	_setup_ready = true
	_curl_hands()
	for animation_player: AnimationPlayer in _model.find_children("*", "AnimationPlayer", true, false):
		animation_player.queue_free()
	var library := _retarget_to(character, _skeleton, String(_model.get_path_to(_skeleton)))
	if library == null:
		push_warning("MeshyRig: animation setup unavailable for '%s'; keeping its visible static body." % character)
		return
	_build_tree(library, MESHY_UPPER)
	if _tree == null or _hold == null or not is_instance_valid(_tree) or not is_instance_valid(_hold):
		push_warning("MeshyRig: animation/weapon modifier unavailable for '%s'; keeping its visible body." % character)
		return


## Roll back the incomplete, unattached character model and retain a readable
## failure reason. Callers can choose a fallback without touching a null rig.
func _fail_setup(reason: String) -> void:
	_setup_ready = false
	_setup_error = reason
	push_error("MeshyRig: setup failed for '%s': %s" % [character, reason])
	if is_instance_valid(_model):
		if _model.get_parent() == self:
			remove_child(_model)
		_model.free()
	_model = null
	_skeleton = null
	_tree = null
	_hold = null
	_mat = null
	_finger_rest_poses.clear()


## Core characters become ready only after their complete rig, animation tree,
## and weapon modifier have been committed. Secondary Meshy characters retain
## their previous setup contract and remain outside this phase's audit scope.
func is_setup_ready() -> bool:
	if CORE_CHARACTERS.has(character):
		if not _setup_ready or not is_instance_valid(_model) or not is_instance_valid(_skeleton):
			return false
		for mesh_instance: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			if mesh_instance.visible and mesh_instance.mesh != null and mesh_instance.skin != null:
				return true
		return false
	return MIXAMO.has(character)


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


## Open the first-person fingers during a vault, then restore their weapon
## grip curls when first-person IK resumes.
func set_first_person_mantle(active: bool) -> void:
	if (CORE_CHARACTERS.has(character) and not is_setup_ready()) or not has_first_person_mantle() or _skeleton == null:
		return
	super.set_first_person_mantle(active)
	if _finger_rest_poses.is_empty():
		return
	if active:
		for bone: int in _finger_rest_poses:
			var rest: Transform3D = _finger_rest_poses[bone]
			_skeleton.set_bone_rest(bone, rest)
			_skeleton.set_bone_pose_rotation(bone, rest.basis.get_rotation_quaternion())
	else:
		_curl_hands()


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


## Convert a hand-local curl axis into the local frame of the finger's
## parent bone. Finger joints have independent rest orientations; applying a
## hand-space axis directly to every joint bends later joints around the wrong
## axes whenever a parent finger bone is rotated.
static func _axis_in_rest_frame(hand_frame: Basis, parent_frame: Basis, axis_hand: Vector3) -> Vector3:
	if absf(hand_frame.determinant()) < 1e-8 or absf(parent_frame.determinant()) < 1e-8:
		return Vector3.ZERO
	return (parent_frame.orthonormalized().inverse() * hand_frame.orthonormalized() * axis_hand).normalized()


static func _axis_in_hand_parent(sk: Skeleton3D, hand_bone: int, parent_bone: int, axis_hand: Vector3) -> Vector3:
	if sk == null or hand_bone < 0 or parent_bone < 0:
		return Vector3.ZERO
	var hand_frame := sk.get_bone_global_rest(hand_bone).basis.orthonormalized()
	var parent_frame := sk.get_bone_global_rest(parent_bone).basis.orthonormalized()
	return _axis_in_rest_frame(hand_frame, parent_frame, axis_hand)


## Capture every finger parent frame before any joint rest is changed. Updating
## an earlier phalanx changes the computed global rest of its descendants;
## using those mutated frames would make later curl axes depend on loop order.
static func _finger_parent_rest_frames(sk: Skeleton3D, side: String, curl: Dictionary) -> Dictionary:
	var frames := {}
	if sk == null:
		return frames
	for finger: String in curl:
		for joint in 3:
			var bone := sk.find_bone("%sHand%s%d" % [side, finger, joint + 1])
			if bone < 0:
				continue
			var parent := sk.get_bone_parent(bone)
			if parent >= 0 and not frames.has(parent):
				frames[parent] = sk.get_bone_global_rest(parent).basis.orthonormalized()
	return frames


## Thumb joints follow a separate angled chain. Derive each segment direction
## in hand space from global rest positions, not from a child-local offset.
static func _thumb_axis_in_hand(sk: Skeleton3D, hand_bone: int, bone: int, adjacent: int, use_child: bool,
		palm_normal: Vector3) -> Vector3:
	if sk == null or hand_bone < 0 or bone < 0 or adjacent < 0:
		return Vector3.ZERO
	var current := sk.get_bone_global_rest(bone).origin
	var other := sk.get_bone_global_rest(adjacent).origin
	var direction_skeleton := other - current if use_child else current - other
	var hand_frame := sk.get_bone_global_rest(hand_bone).basis.orthonormalized()
	var direction_hand := (hand_frame.inverse() * direction_skeleton).normalized()
	return direction_hand.cross(palm_normal).normalized()


## Bends each joint of side's fingers towards the palm. The bend axis is
## derived in hand space, then transformed into each joint's actual parent
## frame before writing its rest and pose rotations.
static func _curl(sk: Skeleton3D, side: String, curl: Dictionary) -> void:
	var hand_bone := sk.find_bone("%sHand" % side)
	if hand_bone < 0:
		return
	var frame := _hand_frame(sk, side)
	var hand_bone_frame := sk.get_bone_global_rest(hand_bone).basis.orthonormalized()
	# All parent frames must be captured before the first phalanx is curled.
	# Skeleton3D global rests are hierarchical, so editing joint 1 changes the
	# computed rest frame of joints 2/3 even though their local rests are intact.
	var parent_rest_frames := _finger_parent_rest_frames(sk, side, curl)
	# Snapshot thumb axes before changing any joint rest; otherwise each later
	# segment would be measured from a parent already curled in this same pass.
	var thumb_axes: Array[Vector3] = []
	for k in 3:
		var thumb_bone := sk.find_bone("%sHandThumb%d" % [side, k + 1])
		var adjacent_name := "%sHandThumb%d" % [side, k + 2] if k < 2 else "%sHandThumb%d" % [side, k]
		var adjacent := sk.find_bone(adjacent_name)
		thumb_axes.append(_thumb_axis_in_hand(sk, hand_bone, thumb_bone, adjacent, k < 2, frame.z))
	for finger: String in curl:
		for k in 3:
			var bone := sk.find_bone("%sHand%s%d" % [side, finger, k + 1])
			if bone < 0:
				continue
			var parent := sk.get_bone_parent(bone)
			var axis_hand := frame.y.cross(frame.z).normalized()
			if finger == "Thumb":
				axis_hand = thumb_axes[k]
			if not parent_rest_frames.has(parent):
				continue
			var axis_parent := _axis_in_rest_frame(hand_bone_frame, parent_rest_frames[parent], axis_hand)
			if axis_parent.length_squared() < 1e-8:
				continue
			var q := Quaternion(axis_parent, deg_to_rad(curl[finger][k]))
			var rest := sk.get_bone_rest(bone)
			sk.set_bone_rest(bone, Transform3D(Basis(q).scaled_local(rest.basis.get_scale()), rest.origin))
			sk.set_bone_pose_rotation(bone, q)


## First person: the arms are cut from the full mesh (the camera is
## centimetres from them), and the left hand cradles the fore-end
## (FP_SUPPORT_CURL).
func make_first_person() -> bool:
	if CORE_CHARACTERS.has(character) and not is_setup_ready():
		return false
	if _model == null or _skeleton == null or _tree == null:
		return false
	if not MIXAMO.has(character):
		var meshes := _model.find_children("*", "MeshInstance3D", true, false)
		if meshes.size() != 1:
			return false
		var mesh_instance := meshes[0] as MeshInstance3D
		var original_mesh := mesh_instance.mesh
		var high_mesh_path := tier_mesh_path(character, "high")
		var high_mesh := load(high_mesh_path) as Mesh
		if high_mesh == null:
			push_error("MeshyRig: cannot build first-person arms; missing High mesh '%s'." % high_mesh_path)
			return false
		mesh_instance.mesh = high_mesh
		if not super():
			mesh_instance.mesh = original_mesh
			return false
	else:
		if not super():
			return false
	_curl_hands()
	return true


## Adds the skin's binds that `sk` lacks as bones: "<Side>Hand<Finger><n>",
## parented to joint n-1 (the first to the hand). Rests come from the bind
## poses: parent bind × child bind⁻¹.
static func _finger_skin_errors(sk: Skeleton3D, skin: Skin) -> PackedStringArray:
	var errors := PackedStringArray()
	if sk == null:
		errors.append("target Skeleton3D is null")
		return errors
	if skin == null:
		errors.append("finger Skin resource is null or could not be loaded")
		return errors
	var bind_indices := {}
	for bind_index in skin.get_bind_count():
		var bind_name := String(skin.get_bind_name(bind_index))
		if bind_name.is_empty():
			errors.append("skin bind %d has an empty name" % bind_index)
			continue
		if bind_indices.has(bind_name):
			errors.append("duplicate skin bind '%s'" % bind_name)
			continue
		bind_indices[bind_name] = bind_index
		var bind_pose := skin.get_bind_pose(bind_index)
		if not bind_pose.origin.is_finite() or not bind_pose.basis.is_finite() \
				or absf(bind_pose.basis.determinant()) < 1e-8:
			errors.append("skin bind '%s' has a non-finite or singular pose" % bind_name)
	var expected_fingers := {}
	for side: String in ["Right", "Left"]:
		var hand_name := "%sHand" % side
		if sk.find_bone(hand_name) < 0:
			errors.append("target skeleton is missing hand bone '%s'" % hand_name)
		for finger: String in GRIP_CURL:
			for joint in 3:
				var name := "%sHand%s%d" % [side, finger, joint + 1]
				expected_fingers[name] = true
				if not bind_indices.has(name):
					errors.append("missing finger skin bind '%s'" % name)
					continue
				var parent := hand_name if joint == 0 else "%sHand%s%d" % [side, finger, joint]
				if joint == 0:
					if sk.find_bone(parent) < 0:
						errors.append("finger bind '%s' has no target parent '%s'" % [name, parent])
				elif not bind_indices.has(parent):
					errors.append("finger bind '%s' is missing parent bind '%s'" % [name, parent])
				elif int(bind_indices[parent]) >= int(bind_indices[name]):
					errors.append("finger parent bind '%s' must precede '%s'" % [parent, name])
	# This Skin is assigned to the full character mesh, not only the added fingers.
	# Missing a mapped body bind can leave body vertices unweighted or deformed
	# against an incomplete skeleton even when all 30 finger binds are present.
	for source_name: String in BONE_MAP:
		var target_name: String = BONE_MAP[source_name]
		if not bind_indices.has(target_name):
			errors.append("missing mapped body skin bind '%s' (source '%s')" % [target_name, source_name])
	for bind_name: String in bind_indices:
		if sk.find_bone(bind_name) < 0 and not expected_fingers.has(bind_name):
			errors.append("unexpected non-finger skin bind '%s'" % bind_name)
	return errors


static func _add_finger_bones(sk: Skeleton3D, skin: Skin) -> bool:
	var errors := _finger_skin_errors(sk, skin)
	if not errors.is_empty():
		push_error("MeshyRig: refusing to add invalid finger bones: %s" % "; ".join(errors))
		return false
	var poses := {}
	for b in skin.get_bind_count():
		poses[String(skin.get_bind_name(b))] = skin.get_bind_pose(b)
	for b in skin.get_bind_count():
		var name := String(skin.get_bind_name(b))
		if sk.find_bone(name) >= 0:
			continue
		var n := name.right(1).to_int()
		var parent := name.left(-1) + str(n - 1) if n > 1 else name.left(name.find("Hand") + 4)
		var parent_bone := sk.find_bone(parent)
		if parent_bone < 0 or not poses.has(parent) or not poses.has(name):
			push_error("MeshyRig: cannot resolve finger bind hierarchy '%s' -> '%s'." % [parent, name])
			return false
		var bone := sk.add_bone(name)
		if bone < 0:
			push_error("MeshyRig: Skeleton3D rejected finger bone '%s'." % name)
			return false
		sk.set_bone_parent(bone, parent_bone)
		sk.set_bone_rest(bone, poses[parent] * (poses[name] as Transform3D).affine_inverse())
	sk.reset_bone_poses()
	return true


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
## Return an in-memory retarget cache only when it still matches this rig's
## skeleton path and passes the same structural checks as disk caches.
static func _take_cached_library(c: String, skel_path: String, rebake := false) -> AnimationLibrary:
	if rebake or not _libraries.has(c):
		return null
	var cached := _libraries[c] as AnimationLibrary
	var errors := _animation_library_errors(cached, skel_path, CORE_CHARACTERS.has(c))
	if errors.is_empty():
		_grips[c] = cached.get_meta("grip")
		return cached
	push_warning("MeshyRig: discarding invalid in-memory retarget cache for '%s': %s" % [c, "; ".join(errors)])
	_libraries.erase(c)
	_grips.erase(c)
	return null


static func _retarget_to(c: String, target: Skeleton3D, skel_path: String, rebake := false) -> AnimationLibrary:
	var target_errors := _target_skeleton_errors(target)
	if not target_errors.is_empty():
		push_error("MeshyRig: invalid target skeleton for '%s': %s" % [c, "; ".join(target_errors)])
		return null
	var memory_cached := _take_cached_library(c, skel_path, rebake)
	if memory_cached != null:
		return memory_cached
	# Baked on this device once: the new characters ship without clips.
	var cached := "user://hero_anims_v3_%s.res" % c
	if not rebake and MIXAMO.has(c) and ResourceLoader.exists(cached):
		var saved := load(cached) as AnimationLibrary
		var saved_errors := _animation_library_errors(saved, skel_path, CORE_CHARACTERS.has(c))
		if saved_errors.is_empty():
			_grips[c] = saved.get_meta("grip")
			_libraries[c] = saved
			return saved
		push_warning("MeshyRig: ignoring invalid retarget cache '%s': %s" % [cached, "; ".join(saved_errors)])
	if not rebake and ResourceLoader.exists(anims_path(c)):
		var baked := load(anims_path(c)) as AnimationLibrary
		var baked_errors := _animation_library_errors(baked, skel_path, CORE_CHARACTERS.has(c))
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
	if source_players.size() != 1 or source_skeletons.size() != 1:
		push_error("MeshyRig: animation source '%s' must contain exactly one AnimationPlayer and one Skeleton3D (found %d and %d)." % [
				ANIM_SOURCE, source_players.size(), source_skeletons.size()])
		src.free()
		return null
	var src_player := source_players[0] as AnimationPlayer
	var src_skel := source_skeletons[0] as Skeleton3D
	var source_errors := _source_skeleton_errors(src_skel)
	if not source_errors.is_empty():
		push_error("MeshyRig: invalid animation source skeleton: %s" % "; ".join(source_errors))
		src.free()
		return null
	var animation_root := src_player.get_node_or_null(src_player.root_node)
	if animation_root == null:
		push_error("MeshyRig: animation source root_node '%s' does not resolve." % src_player.root_node)
		src.free()
		return null
	var source_skeleton_path := String(animation_root.get_path_to(src_skel))
	var animation_errors := _source_animation_errors(src_player, source_skeleton_path)
	if not animation_errors.is_empty():
		push_error("MeshyRig: invalid animation source clips: %s" % "; ".join(animation_errors))
		src.free()
		return null
	var src_rest := _global_rests(src_skel)
	var dst_rest := _global_rests(target)
	var sb := func(n: String) -> int: return src_skel.find_bone(n)
	var tb := func(n: String) -> int: return target.find_bone(BONE_MAP[n])
	# Per-bone full-frame correction: aligns the target rest orientation to the
	# source rest orientation, including roll, so A-pose arms map to the UAL T-pose.
	var fix := {}
	for s: String in BONE_MAP:
		var source_basis: Basis = src_rest[sb.call(s)].basis.orthonormalized()
		var target_basis: Basis = dst_rest[tb.call(s)].basis.orthonormalized()
		fix[s] = _rest_frame_correction(source_basis, target_basis)
	var hips_ratio: float = dst_rest[tb.call("pelvis")].origin.y / src_rest[sb.call("pelvis")].origin.y
	# The weapon grip, carried into this skeleton's hand space.
	var hand_fix: Basis = dst_rest[tb.call("hand_r")].basis.orthonormalized().inverse() \
			* Basis(fix["hand_r"]).inverse() * src_rest[sb.call("hand_r")].basis.orthonormalized()
	var unit: float = 1.0 / (target.get_parent() as Node3D).scale.x if target.get_parent() is Node3D else 1.0
	_grips[c] = Transform3D(hand_fix * Basis.from_euler(GRIP_EULER) * (MESHY_GRIP_SCALE * unit), hand_fix * GRIP_OFFSET * unit)

	var library := AnimationLibrary.new()
	library.set_meta("retarget_version", RETARGET_CACHE_VERSION)
	library.set_meta("grip", _grips[c])
	if CORE_CHARACTERS.has(c):
		library.set_meta("mantle_version", MANTLE_CACHE_VERSION)
	for clip: String in CLIPS:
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
				var parent_basis: Basis = Basis.IDENTITY
				if parent >= 0:
					var ps := _source_of(target.get_bone_name(parent))
					parent_basis = dst_global[ps] if ps != "" else dst_rest[parent].basis.orthonormalized()
				out.rotation_track_insert_key(out_rot[s], time, (parent_basis.inverse() * dst_global[s]).get_rotation_quaternion())
			var i_p: int = sb.call("pelvis")
			var hips: Vector3 = dst_rest[tb.call("pelvis")].origin + (pose[i_p].origin - src_rest[i_p].origin) * hips_ratio
			out.position_track_insert_key(hips_pos, time, hips)
		if clip in LOOPING:
			out.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(clip, out)
	if CORE_CHARACTERS.has(c):
		var mantle := _retarget_external_clip(target, skel_path, MANTLE_SOURCE, MANTLE_SOURCE_CLIP, ArmoredRig.MANTLE_CLIP)
		if mantle == null:
			src.free()
			return null
		library.add_animation(ArmoredRig.MANTLE_CLIP, mantle)
	src.free()
	var library_errors := _animation_library_errors(library, skel_path, CORE_CHARACTERS.has(c))
	if not library_errors.is_empty():
		push_error("MeshyRig: generated animation library for '%s' is incomplete: %s" % [c, "; ".join(library_errors)])
		return null
	if MIXAMO.has(c):
		var save_error := ResourceSaver.save(library, cached)
		if save_error != OK:
			push_warning("MeshyRig: could not save retarget cache '%s': %s" % [cached, error_string(save_error)])
	_libraries[c] = library
	return library


## Retarget one additional CC0 clip onto the same four selectable Meshy skeletons.
## It uses the same full rest-frame correction as the main UAL animation library.
## The source is a trimmed GLB containing the unchanged SafetyVault motion only.
static func _retarget_external_clip(target: Skeleton3D, skel_path: String, source_path: String,
		source_clip: String, output_clip: String) -> Animation:
	var packed := load(source_path) as PackedScene
	if packed == null:
		push_error("MeshyRig: missing external animation source '%s'." % source_path)
		return null
	var src: Node = packed.instantiate()
	var players := src.find_children("*", "AnimationPlayer", true, false)
	var skeletons := src.find_children("*", "Skeleton3D", true, false)
	if players.size() != 1 or skeletons.size() != 1:
		push_error("MeshyRig: external source '%s' must contain exactly one AnimationPlayer and Skeleton3D." % source_path)
		src.free()
		return null
	var player := players[0] as AnimationPlayer
	var source := skeletons[0] as Skeleton3D
	var skeleton_errors := _source_skeleton_errors(source)
	if not skeleton_errors.is_empty():
		push_error("MeshyRig: invalid external source skeleton: %s" % "; ".join(skeleton_errors))
		src.free()
		return null
	var animation_root := player.get_node_or_null(player.root_node)
	if animation_root == null:
		push_error("MeshyRig: external source root_node '%s' does not resolve." % player.root_node)
		src.free()
		return null
	var source_path_relative := String(animation_root.get_path_to(source))
	var clip_errors := _source_animation_errors(player, source_path_relative, [source_clip])
	if not clip_errors.is_empty():
		push_error("MeshyRig: invalid external source clip '%s': %s" % [source_clip, "; ".join(clip_errors)])
		src.free()
		return null
	var source_animation := player.get_animation(source_clip)
	var src_rest := _global_rests(source)
	var dst_rest := _global_rests(target)
	var sb := func(n: String) -> int: return source.find_bone(n)
	var tb := func(n: String) -> int: return target.find_bone(BONE_MAP[n])
	var fix := {}
	for name: String in BONE_MAP:
		var source_bone: int = sb.call(name)
		var target_bone: int = tb.call(name)
		fix[name] = _rest_frame_correction(
				src_rest[source_bone].basis.orthonormalized(),
				dst_rest[target_bone].basis.orthonormalized())
	var hips_ratio: float = dst_rest[tb.call("pelvis")].origin.y / src_rest[sb.call("pelvis")].origin.y
	if not is_finite(hips_ratio) or hips_ratio <= 0.0:
		push_error("MeshyRig: external retarget produced an invalid pelvis scale.")
		src.free()
		return null
	var tracks := {}
	for track_index in source_animation.get_track_count():
		var bone_index := source.find_bone(String(source_animation.track_get_path(track_index).get_concatenated_subnames()))
		if bone_index < 0:
			continue
		if not tracks.has(bone_index):
			tracks[bone_index] = [-1, -1]
		match source_animation.track_get_type(track_index):
			Animation.TYPE_ROTATION_3D:
				tracks[bone_index][0] = track_index
			Animation.TYPE_POSITION_3D:
				tracks[bone_index][1] = track_index
	var out := Animation.new()
	out.resource_name = output_clip
	out.length = source_animation.length
	out.loop_mode = Animation.LOOP_NONE
	var rotation_tracks := {}
	for name: String in BONE_MAP:
		var track := out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(track, NodePath(skel_path + ":" + BONE_MAP[name]))
		rotation_tracks[name] = track
	var pelvis_track := out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(pelvis_track, NodePath(skel_path + ":" + BONE_MAP["pelvis"]))
	var frames := maxi(ceili(source_animation.length * SAMPLE_FPS), 1)
	for frame in frames + 1:
		var time := minf(float(frame) / SAMPLE_FPS, source_animation.length)
		var pose := _sample_globals(source, source_animation, tracks, time)
		var destination_global := {}
		for name: String in BONE_MAP:
			var source_index: int = sb.call(name)
			var delta: Basis = pose[source_index].basis.orthonormalized() * src_rest[source_index].basis.orthonormalized().inverse()
			destination_global[name] = delta * Basis(fix[name]) * dst_rest[tb.call(name)].basis.orthonormalized()
		for name: String in BONE_MAP:
			var parent := target.get_bone_parent(tb.call(name))
			var parent_basis := Basis.IDENTITY
			if parent >= 0:
				var parent_source := _source_of(target.get_bone_name(parent))
				parent_basis = destination_global[parent_source] if parent_source != "" else dst_rest[parent].basis.orthonormalized()
			out.rotation_track_insert_key(rotation_tracks[name], time,
					(parent_basis.inverse() * destination_global[name]).get_rotation_quaternion())
		var pelvis_index: int = sb.call("pelvis")
		var pelvis_position: Vector3 = dst_rest[tb.call("pelvis")].origin 				+ (pose[pelvis_index].origin - src_rest[pelvis_index].origin) * hips_ratio
		out.position_track_insert_key(pelvis_track, time, pelvis_position)
	src.free()
	return out


## Reject malformed source clips before retarget sampling. Every mapped source
## mapped rotation tracks must target the resolved UAL Skeleton3D; clips may
## omit static bones, which correctly retain their source rest transforms.
static func _source_animation_errors(source_player: AnimationPlayer, expected_skeleton_path: String = "",
		clip_names: Array = CLIPS) -> PackedStringArray:
	var errors := PackedStringArray()
	if source_player == null:
		errors.append("source AnimationPlayer is null")
		return errors
	var source_library := source_player.get_animation_library("")
	if source_library == null:
		errors.append("source AnimationPlayer is missing its default AnimationLibrary")
		return errors
	var expected_bones: Array = BONE_MAP.keys()
	for clip: String in clip_names:
		if not source_library.has_animation(clip):
			errors.append("missing required source animation '%s'" % clip)
			continue
		var animation := source_library.get_animation(clip)
		if animation == null:
			errors.append("source animation '%s' is null" % clip)
			continue
		if not is_finite(animation.length) or animation.length <= 0.0:
			errors.append("source animation '%s' has an invalid duration" % clip)
			continue
		var rotations := {}
		var pelvis_positions := 0
		var mapped_rotation_count := 0
		for track_index in animation.get_track_count():
			var track_type := animation.track_get_type(track_index)
			if track_type != Animation.TYPE_ROTATION_3D and track_type != Animation.TYPE_POSITION_3D:
				continue
			var track_path := animation.track_get_path(track_index)
			var bone_name := String(track_path.get_concatenated_subnames())
			# Ignore unrelated animated nodes, but never silently accept a mapped
			# source bone whose track points at a different node.
			if not expected_bones.has(bone_name):
				continue
			var node_path := String(track_path.get_concatenated_names())
			if not expected_skeleton_path.is_empty() and node_path != expected_skeleton_path:
				errors.append("source animation '%s' bone '%s' targets '%s'; expected '%s'" % [
						clip, bone_name, node_path, expected_skeleton_path])
				continue
			var key_count := animation.track_get_key_count(track_index)
			if key_count <= 0:
				errors.append("source animation '%s' mapped track '%s' has no keys" % [clip, bone_name])
				continue
			for key_index in key_count:
				var key_time := animation.track_get_key_time(track_index, key_index)
				if not is_finite(key_time) or key_time < 0.0 or key_time > animation.length:
					errors.append("source animation '%s' track '%s' has an invalid key time" % [clip, bone_name])
				var key_value: Variant = animation.track_get_key_value(track_index, key_index)
				if track_type == Animation.TYPE_ROTATION_3D:
					if typeof(key_value) != TYPE_QUATERNION:
						errors.append("source animation '%s' rotation track '%s' has a non-quaternion key" % [clip, bone_name])
					else:
						var rotation: Quaternion = key_value
						if not rotation.is_finite() or rotation.length_squared() < 1e-8 or absf(rotation.length_squared() - 1.0) > 0.01:
							errors.append("source animation '%s' rotation track '%s' has an invalid rotation key" % [clip, bone_name])
				elif bone_name == "pelvis":
					if typeof(key_value) != TYPE_VECTOR3:
						errors.append("source animation '%s' pelvis position track has an invalid key" % clip)
					else:
						var position: Vector3 = key_value
						if not position.is_finite():
							errors.append("source animation '%s' pelvis position track has an invalid key" % clip)
			if track_type == Animation.TYPE_ROTATION_3D:
				if rotations.has(bone_name):
					errors.append("source animation '%s' has duplicate rotation track '%s'" % [clip, bone_name])
				else:
					rotations[bone_name] = true
				mapped_rotation_count += 1
			elif bone_name == "pelvis":
				pelvis_positions += 1
			else:
				errors.append("source animation '%s' has an unexpected position track '%s'" % [clip, bone_name])
		if mapped_rotation_count == 0:
			errors.append("source animation '%s' has no mapped source rotation tracks" % clip)
		if pelvis_positions > 1:
			errors.append("source animation '%s' has duplicate pelvis position tracks" % clip)
	return errors


## Reject a cache or baked library unless every runtime clip and the weapon grip
## transform are present and usable before the AnimationTree consumes them.
static func _animation_library_errors(library: AnimationLibrary, expected_skeleton_path: String = "",
		require_mantle: bool = false) -> PackedStringArray:
	var errors := PackedStringArray()
	if library == null:
		errors.append("resource is not an AnimationLibrary")
		return errors
	if not library.has_meta("retarget_version") or typeof(library.get_meta("retarget_version")) != TYPE_INT \
				or int(library.get_meta("retarget_version")) != RETARGET_CACHE_VERSION:
		errors.append("missing or outdated retarget cache version (expected %d)" % RETARGET_CACHE_VERSION)
	if require_mantle and (not library.has_meta("mantle_version") or int(library.get_meta("mantle_version")) != MANTLE_CACHE_VERSION):
		errors.append("missing or outdated mantle animation version (expected %d)" % MANTLE_CACHE_VERSION)
	var expected_bones: Array = BONE_MAP.values()
	var required_clips: Array = ArmoredRig.CLIPS.duplicate()
	if require_mantle:
		required_clips.append(ArmoredRig.MANTLE_CLIP)
	for clip: String in required_clips:
		if not library.has_animation(clip):
			errors.append("missing required animation '%s'" % clip)
			continue
		var animation := library.get_animation(clip)
		if animation == null:
			errors.append("animation '%s' is null" % clip)
			continue
		if not is_finite(animation.length) or animation.length <= 0.0:
			errors.append("animation '%s' has an invalid duration" % clip)
		if clip == ArmoredRig.MANTLE_CLIP and animation.loop_mode != Animation.LOOP_NONE:
			errors.append("mantle animation must not loop")
		var rotation_tracks := {}
		var has_hips_position := false
		for track_index in animation.get_track_count():
			var track_path := animation.track_get_path(track_index)
			var track_node_path := String(track_path.get_concatenated_names())
			var track_name := String(track_path.get_concatenated_subnames())
			if not expected_skeleton_path.is_empty() and track_node_path != expected_skeleton_path:
				errors.append("animation '%s' track '%s' targets node path '%s'; expected '%s'" % [
						clip, track_name, track_node_path, expected_skeleton_path])
			var track_type := animation.track_get_type(track_index)
			var key_count := animation.track_get_key_count(track_index)
			if key_count <= 0:
				errors.append("animation '%s' track '%s' has no keys" % [clip, track_name])
			for key_index in key_count:
				var key_time := animation.track_get_key_time(track_index, key_index)
				if not is_finite(key_time) or key_time < 0.0 or key_time > animation.length:
					errors.append("animation '%s' track '%s' has an invalid key time" % [clip, track_name])
				var key_value: Variant = animation.track_get_key_value(track_index, key_index)
				if track_type == Animation.TYPE_ROTATION_3D:
					if typeof(key_value) != TYPE_QUATERNION:
						errors.append("animation '%s' rotation track '%s' has a non-quaternion key" % [clip, track_name])
					else:
						var rotation: Quaternion = key_value
						if not rotation.is_finite() or rotation.length_squared() < 1e-8 or absf(rotation.length_squared() - 1.0) > 0.01:
							errors.append("animation '%s' rotation track '%s' has an invalid rotation key" % [clip, track_name])
				elif track_type == Animation.TYPE_POSITION_3D:
					if typeof(key_value) != TYPE_VECTOR3:
						errors.append("animation '%s' position track '%s' has a non-Vector3 key" % [clip, track_name])
					else:
						var position: Vector3 = key_value
						if not position.is_finite():
							errors.append("animation '%s' position track '%s' has a non-finite key" % [clip, track_name])
			if track_type == Animation.TYPE_ROTATION_3D:
				if not expected_bones.has(track_name):
					errors.append("animation '%s' has an unexpected rotation track '%s'" % [clip, track_name])
				elif rotation_tracks.has(track_name):
					errors.append("animation '%s' has duplicate rotation track '%s'" % [clip, track_name])
				else:
					rotation_tracks[track_name] = true
			elif track_type == Animation.TYPE_POSITION_3D:
				if track_name != BONE_MAP["pelvis"] or has_hips_position:
					errors.append("animation '%s' has an unexpected or duplicate position track '%s'" % [clip, track_name])
				has_hips_position = true
			else:
				errors.append("animation '%s' has unsupported track type %d" % [clip, track_type])
		for bone_name: String in expected_bones:
			if not rotation_tracks.has(bone_name):
				errors.append("animation '%s' is missing rotation track '%s'" % [clip, bone_name])
		if not has_hips_position:
			errors.append("animation '%s' is missing the pelvis position track" % clip)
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
		var actual_parent := target.get_bone_parent(bone)
		var actual_parent_name := target.get_bone_name(actual_parent) if actual_parent >= 0 else "<root>"
		if PARENT.has(source_name):
			var expected_parent_name: String = BONE_MAP[PARENT[source_name]]
			var expected_parent := target.find_bone(expected_parent_name)
			if expected_parent < 0 or actual_parent_name != expected_parent_name:
				errors.append("target bone '%s' has parent '%s'; expected '%s'" % [target_name, actual_parent_name, expected_parent_name])
		elif source_name == "pelvis" and actual_parent >= 0:
			errors.append("target pelvis '%s' must be a root bone" % target_name)
		if CHAIN.has(source_name):
			var child_name: String = BONE_MAP.get(CHAIN[source_name], "")
			var child := target.find_bone(child_name)
			if child < 0:
				continue
			var direction := target.get_bone_global_rest(child).origin - rest.origin
			if not direction.is_finite() or direction.length_squared() < 1e-8:
				errors.append("degenerate rest segment '%s' -> '%s'" % [target_name, child_name])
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
		var actual_parent := source.get_bone_parent(bone)
		var actual_parent_name := source.get_bone_name(actual_parent) if actual_parent >= 0 else "<root>"
		if PARENT.has(source_name):
			var expected_parent_name: String = PARENT[source_name]
			var expected_parent := source.find_bone(expected_parent_name)
			if expected_parent < 0 or actual_parent_name != expected_parent_name:
				errors.append("source bone '%s' has parent '%s'; expected '%s'" % [source_name, actual_parent_name, expected_parent_name])
		elif source_name == "pelvis" and actual_parent >= 0:
			# Some valid UAL exports place pelvis directly below one root helper.
			# Reject deeper helper chains, but do not require pelvis itself to be root.
			if source.get_bone_parent(actual_parent) >= 0:
				errors.append("source pelvis '%s' must be a root bone or direct child of a root helper" % source_name)
		if CHAIN.has(source_name):
			var child_name: String = CHAIN[source_name]
			var child := source.find_bone(child_name)
			if child < 0:
				errors.append("missing source chain bone '%s'" % child_name)
				continue
			var direction := source.get_bone_global_rest(child).origin - rest.origin
			if not direction.is_finite() or direction.length_squared() < 1e-8:
				errors.append("degenerate source rest segment '%s' -> '%s'" % [source_name, child_name])
	var pelvis := source.find_bone("pelvis")
	if pelvis >= 0:
		var pelvis_y := source.get_bone_global_rest(pelvis).origin.y
		if not is_finite(pelvis_y) or absf(pelvis_y) < 1e-6:
			errors.append("source pelvis rest height is zero or non-finite")
	return errors


static func _source_of(target_bone: String) -> String:
	for s: String in BONE_MAP:
		if BONE_MAP[s] == target_bone:
			return s
	return ""


static func _rest_frame_correction(source_rest: Basis, target_rest: Basis) -> Quaternion:
	## Align the complete target rest frame to the source frame, including
	## axial roll. Direction-only alignment leaves one rotational degree of
	## freedom and causes hand/forearm twist to differ between auto-rigs.
	var source_frame := source_rest.orthonormalized()
	var target_frame := target_rest.orthonormalized()
	return (source_frame * target_frame.inverse()).get_rotation_quaternion()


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
