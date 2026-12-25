extends GutTest

const CORE_CHARACTERS := ["sentinel", "vanguard", "operative", "spacer"]
## Character rigs (PLAN §4, docs/decisions/0003): every style builds and
## animates through all movement states without errors.


func _state(move: PlayerSimState.Move, velocity: Vector3, yaw: float = 0.0) -> PlayerSimState:
	var s := PlayerSimState.new()
	s.move_state = move
	s.velocity = velocity
	s.yaw = yaw
	s.alive = true
	return s


func test_every_style_animates() -> void:
	for style: String in CharacterRig.STYLES:
		var rig := CharacterRig.create(style)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		for s in [_state(PlayerSimState.Move.GROUND, Vector3.ZERO), _state(PlayerSimState.Move.GROUND, Vector3(0, 0, -6)),
				_state(PlayerSimState.Move.GROUND, Vector3(0, 0, 4)), _state(PlayerSimState.Move.GROUND, Vector3(5, 0, 0), 1.0),
				_state(PlayerSimState.Move.AIR, Vector3(0, 3, -2))]:
			rig.animate(s, 1.0 / 60.0, 1.8)
		rig.animate(_state(PlayerSimState.Move.GROUND, Vector3.ZERO), 1.0 / 60.0, 1.2)
		rig.set_glow(0.5)
		assert_true(rig.get_child_count() > 0, "%s built a body" % style)


func test_skinned_clips() -> void:
	var rig := SkinnedRig.new()
	add_child_autofree(rig)
	rig.setup(Color.CYAN)
	var anim: AnimationPlayer = rig.find_children("*", "AnimationPlayer", true, false)[0]
	assert_eq(Array(SkinnedRig.library().get_animation_list()).size(), 3)
	rig.animate(_state(PlayerSimState.Move.GROUND, Vector3(0, 0, -5)), 0.016, 1.8)
	assert_eq(anim.current_animation, "run")
	assert_gt(anim.speed_scale, 0.0, "running forward plays forward")
	rig.animate(_state(PlayerSimState.Move.GROUND, Vector3(0, 0, 5)), 0.016, 1.8)
	assert_lt(anim.speed_scale, 0.0, "backpedal plays the run clip backwards")
	rig.animate(_state(PlayerSimState.Move.AIR, Vector3(0, 2, 0)), 0.016, 1.8)
	assert_eq(anim.current_animation, "jump")
	rig.animate(_state(PlayerSimState.Move.GROUND, Vector3.ZERO), 0.016, 1.8)
	assert_eq(anim.current_animation, "idle")


func test_meshy_retarget() -> void:
	var rig := MeshyRig.new("vanguard")
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	var lib: AnimationLibrary = MeshyRig._libraries["vanguard"]
	assert_eq(int(lib.get_meta("retarget_version")), MeshyRig.RETARGET_VERSION)
	assert_eq(String(lib.get_meta("skeleton_path")), String(rig._model.get_path_to(rig._skeleton)))
	assert_eq(String(lib.get_meta("retarget_source")), ArmoredRig.ANIM_SOURCE)
	for clip: String in ArmoredRig.CLIPS:
		assert_true(lib.has_animation(clip), clip)
	for clip: String in ArmoredRig.DIRECTIONAL_CLIPS:
		assert_true(lib.has_animation(clip), "directional clip: " + clip)
	var idle := lib.get_animation("Idle")
	assert_eq(idle.get_track_count(), MeshyRig.BONE_MAP.size() + 1, "a rotation per mapped bone plus hips position")
	var hips: Vector3 = idle.track_get_key_value(idle.get_track_count() - 1, 0)
	assert_between(hips.y, 85.0, 110.0, "hips stay near the model's rest height (cm)")
	rig.set_weapon(Loadouts.PISTOL.id)
	assert_almost_eq((MeshyRig._grips["vanguard"] as Transform3D).basis.get_scale().x, MeshyRig.MESHY_GRIP_SCALE * 100.0, 0.5,
			"grip scaled into centimetres")


func test_meshy_animation_library_validation_rejects_incomplete_resources() -> void:
	var missing_clip := AnimationLibrary.new()
	missing_clip.set_meta("grip", Transform3D.IDENTITY)
	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_VERSION)
	missing_clip.set_meta("skeleton_path", "Skeleton3D")
	missing_clip.set_meta("retarget_source", ArmoredRig.ANIM_SOURCE)
	for clip: String in ArmoredRig.CLIPS:
		if clip != "Pistol_Aim_Up":
			missing_clip.add_animation(clip, Animation.new())
	var errors := MeshyRig._animation_library_errors(missing_clip, "Skeleton3D")
	assert_true(str(errors).contains("Pistol_Aim_Up"), "missing runtime clip is rejected")

	missing_clip.add_animation("Pistol_Aim_Up", Animation.new())
	assert_true(MeshyRig._animation_library_errors(missing_clip, "Skeleton3D").is_empty(),
			"complete clips and matching retarget metadata are accepted")

	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_VERSION - 1)
	assert_true(str(MeshyRig._animation_library_errors(missing_clip, "Skeleton3D")).contains("retarget version"),
			"outdated retarget version is rejected")
	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_VERSION)
	missing_clip.set_meta("skeleton_path", "DifferentSkeleton")
	assert_true(str(MeshyRig._animation_library_errors(missing_clip, "Skeleton3D")).contains("skeleton path"),
			"cache for a different skeleton path is rejected")
	missing_clip.set_meta("skeleton_path", "Skeleton3D")

	missing_clip.set_meta("grip", Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(str(errors).contains("singular"), "singular weapon grip is rejected")

	missing_clip.set_meta("grip", Transform3D.IDENTITY)
	assert_true(MeshyRig._animation_library_errors(null).size() > 0, "non-library resources are rejected")
	assert_true(MeshyRig._animation_library_errors(missing_clip).is_empty(),
			"restoring a valid grip makes the library valid")


func test_meshy_retarget_manifest_round_trip() -> void:
	var library := AnimationLibrary.new()
	library.set_meta("grip", Transform3D.IDENTITY)
	for clip: String in ArmoredRig.CLIPS:
		library.add_animation(clip, Animation.new())
	var manifest_path := "user://test_meshy_retarget_manifest.cfg"
	var save_error := MeshyRig._save_retarget_manifest(library, "Skeleton3D", manifest_path)
	assert_eq(save_error, OK, "retarget manifest saves to user storage")
	if save_error != OK:
		return
	var restored := AnimationLibrary.new()
	var manifest_errors := MeshyRig._load_retarget_manifest(restored, manifest_path)
	assert_true(manifest_errors.is_empty(), "retarget manifest reloads: %s" % "; ".join(manifest_errors))
	assert_true(MeshyRig._animation_library_errors(restored, "Skeleton3D").is_empty(),
			"manifest restores version, source, skeleton identity, and grip")
	assert_eq(restored.get_meta("retarget_version"), MeshyRig.RETARGET_VERSION)
	assert_eq(restored.get_meta("skeleton_path"), "Skeleton3D")
	assert_eq(restored.get_meta("grip"), Transform3D.IDENTITY)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(manifest_path))


## Build a minimal hierarchy matching the mapped source or target chains.
## Each local rest offset is non-zero so the validator can exercise topology
## independently of imported character assets.
func _make_mapped_skeleton(use_target_names: bool, add_twist_bone: bool = false) -> Skeleton3D:
	var skeleton := Skeleton3D.new()
	var order: Array[String] = [
		"pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head",
		"clavicle_l", "upperarm_l", "lowerarm_l", "hand_l",
		"clavicle_r", "upperarm_r",
		"right_arm_twist", "lowerarm_r", "hand_r",
		"thigh_l", "calf_l", "foot_l", "ball_l",
		"thigh_r", "calf_r", "foot_r", "ball_r",
	]
	if not add_twist_bone:
		order.erase("right_arm_twist")
	for source_name: String in order:
		var bone_name := source_name
		if source_name == "right_arm_twist":
			bone_name = "RightArmTwist" if use_target_names else source_name
		elif use_target_names:
			bone_name = String(MeshyRig.BONE_MAP[source_name])
		var bone := skeleton.add_bone(bone_name)
		var parent_source := String(MeshyRig.MAPPED_PARENTS.get(source_name, ""))
		if source_name == "right_arm_twist":
			parent_source = "upperarm_r"
		elif source_name == "lowerarm_r" and add_twist_bone:
			parent_source = "right_arm_twist"
		if not parent_source.is_empty():
			var parent_name := parent_source
			if use_target_names:
				parent_name = "RightArmTwist" if parent_source == "right_arm_twist" else String(MeshyRig.BONE_MAP[parent_source])
			var parent := skeleton.find_bone(parent_name)
			skeleton.set_bone_parent(bone, parent)
		var local_y := 0.5 if source_name == "right_arm_twist" else 1.0
		var local_basis := Basis(Vector3.RIGHT, deg_to_rad(20.0)) if source_name == "right_arm_twist" else Basis.IDENTITY
		skeleton.set_bone_rest(bone, Transform3D(local_basis, Vector3(0.0, local_y, 0.0)))
	return skeleton


func test_meshy_target_skeleton_allows_unmapped_twist_bone_but_checks_ancestry() -> void:
	var skeleton := _make_mapped_skeleton(true, true)
	assert_true(MeshyRig._target_skeleton_errors(skeleton).is_empty(),
			"unmapped twist bone between mapped joints is accepted")
	var animated_ancestor := Basis(Vector3.UP, PI * 0.5)
	var mapped_global := {"upperarm_r": animated_ancestor}
	var twist_index := skeleton.find_bone("RightArmTwist")
	var expected_parent_basis := animated_ancestor * skeleton.get_bone_rest(twist_index).basis
	assert_true(MeshyRig._animated_bone_global_basis(skeleton, twist_index, mapped_global).is_equal_approx(expected_parent_basis),
			"unmapped helper bone inherits the animated mapped ancestor basis")
	skeleton.set_bone_rest(twist_index, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))
	var helper_errors := MeshyRig._target_skeleton_errors(skeleton)
	assert_true(str(helper_errors).contains("helper bone"), "invalid helper rest transform is rejected")
	skeleton.set_bone_rest(twist_index, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(20.0)), Vector3(0.0, 0.5, 0.0)))
	var child := skeleton.find_bone("RightForeArm")
	var wrong_parent := skeleton.find_bone("RightShoulder")
	skeleton.set_bone_parent(child, wrong_parent)
	var errors := MeshyRig._target_skeleton_errors(skeleton)
	assert_true(str(errors).contains("RightForeArm"), "wrong nearest mapped ancestor is reported")
	skeleton.free()


func test_meshy_source_skeleton_allows_unmapped_twist_bone_but_checks_ancestry() -> void:
	var skeleton := _make_mapped_skeleton(false, true)
	assert_true(MeshyRig._source_skeleton_errors(skeleton).is_empty(),
			"unmapped twist bone between mapped joints is accepted")
	var child := skeleton.find_bone("lowerarm_r")
	var wrong_parent := skeleton.find_bone("clavicle_r")
	skeleton.set_bone_parent(child, wrong_parent)
	var errors := MeshyRig._source_skeleton_errors(skeleton)
	assert_true(str(errors).contains("lowerarm_r"), "wrong nearest mapped ancestor is reported")
	skeleton.free()


## Every selectable character must expose the complete retarget map, valid
## rest segments and the same required animation set.
func test_meshy_retarget_skeleton_maps_all_selectable() -> void:
	var source_scene := load(ArmoredRig.ANIM_SOURCE) as PackedScene
	assert_not_null(source_scene, "Universal Animation Library source scene loads")
	if source_scene == null:
		return
	var source_model := source_scene.instantiate()
	var source_skeletons := source_model.find_children("*", "Skeleton3D", true, false)
	assert_false(source_skeletons.is_empty(), "animation source contains a Skeleton3D")
	if source_skeletons.is_empty():
		source_model.free()
		return
	var source_skeleton := source_skeletons[0] as Skeleton3D
	assert_true(MeshyRig._source_skeleton_errors(source_skeleton).is_empty(),
		"animation source map and rest pose: %s" % str(MeshyRig._source_skeleton_errors(source_skeleton)))
	source_model.free()

	for c: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(c)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		assert_not_null(rig._skeleton, "%s: target Skeleton3D loads" % c)
		if rig._skeleton == null:
			continue
		var target_errors := MeshyRig._target_skeleton_errors(rig._skeleton)
		assert_true(target_errors.is_empty(), "%s target map and rest pose: %s" % [c, "; ".join(target_errors)])
		var library := MeshyRig._libraries.get(c) as AnimationLibrary
		assert_not_null(library, "%s: retargeted AnimationLibrary is available" % c)
		if library == null:
			continue
		for clip: String in ArmoredRig.CLIPS:
			assert_true(library.has_animation(clip), "%s: required clip %s exists" % [c, clip])


## Each character's finger bones (tools/rig_meshy_fingers.gd): three per
## finger and thumb on both hands, skinned, and curled towards the palm.
func test_meshy_fingers() -> void:
	for c: String in CORE_CHARACTERS:
		_check_fingers(c)


func _check_fingers(c: String) -> void:
	var rig := MeshyRig.new(c)
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	var sk := rig._skeleton
	for side: String in ["Right", "Left"]:
		for finger: String in MeshyRig.GRIP_CURL:
			for k in 3:
				var bone := sk.find_bone("%sHand%s%d" % [side, finger, k + 1])
				assert_gt(bone, -1, "%s %s %d exists" % [side, finger, k + 1])
				if bone >= 0:
					assert_ne(sk.get_bone_pose_rotation(bone), Quaternion.IDENTITY, "%s %s %d curled" % [side, finger, k + 1])
	var mesh: ArrayMesh = load(MeshyRig.finger_mesh_path(c))
	var skin: Skin = load(MeshyRig.finger_skin_path(c))
	var arrays := mesh.surface_get_arrays(0)
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var on_fingers := {}
	for i in weights.size() / 4:
		var total := 0.0
		for k in 4:
			total += weights[i * 4 + k]
			if weights[i * 4 + k] > 0.5:
				on_fingers[String(skin.get_bind_name(bones[i * 4 + k]))] = true
		if absf(total - 1.0) > 0.01:
			fail_test("%s: vertex %d weights sum to %f" % [c, i, total])
			return
	for name: String in ["RightHandIndex3", "RightHandPinky2", "RightHandThumb3", "LeftHandMiddle3"]:
		assert_true(on_fingers.has(name), "%s: %s moves vertices" % [c, name])


## Re-entering the first-person pose must replace the support curl, not
## accumulate another rotation in the finger rest transforms.
func test_meshy_finger_curl_is_idempotent_across_view_change() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		var right_third := _finger_rest_snapshot(rig, "Right")
		var left_third := _finger_rest_snapshot(rig, "Left")
		assert_true(rig.make_first_person(), "%s enters first-person arm pose" % character)
		var right_first := _finger_rest_snapshot(rig, "Right")
		var left_first := _finger_rest_snapshot(rig, "Left")
		assert_ne(left_first, left_third, "%s uses the first-person support-hand curl" % character)
		rig._curl_hands()
		assert_eq(_finger_rest_snapshot(rig, "Right"), right_first,
				"%s right-hand curl does not accumulate" % character)
		assert_eq(_finger_rest_snapshot(rig, "Left"), left_first,
				"%s left-hand first-person curl does not accumulate" % character)


func _finger_rest_snapshot(rig: MeshyRig, side: String) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for finger: String in MeshyRig.GRIP_CURL:
		for joint in 3:
			var bone := rig._skeleton.find_bone("%sHand%s%d" % [side, finger, joint + 1])
			if bone >= 0:
				result.append(rig._skeleton.get_bone_rest(bone))
	return result


## The pistol-aim clips bow the neck; ArmoredRig._level_head keeps the head
## upright (rest orientation) when looking straight ahead.
func test_head_stays_level_while_aiming() -> void:
	for style: String in ["armored", "sentinel"]:
		var rig := CharacterRig.create(style)
		add_child_autofree(rig)
		rig.setup(Color.WHITE)
		var s := PlayerSimState.new()
		s.alive = true
		s.move_state = PlayerSimState.Move.GROUND
		s.velocity = Vector3(0, 0, -4)
		var sk: Skeleton3D = rig._skeleton
		var head: int = rig._b_head
		var final_up := [Vector3.ZERO]
		# Read after the HoldWeapon modifier (_level_head) has run.
		sk.skeleton_updated.connect(func() -> void: final_up[0] = sk.get_bone_global_pose(head).basis.orthonormalized().y)
		for i in 30:
			rig.animate(s, 1.0 / 60.0, 1.8)
			await wait_process_frames(1)
		var up_rest := sk.get_bone_global_rest(head).basis.orthonormalized().y
		assert_lt(rad_to_deg((final_up[0] as Vector3).angle_to(up_rest)), 3.0, "%s: head upright while running and aiming" % style)
		# And the weapon points where the player looks (the body's forward).
		rig.set_weapon(&"pulse_rifle")
		await wait_process_frames(2)
		var barrel: Vector3 = -(rig._weapon_node as Node3D).global_basis.z.normalized()
		assert_lt(rad_to_deg(barrel.angle_to(-rig.global_basis.z)), 3.0, "%s: weapon points forward" % style)


## Strafing uses dedicated lateral gait clips (Strafe_Left / Strafe_Right) so
## the feet actually step sideways while the head stays pointed along the aim.
func test_head_faces_aim_while_strafing() -> void:
	var rig := CharacterRig.create("sentinel") as ArmoredRig
	add_child_autofree(rig)
	rig.setup(Color.WHITE)
	rig.set_weapon(&"pulse_rifle")
	var sk := rig._skeleton
	var head: int = rig._b_head
	var leg_spec: Dictionary = rig._leg_bones()
	var left_leg: Array = leg_spec["legs"][0]
	var l_foot := sk.find_bone(String(left_leg[2]))
	var rest_fwd_rig := (Basis(Vector3.UP, PI) * sk.get_bone_global_rest(head).basis.orthonormalized()).z
	var head_fwd := [Vector3.ZERO]
	var foot_x := [0.0]
	sk.skeleton_updated.connect(func() -> void:
		var to_rig := rig.global_transform.affine_inverse() * sk.global_transform
		head_fwd[0] = (to_rig.basis * sk.get_bone_global_pose(head).basis).orthonormalized().z
		foot_x[0] = (to_rig * sk.get_bone_global_pose(l_foot).origin).x)
	for vx: float in [-5.5, 5.5]:
		var s := _state(PlayerSimState.Move.GROUND, Vector3(vx, 0.0, 0.0))
		var min_x := 1e9
		var max_x := -1e9
		for i in 45:
			rig.animate(s, 1.0 / 60.0, 1.8)
			await wait_process_frames(1)
			if i >= 15:
				min_x = minf(min_x, float(foot_x[0]))
				max_x = maxf(max_x, float(foot_x[0]))
		assert_gt(max_x - min_x, 0.15, "foot strides laterally while strafing vx=%.1f" % vx)
		assert_lt(rad_to_deg((head_fwd[0] as Vector3).angle_to(rest_fwd_rig)), 5.0,
				"head stays facing aim while strafing vx=%.1f" % vx)


## Firing kicks the held weapon back and pitches its muzzle up, then settles.
func test_fire_kicks_weapon_back_and_up() -> void:
	var rig := CharacterRig.create("sentinel") as ArmoredRig
	add_child_autofree(rig)
	rig.setup(Color.WHITE)
	rig.set_weapon(&"pulse_rifle")
	var s := _state(PlayerSimState.Move.GROUND, Vector3.ZERO)
	for i in 15:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	var rest_z := rig._weapon_node.position.z
	var rest_muzzle_y := -(rig._weapon_node.basis.z.normalized()).y
	rig.on_fire()
	for i in 3:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	assert_gt(rig._weapon_node.position.z, rest_z + 0.005, "weapon kicks backward on fire")
	assert_gt(-(rig._weapon_node.basis.z.normalized()).y, rest_muzzle_y + 0.02, "muzzle pitches up on fire")
	for i in 40:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	assert_almost_eq(rig._weapon_node.position.z, rest_z, 0.005, "weapon settles after firing")


## Switching weapons positions the new model immediately (never at the feet)
## and plays a dip-and-raise transition.
func test_weapon_switch_positions_and_transitions() -> void:
	var rig := CharacterRig.create("sentinel") as ArmoredRig
	add_child_autofree(rig)
	rig.setup(Color.WHITE)
	rig.set_weapon(&"pulse_rifle")
	var s := _state(PlayerSimState.Move.GROUND, Vector3.ZERO)
	for i in 10:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	rig.set_weapon(&"mag_pistol")
	assert_gt(rig._weapon_node.position.y, 0.8, "new weapon placed near hands immediately on switch")
	assert_gt(rig._switch_t, 0.0, "switch transition started")


## Past IK_RANGE (far LOD), the weapon remains anchored to the right hand
## instead of floating detached in mid-air, and the head stays level.
func test_far_detail_keeps_weapon_in_hand() -> void:
	var rig := CharacterRig.create("sentinel") as ArmoredRig
	add_child_autofree(rig)
	rig.setup(Color.WHITE)
	rig.set_weapon(&"pulse_rifle")
	rig.set_detail(false, 2, 0)
	var s := _state(PlayerSimState.Move.GROUND, Vector3(-5.0, 0.0, 0.0))
	for i in 12:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	var sk := rig._skeleton
	var hand_world := sk.global_transform * sk.get_bone_global_pose(rig._arms[0][2]).origin
	var grip_world := (rig._weapon_node.get_node("Grip") as Node3D).global_position
	assert_lt(hand_world.distance_to(grip_world), 0.12, "far LOD keeps weapon grip at the right hand")
	var head: int = rig._b_head
	var to_rig := rig.global_transform.affine_inverse() * sk.global_transform
	var head_up_rig := (to_rig.basis * sk.get_bone_global_pose(head).basis).orthonormalized().y
	var rest_up_rig := (Basis(Vector3.UP, PI) * sk.get_bone_global_rest(head).basis.orthonormalized()).y
	assert_lt(rad_to_deg(head_up_rig.angle_to(rest_up_rig)), 3.0, "far LOD keeps head upright and facing aim")

func test_ik_bend_direction_handles_parallel_poles() -> void:
	for direction: Vector3 in [Vector3.FORWARD, Vector3.UP, Vector3(1.0, 2.0, 3.0).normalized()]:
		for pole: Vector3 in [direction, -direction, direction * 4.0]:
			var bend := CharacterRig.stable_bend_direction(direction, pole)
			assert_true(bend.is_finite(), "parallel pole produces a finite bend")
			assert_almost_eq(bend.length(), 1.0, 0.0001, "bend direction is normalized")
			assert_almost_eq(bend.dot(direction.normalized()), 0.0, 0.0001, "bend stays perpendicular")


func test_ik_bend_direction_preserves_valid_pole() -> void:
	var direction := Vector3(0.0, 0.0, -1.0)
	var pole := Vector3(1.0, 1.0, 0.0)
	var expected := (pole - direction * pole.dot(direction)).normalized()
	var actual := CharacterRig.stable_bend_direction(direction, pole)
	assert_almost_eq(actual, expected, Vector3.ONE * 0.0001, "valid pole projection remains unchanged")



func test_directional_clip_validation_detects_partial_libraries() -> void:
	var library := AnimationLibrary.new()
	library.add_animation("Strafe_Left", Animation.new())
	var missing := ArmoredRig._missing_directional_clips(library)
	assert_eq(missing.size(), ArmoredRig.DIRECTIONAL_CLIPS.size() - 1,
			"a partial directional set reports every missing clip")
	assert_false(missing.has("Strafe_Left"), "existing clips are not reported missing")
	for clip: String in missing:
		library.add_animation(clip, Animation.new())
	assert_true(ArmoredRig._missing_directional_clips(library).is_empty(),
			"a complete directional set is accepted")
	assert_eq(ArmoredRig._missing_directional_clips(null).size(), ArmoredRig.DIRECTIONAL_CLIPS.size(),
			"a null library reports the entire set missing")
