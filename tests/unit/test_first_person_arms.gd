extends GutTest
## First-person arms (FirstPersonView): the player's character cut to its
## arms; IK puts the right hand on the weapon's grip and the left on its
## fore-end, with the shoulders below the view.


func test_hands_reach_the_weapon() -> void:
	for style: String in MeshyRig.CORE_CHARACTERS:
		var v := FirstPersonView.new()
		add_child_autofree(v)
		v.set_character(style, Color.GREEN)
		var s := PlayerSimState.new()
		s.alive = true
		s.move_state = PlayerSimState.Move.GROUND
		s.reload = PackedInt32Array([0, 0, 0])
		for i in 3:
			v.update_view(Vector3.ZERO, 1.6, 0.0, 0.0, s, Loadouts.PULSE, 0.016)
			await wait_physics_frames(1)
		var rig := v._arms as ArmoredRig
		assert_not_null(rig, "%s has first-person arms" % style)
		if rig == null:
			continue
		var sk := rig._skeleton
		var cam := v.camera.global_transform.affine_inverse()
		var at := func(bone: String) -> Vector3:
			return cam * (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bone))).origin
		var chains := rig._arm_chains()
		var fp_hand := rig._fp_hand()
		var units_per_metre := rig._grip_local().basis.get_scale().x / rig._grip_scale()
		var right_palm_offset: Vector3 = (fp_hand[2] as Vector3) * rig._hand_scale / units_per_metre
		var weapon := v._models[Loadouts.PULSE.id] as Node3D
		var grip_marker := weapon.get_node("Grip") as Node3D
		var grip: Vector3 = cam * grip_marker.global_position
		gut.p("%s grip %s" % [style, grip])
		for c: Array in chains:
			gut.p("  %s %s / %s / %s" % [c[0], at.call(c[0]), at.call(c[1]), at.call(c[2])])
		var right_hand_pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(chains[0][2]))
		var right_palm: Vector3 = cam * (sk.global_transform * (right_hand_pose * right_palm_offset))
		assert_lt(right_palm.distance_to(grip), 0.15, "%s: right palm at the grip" % style)
		for c: Array in chains:
			assert_lt((at.call(c[0]) as Vector3).y, -0.08, "%s: %s below the eye" % [style, c[0]])
