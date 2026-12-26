extends GutTest

const CORE_CHARACTERS := ["sentinel", "vanguard", "operative", "spacer"]
## Character rigs (PLAN §4, docs/decisions/0003): every style builds and
## animates through all movement states without errors.


func _validation_errors_contain(errors: PackedStringArray, fragment: String) -> bool:
	for error: String in errors:
		if error.contains(fragment):
			return true
	return false


func _state(move: PlayerSimState.Move, velocity: Vector3, yaw: float = 0.0) -> PlayerSimState:
	var s := PlayerSimState.new()
	s.move_state = move
	s.velocity = velocity
	s.yaw = yaw
	s.alive = true
	return s


func test_animation_transition_maps_all_movement_states() -> void:
	assert_eq(ArmoredRig._animation_state_for(PlayerSimState.Move.GROUND, PlayerSimState.Stance.STAND),
			"ground", "standing ground movement uses the ground BlendSpace")
	assert_eq(ArmoredRig._animation_state_for(PlayerSimState.Move.GROUND, PlayerSimState.Stance.CROUCH),
			"crouch", "crouched ground movement uses the crouch BlendSpace")
	assert_eq(ArmoredRig._animation_state_for(PlayerSimState.Move.AIR, PlayerSimState.Stance.STAND),
			"air", "airborne movement uses the jump pose")
	assert_eq(ArmoredRig._animation_state_for(PlayerSimState.Move.SLIDE, PlayerSimState.Stance.SLIDE),
			"crouch", "sliding uses the crouch fallback")
	assert_eq(ArmoredRig._animation_state_for(PlayerSimState.Move.MANTLE, PlayerSimState.Stance.STAND),
			"mantle", "mantling uses the dedicated vault clip")


func test_first_person_mantle_plays_on_arm_only_rig() -> void:
	var rig := MeshyRig.new("vanguard")
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	assert_true(rig.make_first_person(), "core-four rig builds its first-person arm mesh")
	assert_true(rig.has_first_person_mantle(), "first-person rig exposes its dedicated mantle clip")
	var finger := rig._skeleton.find_bone("RightHandMiddle1")
	var trigger_finger := rig._skeleton.find_bone("RightHandIndex1")
	var open_finger_rest: Transform3D = rig._finger_rest_poses[finger]
	var trigger_rest: Transform3D = rig._finger_rest_poses[trigger_finger]
	rig.set_first_person_mantle(true)
	rig.animate(_state(PlayerSimState.Move.MANTLE, Vector3.ZERO), 1.0 / 60.0, 1.8)
	assert_true(rig._tree.active, "mantle temporarily enables the animation tree")
	assert_eq(rig._state_name, "mantle", "first-person arms enter the mantle state")
	assert_eq(rig._skeleton.get_bone_rest(finger), open_finger_rest, "fingers open for the vault")
	assert_true(rig._skeleton.get_bone_pose_rotation(finger).is_equal_approx(open_finger_rest.basis.get_rotation_quaternion()),
			"open finger pose matches its restored authored rest")
	rig.set_first_person_mantle(false)
	assert_false(rig._tree.active, "first-person IK mode resumes after mantle")
	var curled_rest: Transform3D = rig._skeleton.get_bone_rest(finger)
	assert_ne(curled_rest, open_finger_rest, "weapon grip curls are restored after the vault")
	assert_true(rig._skeleton.get_bone_pose_rotation(finger).is_equal_approx(curled_rest.basis.get_rotation_quaternion()),
			"weapon curl pose matches the curled rest")
	assert_eq(rig._skeleton.get_bone_rest(trigger_finger), trigger_rest, "right index remains extended for trigger discipline")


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


## An uninitialized core rig must refuse first-person conversion without
## dereferencing its model, skeleton, or AnimationTree.
func test_meshy_tier_fallback_order_keeps_a_valid_quality_path() -> void:
	assert_eq(MeshyRig._tier_fallback_order("low"), PackedStringArray(["low", "medium", "high"]))
	assert_eq(MeshyRig._tier_fallback_order("medium"), PackedStringArray(["medium", "high", "low"]))
	assert_eq(MeshyRig._tier_fallback_order("high"), PackedStringArray(["high", "medium", "low"]))
	assert_eq(MeshyRig._tier_fallback_order("unknown"), PackedStringArray(["medium", "high", "low"]))


## A complete skinned body remains renderable when its optional animation
## graph/modifier is unavailable on a target device.
func test_meshy_body_readiness_does_not_require_animation_tree() -> void:
	var rig := MeshyRig.new("sentinel")
	add_child_autofree(rig)
	var model := Node3D.new()
	rig.add_child(model)
	var skeleton := Skeleton3D.new()
	model.add_child(skeleton)
	var body := MeshInstance3D.new()
	body.mesh = BoxMesh.new()
	body.skin = Skin.new()
	model.add_child(body)
	rig._model = model
	rig._skeleton = skeleton
	rig._setup_ready = true
	assert_null(rig._tree, "fixture has no AnimationTree")
	assert_null(rig._hold, "fixture has no HoldWeapon modifier")
	assert_true(rig.is_setup_ready(), "the valid visible body is not hidden by optional animation setup")


func test_meshy_uninitialized_rig_rejects_first_person_safely() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		assert_false(rig.is_setup_ready(), character + ": new rig is not ready before setup")
		assert_false(rig.make_first_person(), character + ": first-person conversion refuses an uninitialized rig")
		assert_false(rig.has_first_person_mantle(), character + ": mantle is unavailable before setup")
		rig.set_detail(false, 0)
		rig.animate(_state(PlayerSimState.Move.GROUND, Vector3.ZERO), 1.0 / 60.0, 1.8)
		rig.set_first_person_mantle(true)


## A failed arm extraction must restore the selected third-person body mesh.
func test_meshy_failed_first_person_extraction_restores_body_mesh() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		assert_true(rig.is_setup_ready(), character + ": setup commits a complete rig")
		if not rig.is_setup_ready():
			continue
		var meshes := rig._model.find_children("*", "MeshInstance3D", true, false)
		assert_eq(meshes.size(), 1, character + ": one body mesh is present")
		if meshes.size() != 1:
			continue
		var mesh_instance := meshes[0] as MeshInstance3D
		var original_mesh := mesh_instance.mesh
		var high_mesh: Mesh = load(MeshyRig.tier_mesh_path(character, "high"))
		var cache_key := high_mesh.get_instance_id()
		var had_cache := ArmoredRig._arms_cache.has(cache_key)
		var previous_cache: Variant = ArmoredRig._arms_cache.get(cache_key)
		ArmoredRig._arms_cache[cache_key] = ArrayMesh.new()
		assert_false(rig.make_first_person(), character + ": invalid cached cut is rejected")
		assert_same(mesh_instance.mesh, original_mesh, character + ": failed extraction restores the body mesh")
		if had_cache:
			ArmoredRig._arms_cache[cache_key] = previous_cache
		else:
			ArmoredRig._arms_cache.erase(cache_key)


## Rest correction must align the complete bone frame, not only the child
## direction. A pure axial roll leaves the direction unchanged but changes
## the hand's local grip frame.
func test_meshy_rest_frame_correction_preserves_bone_roll() -> void:
	var source_rest := Basis.IDENTITY
	var target_rest := Basis(Vector3.UP, PI * 0.5)
	assert_true(source_rest.y.is_equal_approx(target_rest.y),
			"the fixture keeps the bone direction identical")
	var direction_only := Basis(Quaternion(target_rest.y, source_rest.y))
	assert_false((direction_only * target_rest).is_equal_approx(source_rest),
			"direction-only correction cannot resolve axial roll")
	var full_frame := Basis(MeshyRig._rest_frame_correction(source_rest, target_rest))
	assert_true((full_frame * target_rest).is_equal_approx(source_rest),
			"full rest-frame correction aligns all three axes including roll")


## Every finger joint's curl axis must be expressed in its actual parent
## frame. A rotated finger parent must rotate the hand-space axis accordingly.
func test_meshy_finger_curl_axis_uses_parent_rest_frame() -> void:
	var skeleton := Skeleton3D.new()
	var hand := skeleton.add_bone("RightHand")
	var finger := skeleton.add_bone("RightHandIndex1")
	skeleton.set_bone_parent(finger, hand)
	skeleton.set_bone_rest(finger, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.UP))
	var axis_parent := MeshyRig._axis_in_hand_parent(skeleton, hand, finger, Vector3.RIGHT)
	assert_true(axis_parent.is_equal_approx(Vector3.DOWN),
			"hand-local X is converted to the rotated finger-parent frame")
	skeleton.free()


## The rifle grip keeps the right index finger extended and away from the trigger.
func test_meshy_rifle_grip_keeps_index_off_trigger() -> void:
	assert_eq(MeshyRig.GRIP_CURL["Index"], [0.0, 0.0, 0.0],
			"the right index finger stays in its authored extended rest pose")
	assert_gt(MeshyRig.GRIP_CURL["Middle"][0], 0.0,
			"the remaining right fingers still curl around the pistol grip")


## Curl axes for distal phalanges must use the parent frames captured
## before proximal phalanges are modified during the same curl operation.
func test_meshy_finger_curl_parent_frames_are_stable_during_mutation() -> void:
	var skeleton := Skeleton3D.new()
	var hand := skeleton.add_bone("RightHand")
	var proximal := skeleton.add_bone("RightHandIndex1")
	skeleton.set_bone_parent(proximal, hand)
	var distal := skeleton.add_bone("RightHandIndex2")
	skeleton.set_bone_parent(distal, proximal)
	skeleton.set_bone_rest(proximal, Transform3D(Basis.IDENTITY, Vector3.RIGHT))
	skeleton.set_bone_rest(distal, Transform3D(Basis.IDENTITY, Vector3.RIGHT))
	var curl := {"Index": [25.0, 50.0, 35.0]}
	var parent_frames := MeshyRig._finger_parent_rest_frames(skeleton, "Right", curl)
	assert_true(parent_frames.has(proximal), "distal phalanx parent frame is captured")
	var hand_frame := skeleton.get_bone_global_rest(hand).basis.orthonormalized()
	var captured_frame: Basis = parent_frames[proximal]
	var captured_axis := MeshyRig._axis_in_rest_frame(hand_frame, captured_frame, Vector3.RIGHT)

	# Simulate the proximal joint's curl before the distal joint is processed.
	skeleton.set_bone_rest(proximal, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.RIGHT))
	var mutated_parent_frame := skeleton.get_bone_global_rest(proximal).basis.orthonormalized()
	var live_axis := MeshyRig._axis_in_rest_frame(hand_frame, mutated_parent_frame, Vector3.RIGHT)
	var stable_axis := MeshyRig._axis_in_rest_frame(hand_frame, parent_frames[proximal], Vector3.RIGHT)
	assert_false(live_axis.is_equal_approx(captured_axis),
			"re-reading the parent after proximal mutation changes the distal bend axis")
	assert_true(stable_axis.is_equal_approx(captured_axis),
			"the captured original parent frame keeps distal curl independent of loop order")
	skeleton.free()


## Weapon markers may live below transformed subassemblies, but each
## required marker must resolve uniquely in weapon-root space.
func test_weapon_markers_support_nested_transforms() -> void:
	var weapon := Node3D.new()
	var assembly := Node3D.new()
	assembly.position = Vector3(0.2, -0.1, 0.3)
	assembly.rotation = Vector3(0.1, 0.2, -0.15)
	weapon.add_child(assembly)
	for marker_name: String in ["Muzzle", "Grip", "Support"]:
		var marker := Node3D.new()
		marker.name = marker_name
		marker.position = Vector3(0.1, 0.02, -0.03)
		assembly.add_child(marker)
	assert_true(WeaponModels.marker_errors(weapon).is_empty(), "nested unique weapon markers pass validation before tree attachment")
	var grip := WeaponModels.find_marker(weapon, "Grip")
	assert_true(grip != null, "nested Grip marker resolves")
	var relative := WeaponModels.marker_transform_in_root(weapon, grip)
	var expected := assembly.transform * grip.transform
	assert_true(relative.origin.is_equal_approx(expected.origin),
			"nested marker position is composed through the complete local hierarchy")
	assert_true(relative.basis.is_equal_approx(expected.basis),
			"nested marker orientation and scale are composed through the hierarchy")
	weapon.free()


## Missing or duplicate marker names are rejected rather than dereferenced.
func test_weapon_marker_contract_rejects_missing_and_duplicate_markers() -> void:
	var weapon := Node3D.new()
	for marker_name: String in ["Muzzle", "Grip"]:
		var marker := Node3D.new()
		marker.name = marker_name
		weapon.add_child(marker)
	add_child_autofree(weapon)
	var errors := WeaponModels.marker_errors(weapon)
	assert_true(_validation_errors_contain(errors, "Support"), "missing Support marker is reported")
	var duplicate_branch := Node3D.new()
	duplicate_branch.name = "DuplicateMarkerBranch"
	weapon.add_child(duplicate_branch)
	var duplicate := Node3D.new()
	duplicate.name = "Grip"
	duplicate_branch.add_child(duplicate)
	errors = WeaponModels.marker_errors(weapon)
	assert_true(_validation_errors_contain(errors, "Grip"), "duplicate Grip marker is rejected as ambiguous")
	assert_true(WeaponModels.find_marker(weapon, "Grip") == null, "ambiguous marker lookup returns null")


## A malformed replacement must not destroy the weapon already in the rig.
func test_armored_rig_rejects_weapon_replacement_transactionally() -> void:
	var rig := ArmoredRig.new()
	add_child_autofree(rig)
	var skeleton := Skeleton3D.new()
	rig.add_child(skeleton)
	rig._skeleton = skeleton
	var root_bone := skeleton.add_bone("Root")
	for side: String in ["Right", "Left"]:
		var upper := skeleton.add_bone(side + "Upper")
		skeleton.set_bone_parent(upper, root_bone)
		var fore := skeleton.add_bone(side + "Fore")
		skeleton.set_bone_parent(fore, upper)
		var hand := skeleton.add_bone(side + "Hand")
		skeleton.set_bone_parent(hand, fore)
		rig._arms.append(PackedInt32Array([upper, fore, hand, root_bone]))
		rig._arm_rests.append([Transform3D.IDENTITY, Transform3D.IDENTITY, Transform3D.IDENTITY,
				Vector3.ZERO, 0.4, 0.4, Basis.IDENTITY, Vector3.RIGHT, Basis.IDENTITY, Vector3.RIGHT, Basis.IDENTITY])
	rig._b_hips = root_bone
	rig._b_spine = PackedInt32Array([root_bone])
	rig._weapon_arm_setup_ready = rig._validate_weapon_arm_setup()
	assert_true(rig._weapon_arm_setup_valid(), "synthetic rig passes the one-time arm-cache validation")
	var valid_weapon := Node3D.new()
	for marker_name: String in ["Muzzle", "Grip", "Support"]:
		var marker := Node3D.new()
		marker.name = marker_name
		valid_weapon.add_child(marker)
	assert_true(rig.hold_model(valid_weapon), "a complete weapon is accepted")
	var held_before: Node3D = rig._weapon_node
	var invalid_weapon := Node3D.new()
	for marker_name: String in ["Muzzle", "Grip"]:
		var marker := Node3D.new()
		marker.name = marker_name
		invalid_weapon.add_child(marker)
	assert_false(rig.hold_model(invalid_weapon), "a weapon missing Support is rejected")
	assert_same(rig._weapon_node, held_before, "the previous weapon remains assigned")
	assert_same(held_before.get_parent(), rig, "the previous weapon remains attached")
	invalid_weapon.free()
	rig._weapon_id = &"pulse_rifle"
	assert_true(rig.hold_model(null), "empty-hand state can be selected")
	assert_true(rig._weapon_node == null, "empty-hand state releases the weapon")
	assert_eq(rig._weapon_id, &"", "empty-hand state clears the previous weapon id")
	assert_true(rig._muzzle_marker == null, "empty-hand state clears cached marker references")


## The support wrist must be clamped along the weapon line from the Grip
## marker, not from the right wrist (which is offset by the palm centre).
func test_first_person_support_reach_uses_weapon_grip_anchor() -> void:
	var rig := ArmoredRig.new()
	add_child_autofree(rig)
	var skeleton := Skeleton3D.new()
	rig.add_child(skeleton)
	rig._skeleton = skeleton
	var hips := skeleton.add_bone("Hips")
	var spine := skeleton.add_bone("Spine")
	skeleton.set_bone_parent(spine, hips)
	for side: String in ["Right", "Left"]:
		var upper := skeleton.add_bone(side + "Upper")
		skeleton.set_bone_parent(upper, hips)
		var fore := skeleton.add_bone(side + "Fore")
		skeleton.set_bone_parent(fore, upper)
		var hand := skeleton.add_bone(side + "Hand")
		skeleton.set_bone_parent(hand, fore)
		rig._arms.append(PackedInt32Array([upper, fore, hand, hips]))
		rig._arm_rests.append([Transform3D.IDENTITY, Transform3D.IDENTITY, Transform3D.IDENTITY,
				Vector3.ZERO, 0.4, 0.4, Basis.IDENTITY, Vector3.RIGHT, Basis.IDENTITY, Vector3.RIGHT, Basis.IDENTITY])
	rig._b_hips = hips
	rig._b_spine = PackedInt32Array([spine])
	skeleton.force_update_bone_child_transform(hips)
	rig._weapon_arm_setup_ready = rig._validate_weapon_arm_setup()
	assert_true(rig._weapon_arm_setup_valid(), "synthetic arm chains pass validation")
	var handle := Vector3.ZERO
	var support := Vector3(0.0, 0.0, 2.0)
	var right_wrist := Vector3(0.5, 0.0, 0.0)
	var expected := Vector3(0.0, 0.0, 0.768)
	var actual: Vector3 = rig._support_wrist_in_reach(support, support, handle, Transform3D.IDENTITY)
	var wrong_anchor: Vector3 = rig._support_wrist_in_reach(support, support, right_wrist, Transform3D.IDENTITY)
	assert_almost_eq(actual, expected, Vector3.ONE * 0.001,
			"support wrist clamps from the weapon Grip marker to the reachable annulus")
	assert_false(actual.is_equal_approx(wrong_anchor),
			"support wrist is not clamped from the offset right wrist")


## Every shipped weapon definition must build all three unique markers
## with useful muzzle-to-grip and support-to-grip geometry.
func test_all_weapon_models_satisfy_grip_marker_contract() -> void:
	for id: StringName in WeaponModels.MODELS:
		var weapon := WeaponModels.instantiate(id)
		assert_true(weapon != null, "%s instantiates" % id)
		if weapon == null:
			continue
		var errors := WeaponModels.marker_errors(weapon)
		assert_true(errors.is_empty(), "%s marker contract: %s" % [id, "; ".join(errors)])
		var muzzle := WeaponModels.find_marker(weapon, "Muzzle")
		var grip := WeaponModels.find_marker(weapon, "Grip")
		var support := WeaponModels.find_marker(weapon, "Support")
		if muzzle != null and grip != null and support != null:
			var muzzle_offset := WeaponModels.marker_transform_in_root(weapon, muzzle).origin - WeaponModels.marker_transform_in_root(weapon, grip).origin
			var support_offset := WeaponModels.marker_transform_in_root(weapon, support).origin - WeaponModels.marker_transform_in_root(weapon, grip).origin
			assert_gt(muzzle_offset.length(), 0.05, "%s muzzle is separated from its grip" % id)
			assert_between(support_offset.length(), 0.015, 0.25, "%s support marker offset stays within the configured weapon range" % id)
		weapon.free()


## All four selectable Meshy characters must expose valid two-bone chains
## and finite positive segment lengths to the shared weapon IK solver.
func test_core_characters_have_valid_weapon_ik_chains() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		assert_true(rig.is_setup_ready(), "%s rig setup succeeds" % character)
		if rig._skeleton == null:
			assert_true(false, "%s has a target skeleton for Hips cache validation" % character)
			continue
		assert_true(rig._b_hips >= 0, "%s caches a valid Hips bone index" % character)
		assert_eq(rig._b_hips, rig._skeleton.find_bone("Hips"), "%s caches the Hips bone used by IK refresh" % character)
		assert_true(rig._weapon_arm_setup_valid(), "%s has two complete weapon IK chains" % character)


func test_meshy_retarget() -> void:
	var rig := MeshyRig.new("vanguard")
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	var lib: AnimationLibrary = MeshyRig._libraries["vanguard"]
	for clip: String in ArmoredRig.CLIPS:
		assert_true(lib.has_animation(clip), clip)
	for clip: String in ArmoredRig.DIRECTIONAL_CLIPS:
		assert_true(lib.has_animation(clip), "directional clip: " + clip)
	assert_true(lib.has_animation(ArmoredRig.MANTLE_CLIP), "core Meshy rig has the retargeted SafetyVault clip")
	var mantle := lib.get_animation(ArmoredRig.MANTLE_CLIP)
	assert_almost_eq(mantle.length, 22.0 / 30.0, 0.02, "vault source duration is preserved")
	assert_eq(mantle.loop_mode, Animation.LOOP_NONE, "vault clip is one-shot")
	var walk_back := lib.get_animation("Walk_Back")
	var jog_back := lib.get_animation("Jog_Back")
	assert_not_null(walk_back, "standing backward movement has a dedicated walking clip")
	assert_not_null(jog_back, "standing backward movement retains a dedicated running clip")
	if walk_back != null and jog_back != null:
		assert_gt(walk_back.length, jog_back.length,
				"backward walk uses a longer, slower cycle than backward jog")
	var idle := lib.get_animation("Idle")
	assert_eq(idle.get_track_count(), MeshyRig.BONE_MAP.size() + 1, "a rotation per mapped bone plus hips position")
	var hips: Vector3 = idle.track_get_key_value(idle.get_track_count() - 1, 0)
	assert_between(hips.y, 85.0, 110.0, "hips stay near the model's rest height (cm)")
	rig.set_weapon(Loadouts.PISTOL.id)
	assert_almost_eq((MeshyRig._grips["vanguard"] as Transform3D).basis.get_scale().x, MeshyRig.MESHY_GRIP_SCALE * 100.0, 0.5,
			"grip scaled into centimetres")


func test_meshy_animation_library_validation_rejects_incomplete_resources() -> void:
	var missing_clip := AnimationLibrary.new()
	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_CACHE_VERSION)
	missing_clip.set_meta("grip", Transform3D.IDENTITY)
	for clip: String in ArmoredRig.CLIPS:
		if clip != "Pistol_Aim_Up":
			missing_clip.add_animation(clip, _valid_meshy_animation())
	var errors := MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "Pistol_Aim_Up"), "missing runtime clip is rejected")

	missing_clip.add_animation("Pistol_Aim_Up", _valid_meshy_animation())
	assert_true(MeshyRig._animation_library_errors(missing_clip).is_empty(),
			"complete clips with all mapped bone tracks and identity grip are accepted")
	assert_true(str(MeshyRig._animation_library_errors(missing_clip, "", true)).contains("Mantle"),
			"core-four validation requires a versioned mantle clip")
	missing_clip.set_meta("mantle_version", MeshyRig.MANTLE_CACHE_VERSION)
	missing_clip.add_animation(ArmoredRig.MANTLE_CLIP, _valid_meshy_animation())
	assert_true(MeshyRig._animation_library_errors(missing_clip, "", true).is_empty(),
			"versioned core-four library accepts a valid one-shot mantle clip")
	assert_true(MeshyRig._animation_library_errors(missing_clip, "Skeleton3D").is_empty(),
			"all animation tracks target the expected Skeleton3D path")
	assert_true(str(MeshyRig._animation_library_errors(missing_clip, "Armature/Skeleton3D")).contains("targets node path"),
			"animation tracks targeting another skeleton path are rejected")

	var empty_clip := Animation.new()
	empty_clip.length = 1.0
	missing_clip.remove_animation("Pistol_Aim_Up")
	missing_clip.add_animation("Pistol_Aim_Up", empty_clip)
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "missing rotation track"),
			"an empty animation cannot pass by name alone")

	var invalid_rotation := _valid_meshy_animation()
	for track_index in invalid_rotation.get_track_count():
		if invalid_rotation.track_get_type(track_index) == Animation.TYPE_ROTATION_3D:
			invalid_rotation.track_set_key_value(track_index, 0, Quaternion(0.0, 0.0, 0.0, 0.0))
			break
	missing_clip.remove_animation("Pistol_Aim_Up")
	missing_clip.add_animation("Pistol_Aim_Up", invalid_rotation)
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "invalid rotation key"),
			"zero-length quaternion keys are rejected")

	var invalid_position := _valid_meshy_animation()
	for track_index in invalid_position.get_track_count():
		if invalid_position.track_get_type(track_index) == Animation.TYPE_POSITION_3D:
			invalid_position.track_set_key_value(track_index, 0, Vector3(INF, 0.0, 0.0))
			break
	missing_clip.remove_animation("Pistol_Aim_Up")
	missing_clip.add_animation("Pistol_Aim_Up", invalid_position)
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "non-finite key"),
			"non-finite pelvis position keys are rejected")

	var invalid_time := _valid_meshy_animation()
	invalid_time.track_set_key_time(0, 0, 2.0)
	missing_clip.remove_animation("Pistol_Aim_Up")
	missing_clip.add_animation("Pistol_Aim_Up", invalid_time)
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "invalid key time"),
			"key times beyond the clip duration are rejected")

	missing_clip.remove_animation("Pistol_Aim_Up")
	missing_clip.add_animation("Pistol_Aim_Up", _valid_meshy_animation())
	missing_clip.set_meta("grip", Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))
	errors = MeshyRig._animation_library_errors(missing_clip)
	assert_true(_validation_errors_contain(errors, "singular"), "singular weapon grip is rejected")

	missing_clip.set_meta("grip", Transform3D.IDENTITY)
	assert_true(MeshyRig._animation_library_errors(null).size() > 0, "non-library resources are rejected")
	assert_true(MeshyRig._animation_library_errors(missing_clip).is_empty(),
			"restoring valid tracks, version, and grip makes the library valid")
	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_CACHE_VERSION - 1)
	assert_true(str(MeshyRig._animation_library_errors(missing_clip)).contains("outdated retarget cache version"),
			"older retarget algorithm versions are rejected")
	missing_clip.set_meta("retarget_version", MeshyRig.RETARGET_CACHE_VERSION)
	missing_clip.remove_meta("retarget_version")
	assert_true(str(MeshyRig._animation_library_errors(missing_clip)).contains("retarget cache version"),
			"unversioned baked libraries are rejected")


func test_meshy_in_memory_animation_cache_revalidates_skeleton_path() -> void:
	const cache_key := "__cache_path_regression__"
	var library := AnimationLibrary.new()
	library.set_meta("retarget_version", MeshyRig.RETARGET_CACHE_VERSION)
	library.set_meta("grip", Transform3D.IDENTITY)
	for clip: String in ArmoredRig.CLIPS:
		library.add_animation(clip, _valid_meshy_animation())
	MeshyRig._libraries[cache_key] = library
	MeshyRig._grips[cache_key] = Transform3D.IDENTITY

	MeshyRig._grips.erase(cache_key)
	assert_eq(MeshyRig._take_cached_library(cache_key, "Skeleton3D"), library,
			"a valid in-memory cache is reused for its matching skeleton path")
	assert_true(MeshyRig._grips.has(cache_key),
			"validated cache restores its grip metadata from the library")
	assert_null(MeshyRig._take_cached_library(cache_key, "Skeleton3D", true),
			"an explicit rebake bypasses the in-memory cache")
	assert_true(MeshyRig._libraries.has(cache_key),
			"rebake bypass does not destroy the old cache before replacement succeeds")
	assert_null(MeshyRig._take_cached_library(cache_key, "Armature/Skeleton3D"),
			"a cache for another skeleton path is rejected")
	assert_false(MeshyRig._libraries.has(cache_key),
			"invalid in-memory cache is evicted")
	assert_false(MeshyRig._grips.has(cache_key),
			"grip metadata cache is evicted with invalid animation data")


func test_meshy_source_animation_preflight_rejects_missing_and_invalid_clips() -> void:
	var player := AnimationPlayer.new()
	add_child_autofree(player)
	var library := AnimationLibrary.new()
	assert_eq(player.add_animation_library("", library), OK, "default AnimationLibrary registers")
	assert_eq(player.get_animation_library(""), library, "AnimationPlayer retains the test library")
	for clip: String in ArmoredRig.CLIPS:
		library.add_animation(clip, _valid_meshy_source_animation())
	assert_true(MeshyRig._source_animation_errors(player, "Skeleton3D").is_empty(),
			"mapped rotations and the source-key pelvis position track are accepted")

	library.remove_animation("Pistol_Aim_Up")
	var errors := MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "missing required source animation 'Pistol_Aim_Up'"),
			"missing required source clips are rejected before retarget sampling")

	# Godot enforces ANIM_MIN_LENGTH (0.001) in Animation.set_length().
	# Use a non-finite duration to exercise the validator's invalid-duration path.
	var invalid_duration := Animation.new()
	invalid_duration.length = INF
	assert_true(not is_finite(invalid_duration.length), "fixture retains a non-finite duration")
	assert_eq(library.add_animation("Pistol_Aim_Up", invalid_duration), OK,
			"invalid-duration source clip registers in the default library")
	var registered_invalid_duration := library.get_animation("Pistol_Aim_Up")
	assert_eq(registered_invalid_duration, invalid_duration, "default library retains the invalid-duration fixture")
	assert_true(not is_finite(registered_invalid_duration.length), "registered source clip remains non-finite")
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "invalid duration"),
			"non-finite source clip durations are rejected before frame-count calculation")

	library.remove_animation("Pistol_Aim_Up")
	assert_eq(library.add_animation("Pistol_Aim_Up", _valid_meshy_source_animation()), OK,
			"restore the valid source clip before subsequent validation cases")

	var partial_tracks := _valid_meshy_source_animation()
	for track_index in range(partial_tracks.get_track_count() - 1, -1, -1):
		if partial_tracks.track_get_type(track_index) == Animation.TYPE_ROTATION_3D \
				and String(partial_tracks.track_get_path(track_index).get_concatenated_subnames()) == "Head":
			partial_tracks.remove_track(track_index)
			break
	library.remove_animation("Idle")
	library.add_animation("Idle", partial_tracks)
	assert_true(MeshyRig._source_animation_errors(player, "Skeleton3D").is_empty(),
			"intentionally static source bones may retain their rest transforms")

	var no_mapped_rotations := _valid_meshy_source_animation()
	for track_index in range(no_mapped_rotations.get_track_count() - 1, -1, -1):
		if no_mapped_rotations.track_get_type(track_index) == Animation.TYPE_ROTATION_3D:
			no_mapped_rotations.remove_track(track_index)
	library.remove_animation("Idle")
	library.add_animation("Idle", no_mapped_rotations)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "has no mapped source rotation tracks"),
			"a source clip with no mapped rotation data is rejected")

	var wrong_path := _valid_meshy_source_animation()
	for track_index in wrong_path.get_track_count():
		if wrong_path.track_get_type(track_index) == Animation.TYPE_ROTATION_3D \
				and String(wrong_path.track_get_path(track_index).get_concatenated_subnames()) == "Head":
			wrong_path.track_set_path(track_index, NodePath("Armature/Skeleton3D:Head"))
			break
	library.remove_animation("Idle")
	library.add_animation("Idle", wrong_path)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "targets 'Armature/Skeleton3D'"),
			"a mapped source track targeting another node path is rejected")

	var duplicate_rotation := _valid_meshy_source_animation()
	var duplicate_index := duplicate_rotation.add_track(Animation.TYPE_ROTATION_3D)
	duplicate_rotation.track_set_path(duplicate_index, NodePath("Skeleton3D:Head"))
	duplicate_rotation.rotation_track_insert_key(duplicate_index, 0.0, Quaternion.IDENTITY)
	library.remove_animation("Idle")
	library.add_animation("Idle", duplicate_rotation)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "duplicate rotation track 'Head'"),
			"duplicate mapped source rotation tracks are rejected")

	var duplicate_pelvis := _valid_meshy_source_animation()
	var duplicate_position := duplicate_pelvis.add_track(Animation.TYPE_POSITION_3D)
	duplicate_pelvis.track_set_path(duplicate_position, NodePath("Skeleton3D:pelvis"))
	duplicate_pelvis.position_track_insert_key(duplicate_position, 0.0, Vector3.ZERO)
	library.remove_animation("Idle")
	library.add_animation("Idle", duplicate_pelvis)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "duplicate pelvis position tracks"),
			"duplicate pelvis position tracks are rejected")

	var invalid_rotation := _valid_meshy_source_animation()
	for track_index in invalid_rotation.get_track_count():
		if invalid_rotation.track_get_type(track_index) == Animation.TYPE_ROTATION_3D:
			invalid_rotation.track_set_key_value(track_index, 0, Quaternion(0.0, 0.0, 0.0, 0.0))
			break
	library.remove_animation("Idle")
	library.add_animation("Idle", invalid_rotation)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "invalid rotation key"),
			"zero-length source rotation keys are rejected")

	var invalid_position := _valid_meshy_source_animation()
	for track_index in invalid_position.get_track_count():
		if invalid_position.track_get_type(track_index) == Animation.TYPE_POSITION_3D:
			invalid_position.track_set_key_value(track_index, 0, Vector3(INF, 0.0, 0.0))
			break
	library.remove_animation("Idle")
	library.add_animation("Idle", invalid_position)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "pelvis position track has an invalid key"),
			"non-finite source pelvis positions are rejected")

	var invalid_time := _valid_meshy_source_animation()
	invalid_time.track_set_key_time(0, 0, 2.0)
	library.remove_animation("Idle")
	library.add_animation("Idle", invalid_time)
	errors = MeshyRig._source_animation_errors(player, "Skeleton3D")
	assert_true(_validation_errors_contain(errors, "invalid key time"),
			"source keys beyond the clip duration are rejected")

	assert_true(str(MeshyRig._source_animation_errors(null)).contains("source AnimationPlayer is null"),
			"null source AnimationPlayer is rejected")


func _valid_meshy_source_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 1.0
	for source_name: String in MeshyRig.BONE_MAP:
		var rotation_track := animation.add_track(Animation.TYPE_ROTATION_3D)
		animation.track_set_path(rotation_track, NodePath("Skeleton3D:" + source_name))
		animation.rotation_track_insert_key(rotation_track, 0.0, Quaternion.IDENTITY)
	var pelvis_track := animation.add_track(Animation.TYPE_POSITION_3D)
	animation.track_set_path(pelvis_track, NodePath("Skeleton3D:pelvis"))
	animation.position_track_insert_key(pelvis_track, 0.0, Vector3.ZERO)
	return animation


func _valid_meshy_animation() -> Animation:
	var animation := Animation.new()
	animation.length = 1.0
	for target_name: String in MeshyRig.BONE_MAP.values():
		var rotation_track := animation.add_track(Animation.TYPE_ROTATION_3D)
		animation.track_set_path(rotation_track, NodePath("Skeleton3D:" + target_name))
		animation.rotation_track_insert_key(rotation_track, 0.0, Quaternion.IDENTITY)
	var hips_track := animation.add_track(Animation.TYPE_POSITION_3D)
	animation.track_set_path(hips_track, NodePath("Skeleton3D:" + MeshyRig.BONE_MAP["pelvis"]))
	animation.position_track_insert_key(hips_track, 0.0, Vector3.ZERO)
	return animation


## Every selectable character must expose the complete retarget map, valid
## rest segments and the same required animation set.
## A failed core rig must not receive render, hit, or muzzle callbacks.
func test_player_visual_guards_failed_character_rig_callbacks() -> void:
	var visual := PlayerVisual.new()
	add_child_autofree(visual)
	var rig := MeshyRig.new("sentinel")
	visual.add_child(rig)
	visual.rig = rig
	visual._rig_ready = false
	var state := _state(PlayerSimState.Move.GROUND, Vector3.ZERO)
	visual.update_from(null, state, 1.0, 1.0)
	visual.flash_hit(true)
	visual.on_fire()
	assert_eq(visual.muzzle_position(), Vector3.INF, "failed rig has no muzzle position")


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
		assert_true(rig.is_setup_ready(), "%s: rig commits only after setup completes" % c)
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


## The imported core-character skeleton must preserve the exact mapped
## parent chain found in the supplied GLB hierarchy.
func test_meshy_target_parent_topology_is_enforced() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		var sk := rig._skeleton as Skeleton3D
		assert_not_null(sk, "%s: target skeleton is available" % character)
		if sk == null:
			continue
		for source_name: String in MeshyRig.PARENT:
			var target_name: String = MeshyRig.BONE_MAP[source_name]
			var expected_name: String = MeshyRig.BONE_MAP[MeshyRig.PARENT[source_name]]
			var bone := sk.find_bone(target_name)
			var expected_parent := sk.find_bone(expected_name)
			assert_true(bone >= 0 and expected_parent >= 0,
					"%s: mapped edge %s -> %s exists" % [character, expected_name, target_name])
			if bone < 0 or expected_parent < 0:
				continue
			var original_parent := sk.get_bone_parent(bone)
			var original_rest := sk.get_bone_rest(bone)
			assert_eq(original_parent, expected_parent,
					"%s: %s has its expected direct parent" % [character, target_name])
			sk.set_bone_parent(bone, -1)
			assert_eq(sk.get_bone_parent(bone), -1, "%s: test mutation removes parent of %s" % [character, target_name])
			var errors := MeshyRig._target_skeleton_errors(sk)
			assert_true(_validation_errors_contain(errors, "target bone '%s' has parent" % target_name),
					"%s: removing the parent of %s is rejected; errors=%s" % [character, target_name, str(errors)])
			sk.set_bone_parent(bone, original_parent)
			sk.set_bone_rest(bone, original_rest)


## The source animation skeleton must preserve the same direct mapped parent
## topology as the target rigs, including intermediate spine and limb bones.
func test_meshy_source_parent_topology_is_enforced() -> void:
	var source_scene := load(ArmoredRig.ANIM_SOURCE) as PackedScene
	assert_not_null(source_scene, "Universal Animation Library source scene loads")
	if source_scene == null:
		return
	var source_model := source_scene.instantiate()
	var skeletons := source_model.find_children("*", "Skeleton3D", true, false)
	assert_eq(skeletons.size(), 1, "animation source has exactly one Skeleton3D")
	if skeletons.size() != 1:
		source_model.free()
		return
	var skeleton := skeletons[0] as Skeleton3D
	var pelvis := skeleton.find_bone("pelvis")
	assert_gte(pelvis, 0, "source pelvis exists")
	if pelvis < 0:
		source_model.free()
		return
	var original_pelvis_parent := skeleton.get_bone_parent(pelvis)
	assert_true(original_pelvis_parent < 0 or skeleton.get_bone_parent(original_pelvis_parent) == -1,
			"source pelvis is a root bone or direct child of a root helper")
	var nested_root := skeleton.add_bone("ValidationNestedRoot")
	var invalid_parent := skeleton.add_bone("ValidationPelvisParent")
	skeleton.set_bone_parent(invalid_parent, nested_root)
	skeleton.set_bone_parent(pelvis, invalid_parent)
	var pelvis_errors := MeshyRig._source_skeleton_errors(skeleton)
	assert_true(str(pelvis_errors).contains("source pelvis"),
			"a nested helper chain above pelvis is rejected")
	skeleton.set_bone_parent(pelvis, original_pelvis_parent)
	skeleton.set_bone_parent(invalid_parent, -1)
	for source_name: String in MeshyRig.PARENT:
		var parent_name: String = MeshyRig.PARENT[source_name]
		var bone := skeleton.find_bone(source_name)
		var expected_parent := skeleton.find_bone(parent_name)
		assert_true(bone >= 0 and expected_parent >= 0,
				"source mapped edge %s -> %s exists" % [parent_name, source_name])
		if bone < 0 or expected_parent < 0:
			continue
		var original_parent := skeleton.get_bone_parent(bone)
		var original_rest := skeleton.get_bone_rest(bone)
		assert_eq(original_parent, expected_parent,
				"source bone %s has its expected direct parent" % source_name)
		skeleton.set_bone_parent(bone, -1)
		assert_eq(skeleton.get_bone_parent(bone), -1, "test mutation removes parent of source bone %s" % source_name)
		var errors := MeshyRig._source_skeleton_errors(skeleton)
		assert_true(_validation_errors_contain(errors, "source bone '%s' has parent" % source_name),
				"removing the parent of %s is rejected; errors=%s" % [source_name, str(errors)])
		skeleton.set_bone_parent(bone, original_parent)
		skeleton.set_bone_rest(bone, original_rest)
	source_model.free()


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
					var pose := sk.get_bone_pose_rotation(bone)
					var original_rest: Transform3D = rig._finger_rest_poses[bone]
					var curled_rest: Transform3D = sk.get_bone_rest(bone)
					assert_true(pose.is_equal_approx(curled_rest.basis.get_rotation_quaternion()),
							"%s %s %d pose matches its curled rest" % [side, finger, k + 1])
					if side == "Right" and finger == "Index":
						assert_eq(curled_rest, original_rest, "%s %s %d stays extended for trigger discipline" % [side, finger, k + 1])
					else:
						assert_ne(curled_rest, original_rest, "%s %s %d curled" % [side, finger, k + 1])
	var mesh: ArrayMesh = load(MeshyRig.finger_mesh_path(c))
	var skin: Skin = load(MeshyRig.finger_skin_path(c))
	var bind_errors := MeshyRig._finger_skin_errors(sk, skin)
	assert_true(bind_errors.is_empty(), "%s: finger Skin bind hierarchy is valid: %s" % [c, "; ".join(bind_errors)])
	var missing_skin_errors := MeshyRig._finger_skin_errors(sk, Skin.new())
	assert_false(missing_skin_errors.is_empty(), "%s: missing finger binds are rejected" % c)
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


func test_meshy_finger_curl_preserves_authored_rest_orientation() -> void:
	var rig := MeshyRig.new("sentinel")
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	var sk := rig._skeleton
	var bone := sk.find_bone("RightHandIndex1")
	for finger_bone: int in rig._finger_rest_poses:
		sk.set_bone_rest(finger_bone, rig._finger_rest_poses[finger_bone])
		sk.set_bone_pose_rotation(finger_bone, Quaternion.IDENTITY)
	var original: Transform3D = rig._finger_rest_poses[bone]
	var authored := Transform3D(Basis(Vector3.BACK, 0.37) * original.basis, original.origin)
	sk.set_bone_rest(bone, authored)

	var curl := {"Index": [35.0, 0.0, 0.0]}
	var frame := MeshyRig._hand_frame(sk, "Right")
	var hand := sk.find_bone("RightHand")
	var hand_frame := sk.get_bone_global_rest(hand).basis.orthonormalized()
	var parent := sk.get_bone_parent(bone)
	var parent_frames := MeshyRig._finger_parent_rest_frames(sk, "Right", curl)
	var axis_hand := frame.y.cross(frame.z).normalized()
	var axis_parent := MeshyRig._axis_in_rest_frame(hand_frame, parent_frames[parent], axis_hand)
	var expected := Transform3D(Basis(Quaternion(axis_parent, deg_to_rad(35.0))) * authored.basis, authored.origin)

	MeshyRig._curl(sk, "Right", curl)
	assert_true(sk.get_bone_rest(bone).is_equal_approx(expected),
			"curl composes with rather than replaces the authored finger rest orientation")
	assert_true(sk.get_bone_pose_rotation(bone).is_equal_approx(expected.basis.get_rotation_quaternion()),
			"finger pose matches the authored-plus-curl rest without a second delta")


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
	var sk := rig._skeleton
	var head: int = rig._b_head
	var modifier_runs := [0]
	var final_head_basis := [Basis.IDENTITY]
	assert_not_null(rig._hold, "far LOD rig owns its head/weapon modifier")
	if rig._hold == null:
		return
	rig._hold.modification_processed.connect(func() -> void:
		modifier_runs[0] += 1
		final_head_basis[0] = sk.get_bone_global_pose(head).basis
	)
	for i in 12:
		rig.animate(s, 1.0 / 60.0, 1.8)
		await wait_process_frames(1)
	var hand_world := sk.global_transform * sk.get_bone_global_pose(rig._arms[0][2]).origin
	var grip_world := (rig._weapon_node.get_node("Grip") as Node3D).global_position
	assert_lt(hand_world.distance_to(grip_world), 0.12, "far LOD keeps weapon grip at the right hand")
	var to_rig := rig.global_transform.affine_inverse() * sk.global_transform
	# Compare the final pose emitted by SkeletonModifier3D, not an intermediate
	# pose read before the modifier's deferred pass has completed.
	var rest_up_rig := (to_rig.basis * sk.get_bone_global_rest(head).basis.orthonormalized()).y
	assert_gt(modifier_runs[0], 0, "far LOD head modifier ran after AnimationTree evaluation")
	var head_up_rig: Vector3 = (to_rig.basis * final_head_basis[0]).orthonormalized().y
	var head_angle := rad_to_deg(head_up_rig.angle_to(rest_up_rig))
	assert_lt(head_angle, 3.0,
			"far LOD head upright; angle=%.4f pose=%s parent=%s rest=%s twist=%.4f pitch=%.4f" % [
				head_angle, str(final_head_basis[0]), str(sk.get_bone_global_pose(rig._b_head_parent).basis),
				str(sk.get_bone_rest(head).basis), rig._twist, rig._look_pitch])

## The weapon modifier stays active for scheduled far LOD, but pauses when the rig is inactive.
func test_weapon_modifier_pauses_at_zero_animation_detail_and_resumes() -> void:
	var rig := CharacterRig.create("sentinel") as ArmoredRig
	add_child_autofree(rig)
	rig.setup(Color.WHITE)
	assert_not_null(rig._hold, "character rig creates its weapon modifier")
	assert_not_null(rig._tree, "character rig creates its AnimationTree")
	if rig._hold == null or rig._tree == null:
		return
	rig._anim_dt = 8.0
	rig.set_detail(false, 0)
	assert_false(rig._hold.active, "zero animation detail disables the modifier")
	rig._advance(0.016)
	assert_eq(rig._anim_dt, 0.0, "paused animation detail discards accumulated delta")
	rig.set_detail(false, 6)
	assert_true(rig._hold.active, "off-screen animation detail keeps weapon attachment active")
	var was_active := rig._tree.active
	rig._tree.active = false
	rig._anim_dt = 4.0
	rig._advance(0.016)
	assert_eq(rig._anim_dt, 0.0, "inactive AnimationTree does not retain a resume backlog")
	rig._tree.active = was_active
	rig.set_detail(true, 1)
	assert_true(rig._hold.active, "near animation detail keeps weapon attachment active")


func test_skeleton_child_transform_refresh_propagates_parent_rotation() -> void:
	var skeleton := Skeleton3D.new()
	add_child_autofree(skeleton)
	var root := skeleton.add_bone("root")
	var child := skeleton.add_bone("child")
	skeleton.set_bone_parent(child, root)
	skeleton.set_bone_rest(root, Transform3D.IDENTITY)
	skeleton.set_bone_rest(child, Transform3D(Basis.IDENTITY, Vector3.UP))
	skeleton.reset_bone_poses()
	skeleton.force_update_bone_child_transform(root)
	var before := skeleton.get_bone_global_pose(child)
	skeleton.set_bone_pose_rotation(root, Quaternion(Vector3.BACK, PI * 0.5))
	skeleton.force_update_bone_child_transform(root)
	var after := skeleton.get_bone_global_pose(child)
	assert_true(before.origin.is_finite() and after.origin.is_finite(), "child global pose remains finite")
	assert_false(before.origin.is_equal_approx(after.origin), "child global position follows the updated parent rotation")


func test_pose_rotation_converts_absolute_target_through_parent_pose() -> void:
	var skeleton := Skeleton3D.new()
	add_child_autofree(skeleton)
	var root := skeleton.add_bone("root")
	var child := skeleton.add_bone("child")
	skeleton.set_bone_parent(child, root)
	var parent_rest := Basis(Vector3.UP, 0.43) * Basis(Vector3.RIGHT, -0.27)
	var child_rest := Basis(Vector3.BACK, 0.58) * Basis(Vector3.UP, -0.31)
	var target := Basis(Vector3.RIGHT, 0.71) * Basis(Vector3.UP, 0.22)
	skeleton.set_bone_rest(root, Transform3D(parent_rest, Vector3.ZERO))
	skeleton.set_bone_rest(child, Transform3D(child_rest, Vector3.UP))
	skeleton.reset_bone_poses()

	var pose := ArmoredRig._pose_rotation_from_global_basis(parent_rest, target)
	skeleton.set_bone_pose_rotation(child, pose)
	skeleton.force_update_bone_child_transform(root)
	assert_true(skeleton.get_bone_global_pose(child).basis.orthonormalized().is_equal_approx(target.orthonormalized()),
			"Godot 4 absolute local Bone Pose reconstructs the requested skeleton-space orientation")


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


## The full Meshy body mesh must retain every mapped body bind, not only finger binds.
## The first phalanx of each finger is parented directly to the hand bone.
## Validate the source Skin before adding the finger bones, then confirm the
## generated hierarchy matches that contract for the core-four source data.
func test_meshy_finger_skin_first_joint_uses_hand_parent() -> void:
	var skeleton := Skeleton3D.new()
	for body_bone: String in MeshyRig.BONE_MAP.values():
		if skeleton.find_bone(body_bone) < 0:
			skeleton.add_bone(body_bone)
	for helper_bone: String in ["head_end", "headfront"]:
		skeleton.add_bone(helper_bone)
	var skin := load(MeshyRig.finger_skin_path("sentinel")) as Skin
	assert_not_null(skin, "Sentinel finger Skin loads")
	if skin == null:
		skeleton.free()
		return
	var errors := MeshyRig._finger_skin_errors(skeleton, skin)
	assert_true(errors.is_empty(), "source Skin validates before finger bones are added: %s" % "; ".join(errors))
	if not errors.is_empty():
		skeleton.free()
		return
	assert_true(MeshyRig._add_finger_bones(skeleton, skin), "all 30 finger bones are added from the validated Skin")
	for side: String in ["Right", "Left"]:
		var hand := skeleton.find_bone(side + "Hand")
		for finger: String in MeshyRig.GRIP_CURL:
			var first_joint := skeleton.find_bone("%sHand%s1" % [side, finger])
			assert_gt(first_joint, -1, "%s %s first joint exists" % [side, finger])
			if first_joint >= 0:
				assert_eq(skeleton.get_bone_parent(first_joint), hand,
						"%s %s first joint is parented directly to the hand" % [side, finger])
	skeleton.free()


func test_meshy_finger_skin_validation_requires_mapped_body_binds() -> void:
	var rig := MeshyRig.new("sentinel")
	add_child_autofree(rig)
	rig.setup(Color.ORANGE)
	assert_not_null(rig._skeleton, "Sentinel target skeleton is available")
	if rig._skeleton == null:
		return
	var source_skin := load(MeshyRig.finger_skin_path("sentinel")) as Skin
	assert_not_null(source_skin, "Sentinel finger Skin loads")
	if source_skin == null:
		return
	var expected_fingers := {}
	for side: String in ["Right", "Left"]:
		for finger: String in MeshyRig.GRIP_CURL:
			for joint in 3:
				expected_fingers["%sHand%s%d" % [side, finger, joint + 1]] = true
	var finger_only_skin := Skin.new()
	for bind_index in source_skin.get_bind_count():
		var bind_name := String(source_skin.get_bind_name(bind_index))
		if expected_fingers.has(bind_name):
			finger_only_skin.add_named_bind(bind_name, source_skin.get_bind_pose(bind_index))
	var errors := MeshyRig._finger_skin_errors(rig._skeleton, finger_only_skin)
	assert_eq(finger_only_skin.get_bind_count(), expected_fingers.size(),
			"fixture contains only the 30 finger binds")
	for bind_index in finger_only_skin.get_bind_count():
		assert_ne(String(finger_only_skin.get_bind_name(bind_index)), "Hips",
				"finger-only fixture does not contain the Hips body bind")
	assert_true(_validation_errors_contain(errors, "missing mapped body skin bind 'Hips'"),
			"a Skin with all finger binds but no body binds is rejected; errors=%s" % str(errors))


## Keep mobile remote-character animation LOD aligned with the measured budget.
func test_player_visual_animation_lod_matches_measured_ranges() -> void:
	assert_eq(PlayerVisual.IK_RANGE, 15.0, "full arm IK is limited to the near 15 m")
	assert_eq(PlayerVisual.FAR_RANGE, 30.0, "mid-distance animation uses reduced update rate after 15 m")


## Directional blend input must use the rendered/interpolated body frame, not
## the latest simulation yaw, or rapid yaw changes skew all directional gaits.
func test_core_locomotion_blend_uses_rendered_body_yaw() -> void:
	var rendered_yaw := 0.6
	var view_yaw := rendered_yaw + 0.3
	var directions := [
		Vector2(0.0, 1.0), Vector2(0.0, -1.0),
		Vector2(-1.0, 0.0), Vector2(1.0, 0.0),
		Vector2(-0.7071068, 0.7071068), Vector2(0.7071068, 0.7071068),
		Vector2(-0.7071068, -0.7071068), Vector2(0.7071068, -0.7071068),
	]
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		rig.rotation.y = rendered_yaw
		for direction: Vector2 in directions:
			var local_velocity := Vector3(direction.x, 0.0, -direction.y) * 5.2
			var state := _state(PlayerSimState.Move.GROUND,
					local_velocity.rotated(Vector3.UP, rendered_yaw), 0.0)
			state.yaw = view_yaw
			rig._move_blend = Vector2.ZERO
			rig.animate(state, 0.05, 1.8)
			assert_gt(rig._move_blend.normalized().dot(direction.normalized()), 0.999,
					"%s preserves the requested directional gait %s" % [character, str(direction)])
			assert_almost_eq(rig._twist, -0.3, 0.0001,
					"%s upper-body aim twist uses the rendered body yaw" % character)


func test_local_locomotion_blend_and_stop_threshold() -> void:
	var rendered_yaw := 0.6
	var directions := [
		Vector2(0.0, 1.0), Vector2(0.0, -1.0),
		Vector2(-1.0, 0.0), Vector2(1.0, 0.0),
		Vector2(-0.7071068, 0.7071068), Vector2(0.7071068, 0.7071068),
		Vector2(-0.7071068, -0.7071068), Vector2(0.7071068, -0.7071068),
	]
	for direction: Vector2 in directions:
		var local := Vector3(direction.x, 0.0, -direction.y) * 5.2
		var world_velocity := local.rotated(Vector3.UP, rendered_yaw)
		var actual := ArmoredRig._local_locomotion_blend(world_velocity, rendered_yaw, false)
		assert_gt(actual.normalized().dot(direction.normalized()), 0.999,
				"rendered yaw maps requested direction %s" % str(direction))
	assert_eq(ArmoredRig._local_locomotion_blend(Vector3.ZERO, rendered_yaw, false), Vector2.ZERO,
			"zero velocity selects idle")
	assert_eq(ArmoredRig._local_locomotion_blend(Vector3(0.2, 0.0, 0.0), rendered_yaw, false), Vector2.ZERO,
			"tiny residual velocity is treated as stopped")
	assert_eq(ArmoredRig._local_locomotion_blend(Vector3(5.0, 0.0, -5.0), rendered_yaw, true), Vector2.ZERO,
			"sliding force does not feed the ground locomotion blend")
	assert_almost_eq(ArmoredRig._locomotion_playback_rate(0.0, false), 1.0, 0.0001,
			"stopped standing movement does not retain a speed scale")
	assert_almost_eq(ArmoredRig._locomotion_playback_rate(5.2, false), 1.0, 0.0001,
			"reference standing jog keeps normal playback")
	assert_almost_eq(ArmoredRig._locomotion_playback_rate(8.5, false), 1.25, 0.0001,
			"sprint playback is capped consistently")
	assert_almost_eq(ArmoredRig._locomotion_playback_rate(3.0, true), 1.0, 0.0001,
			"crouch movement uses crouch reference speed")


func test_core_locomotion_stopping_decays_to_idle() -> void:
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		add_child_autofree(rig)
		rig.setup(Color.ORANGE)
		rig._move_blend = Vector2(0.0, -5.0)
		rig._sprint_blend = 1.0
		rig._crouch_blend = 1.0
		var state := _state(PlayerSimState.Move.GROUND, Vector3.ZERO)
		state.stance = PlayerSimState.Stance.STAND
		state.sprinting = false
		for i in 20:
			rig.animate(state, 1.0 / 60.0, 1.8)
		assert_lt(rig._move_blend.length(), 0.05,
				"%s blend decays to idle instead of continuing backward" % character)
		assert_almost_eq(rig._sprint_blend, 0.0, 0.0001,
				"%s sprint lean settles on stop" % character)
		assert_almost_eq(rig._crouch_blend, 0.0, 0.0001,
				"%s stance blend settles to standing" % character)


func test_directional_gait_resamples_upper_body_reference() -> void:
	var skeleton := Skeleton3D.new()
	add_child_autofree(skeleton)
	var pelvis := skeleton.add_bone("pelvis")
	var spine := skeleton.add_bone("spine")
	skeleton.set_bone_parent(spine, pelvis)
	skeleton.set_bone_rest(pelvis, Transform3D(Basis.IDENTITY, Vector3(0.0, 1.0, 0.0)))
	skeleton.set_bone_rest(spine, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0)))
	var leg_bones := []
	for side: String in ["l", "r"]:
		var previous := pelvis
		var names := ["thigh_" + side, "calf_" + side, "foot_" + side, "toe_" + side]
		for index in names.size():
			var bone := skeleton.add_bone(names[index])
			skeleton.set_bone_parent(bone, previous)
			skeleton.set_bone_rest(bone, Transform3D(Basis.IDENTITY,
					Vector3(0.15 if side == "l" else -0.15, 0.7 - index * 0.23, 0.0)))
			previous = bone
		leg_bones.append(names)
	var reference := Animation.new()
	reference.length = 1.0
	var track := reference.add_track(Animation.TYPE_ROTATION_3D)
	reference.track_set_path(track, NodePath("Skeleton3D:spine"))
	reference.rotation_track_insert_key(track, 0.0, Quaternion.IDENTITY)
	reference.rotation_track_insert_key(track, 1.0, Quaternion(Vector3.UP, deg_to_rad(30.0)))
	var generated := ArmoredRig._make_gait_clip(skeleton, "Skeleton3D", "pelvis",
			leg_bones, reference, 0.0, true, false)
	var upper_track := -1
	for track_index in generated.get_track_count():
		if String(generated.track_get_path(track_index).get_concatenated_subnames()) == "spine":
			upper_track = track_index
			break
	assert_gte(upper_track, 0, "generated back clip retains an upper-body spine track")
	if upper_track >= 0:
		assert_gt(generated.track_get_key_count(upper_track), 2,
				"upper-body reference is resampled through the gait cycle")
		var first: Quaternion = generated.track_get_key_value(upper_track, 0)
		var middle: Quaternion = generated.track_get_key_value(
				upper_track, generated.track_get_key_count(upper_track) / 2)
		assert_false(first.is_equal_approx(middle),
				"upper-body pose changes between generated gait keyframes")
