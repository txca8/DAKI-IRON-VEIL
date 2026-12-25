extends SceneTree
## Read-only Phase 2 diagnostic for the four core Meshy characters and the
## Universal Animation Library source. It never saves or modifies resources.
##
## Run from the project root with Godot 4.7.2:
##   godot --headless --path . --script res://tools/inspect_character_retarget.gd
##
## Exit code: 0 when all required scenes, mapped skeletons, and source clip
## track paths pass; 1 when a required resource or structural check fails.

const CORE_CHARACTERS: PackedStringArray = ["sentinel", "vanguard", "operative", "spacer"]

var _failed := false


func _initialize() -> void:
	print("\n=== IONFALL CORE CHARACTER RETARGET INSPECTION ===")
	print("Mode: READ ONLY — no resources are saved or modified.")
	print("Engine target: Godot 4.7.2")
	_inspect_animation_source()
	_inspect_mantle_source()
	for character: String in CORE_CHARACTERS:
		_inspect_character(character)
	print("\n=== RESULT: %s ===\n" % ("FAIL" if _failed else "PASS"))
	quit(1 if _failed else 0)


func _inspect_animation_source() -> void:
	print("\n[UAL SOURCE] %s" % ArmoredRig.ANIM_SOURCE)
	var packed := load(ArmoredRig.ANIM_SOURCE) as PackedScene
	if packed == null:
		_fail("Could not load the Universal Animation Library PackedScene.")
		return
	var model := packed.instantiate()
	if model == null:
		_fail("Could not instantiate the Universal Animation Library scene.")
		return
	var players := model.find_children("*", "AnimationPlayer", true, false)
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if players.size() != 1:
		_fail("UAL source expected exactly one AnimationPlayer; found %d." % players.size())
	if skeletons.size() != 1:
		_fail("UAL source expected exactly one Skeleton3D; found %d." % skeletons.size())
	if players.size() != 1 or skeletons.size() != 1:
		model.free()
		return
	var player := players[0] as AnimationPlayer
	var skeleton := skeletons[0] as Skeleton3D
	var root := player.get_node_or_null(player.root_node)
	if root == null:
		_fail("UAL AnimationPlayer root_node '%s' does not resolve." % player.root_node)
		model.free()
		return
	var expected_path := String(root.get_path_to(skeleton))
	print("AnimationPlayer: %s" % player.get_path())
	print("AnimationPlayer.root_node: %s" % player.root_node)
	print("Expected skeleton track node path: %s" % expected_path)
	print("Source skeleton bones: %d" % skeleton.get_bone_count())
	var source_animation_errors := MeshyRig._source_animation_errors(player, expected_path)
	if source_animation_errors.is_empty():
		print("Required source clip tracks, keys, and target paths: PASS")
	else:
		_fail("UAL source animation validation: %s" % "; ".join(source_animation_errors))
	var skeleton_errors := MeshyRig._source_skeleton_errors(skeleton)
	if not skeleton_errors.is_empty():
		_fail("UAL source skeleton validation: %s" % "; ".join(skeleton_errors))
	else:
		print("Source mapped bones/rest segments: PASS")
	for clip: String in ArmoredRig.CLIPS:
		_inspect_source_clip(player, skeleton, expected_path, clip)
	model.free()


func _inspect_mantle_source() -> void:
	print("\n[MANTLE SOURCE] %s" % MeshyRig.MANTLE_SOURCE)
	var packed := load(MeshyRig.MANTLE_SOURCE) as PackedScene
	if packed == null:
		_fail("Could not load the CC0 SafetyVault source PackedScene.")
		return
	var model := packed.instantiate()
	if model == null:
		_fail("Could not instantiate the CC0 SafetyVault source.")
		return
	var players := model.find_children("*", "AnimationPlayer", true, false)
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if players.size() != 1 or skeletons.size() != 1:
		_fail("Mantle source expected exactly one AnimationPlayer and Skeleton3D; found %d and %d." % [
				players.size(), skeletons.size()])
		model.free()
		return
	var player := players[0] as AnimationPlayer
	var skeleton := skeletons[0] as Skeleton3D
	var root := player.get_node_or_null(player.root_node)
	if root == null:
		_fail("Mantle source root_node '%s' does not resolve." % player.root_node)
		model.free()
		return
	var expected_path := String(root.get_path_to(skeleton))
	var skeleton_errors := MeshyRig._source_skeleton_errors(skeleton)
	if not skeleton_errors.is_empty():
		_fail("Mantle source skeleton: %s" % "; ".join(skeleton_errors))
	else:
		print("Mantle source mapped skeleton/rest segments: PASS")
	var clip_errors := MeshyRig._source_animation_errors(player, expected_path, [MeshyRig.MANTLE_SOURCE_CLIP])
	if not clip_errors.is_empty():
		_fail("Mantle source clip: %s" % "; ".join(clip_errors))
	else:
		print("Mantle source clip track paths and key integrity: PASS")
		_inspect_source_clip(player, skeleton, expected_path, MeshyRig.MANTLE_SOURCE_CLIP)
	model.free()


func _inspect_source_clip(player: AnimationPlayer, skeleton: Skeleton3D, expected_path: String, clip: String) -> void:
	if not player.has_animation(clip):
		_fail("UAL source is missing required clip '%s'." % clip)
		return
	var animation := player.get_animation(clip)
	if animation == null or not is_finite(animation.length) or animation.length <= 0.0:
		_fail("UAL source clip '%s' has an invalid duration/resource." % clip)
		return
	var rotations := {}
	var pelvis_positions := 0
	var mapped_rotation_count := 0
	for track_index in animation.get_track_count():
		var track_type := animation.track_get_type(track_index)
		if track_type != Animation.TYPE_ROTATION_3D and track_type != Animation.TYPE_POSITION_3D:
			continue
		var track_path := animation.track_get_path(track_index)
		var bone_name := String(track_path.get_concatenated_subnames())
		# The imported clip may also animate non-skeleton nodes. Only mapped
		# source-bone tracks belong to this retarget check; unrelated node
		# transforms must not produce a false failure.
		if not MeshyRig.BONE_MAP.has(bone_name):
			continue
		var node_path := String(track_path.get_concatenated_names())
		if node_path != expected_path:
			_fail("Clip '%s' mapped bone '%s' targets '%s'; expected '%s'." % [
					clip, bone_name, node_path, expected_path])
			continue
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			continue
		var key_count := animation.track_get_key_count(track_index)
		if key_count <= 0:
			_fail("Clip '%s' mapped track '%s' has no keys." % [clip, bone_name])
			continue
		if track_type == Animation.TYPE_ROTATION_3D:
			if rotations.has(bone_name):
				_fail("Clip '%s' has duplicate rotation tracks for '%s'." % [clip, bone_name])
			rotations[bone_name] = true
			mapped_rotation_count += 1
		elif track_type == Animation.TYPE_POSITION_3D and bone_name == "pelvis":
			pelvis_positions += 1
	if mapped_rotation_count == 0:
		_fail("Clip '%s' has no mapped source rotation tracks targeting the UAL skeleton." % clip)
	if pelvis_positions > 1:
		_fail("Clip '%s' has duplicate pelvis position tracks." % clip)
	print("  %-22s tracks=%2d mapped_rotations=%2d pelvis_position=%d duration=%.3fs" % [
			clip, animation.get_track_count(), mapped_rotation_count, pelvis_positions, animation.length])


func _inspect_character(character: String) -> void:
	print("\n[CHARACTER] %s" % character.to_upper())
	var scene_path := MeshyRig.rig_scene_path(character)
	var packed := load(scene_path) as PackedScene
	if packed == null:
		_fail("%s: could not load rig scene '%s'." % [character, scene_path])
		return
	var model := packed.instantiate()
	if model == null:
		_fail("%s: could not instantiate rig scene." % character)
		return
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	print("Rig scene: %s" % scene_path)
	print("Skeleton3D count: %d | MeshInstance3D count: %d" % [skeletons.size(), meshes.size()])
	if skeletons.size() != 1:
		_fail("%s: expected exactly one Skeleton3D; found %d." % [character, skeletons.size()])
		model.free()
		return
	if meshes.size() != 1:
		_fail("%s: expected exactly one MeshInstance3D; found %d." % [character, meshes.size()])
	var skeleton := skeletons[0] as Skeleton3D
	print("Imported skeleton bones: %d" % skeleton.get_bone_count())
	var target_errors := MeshyRig._target_skeleton_errors(skeleton)
	if target_errors.is_empty():
		print("Mapped target bones, direct parents, and rest segments: PASS")
	else:
		_fail("%s target skeleton: %s" % [character, "; ".join(target_errors)])
	var skin_path := MeshyRig.finger_skin_path(character)
	var skin := load(skin_path) as Skin
	print("Finger Skin: %s | binds=%d" % [skin_path, skin.get_bind_count() if skin != null else 0])
	var skin_errors := MeshyRig._finger_skin_errors(skeleton, skin)
	if skin_errors.is_empty():
		print("Finger Skin bind names, hierarchy order, and transforms: PASS")
	else:
		_fail("%s finger Skin: %s" % [character, "; ".join(skin_errors)])

	# Verify the checked-in baked library after cache-version changes. This is
	# deliberately read-only: rebaking remains a separate, explicit workflow.
	var baked_path := MeshyRig.anims_path(character)
	if not ResourceLoader.exists(baked_path):
		_fail("%s: baked animation library is missing at '%s'." % [character, baked_path])
	else:
		var baked := load(baked_path) as AnimationLibrary
		var skeleton_path := String(model.get_path_to(skeleton))
		var baked_errors := MeshyRig._animation_library_errors(baked, skeleton_path, true)
		if baked_errors.is_empty():
			print("Baked AnimationLibrary: %s | version=%d | skeleton_path=%s | PASS" % [
					baked_path, int(baked.get_meta("retarget_version")), skeleton_path])
		else:
			_fail("%s baked AnimationLibrary '%s': %s" % [
					character, baked_path, "; ".join(baked_errors)])
	model.free()


func _fail(message: String) -> void:
	_failed = true
	push_error("CharacterRetargetInspection: " + message)
