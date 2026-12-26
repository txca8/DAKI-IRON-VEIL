extends GutTest
## Every weapon model's handle sits where the pulse rifle's does, so the
## rigs that hold a weapon by its model origin (ArmoredRig, MeshyRig,
## AstronautRig) hold each one by its handle.


func test_handles_line_up_with_the_pulse_rifle() -> void:
	for id: StringName in WeaponModels.MODELS:
		var w := WeaponModels.instantiate(id)
		var handle := (w.get_node("Grip") as Node3D).position + WeaponModels.grip_shift(w)
		assert_almost_eq(handle, WeaponModels.reference_grip(), Vector3.ONE * 1e-5, String(id))
		w.free()
	var pulse := WeaponModels.instantiate(&"pulse_rifle")
	assert_eq(WeaponModels.grip_shift(pulse), Vector3.ZERO, "the reference rifle doesn't move")
	pulse.free()


func test_rail_sniper_handle_is_in_the_hand() -> void:
	for style: String in ["armored", "sentinel"]:
		var held := {}
		for id: StringName in [&"pulse_rifle", &"rail_sniper"]:
			var rig := CharacterRig.create(style)
			add_child_autofree(rig)
			rig.setup(Color.WHITE)
			rig.set_weapon(id)
			var w: Node3D = rig._weapon_node
			held[id] = (w.get_node("Grip") as Node3D).global_position
		assert_lt((held[&"rail_sniper"] as Vector3).distance_to(held[&"pulse_rifle"]), 0.02, style)


## Third person (ArmoredRig.HoldWeapon): the right wrist by the handle and
## the left at the weapon's Support marker (or, out of reach, further back
## along the weapon), on every character and weapon, the right arm clear of
## the chest. The pistol's left hand cups the gun hand from below and in
## front, so its wrist sits off the handle-support line. (The meshes were
## checked for contact and clipping in Blender; these are the bone-level
## guards.)
## Bone poses are read after the modifiers run.
func test_both_hands_hold_the_weapon() -> void:
	for style: String in MeshyRig.CORE_CHARACTERS:
		for id: StringName in WeaponModels.MODELS:
			var rig := CharacterRig.create(style) as ArmoredRig
			add_child_autofree(rig)
			rig.setup(Color.WHITE)
			rig.set_weapon(id)
			var s := PlayerSimState.new()
			s.alive = true
			s.move_state = PlayerSimState.Move.GROUND
			var sk := rig._skeleton
			var wrists := {}
			var chains := rig._arm_chains()
			var fp := rig._fp_hand()
			var units_per_metre := rig._grip_local().basis.get_scale().x / rig._grip_scale()
			# Bone-local offsets stay in skeleton units when transformed by a bone pose.
			var r_palm_offset_skeleton: Vector3 = (fp[2] as Vector3) * rig._hand_scale if fp.size() > 4 else Vector3.ZERO
			var l_palm_offset_skeleton: Vector3 = (fp[4] as Vector3) * rig._hand_scale if fp.size() > 4 else Vector3.ZERO
			# Reach targets are in rig-space metres, so convert the palm offset separately.
			var l_palm_offset_m: Vector3 = l_palm_offset_skeleton / units_per_metre
			wrists["sample_count"] = 0
			rig._hold.modification_processed.connect(func() -> void:
				wrists["sample_count"] = int(wrists["sample_count"]) + 1
				var right_pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(chains[0][2]))
				var left_pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(chains[1][2]))
				wrists["left_pose"] = left_pose
				wrists["left_forearm_pose"] = sk.get_bone_global_pose(sk.find_bone(chains[1][1]))
				wrists["left_shoulder_pose"] = sk.get_bone_global_pose(sk.find_bone(chains[1][0]))
				wrists["left_hand_local_basis"] = Basis(sk.get_bone_pose_rotation(sk.find_bone(chains[1][2])))
				wrists[0] = sk.global_transform * right_pose.origin
				wrists[1] = sk.global_transform * left_pose.origin
				wrists["right_palm"] = sk.global_transform * (right_pose * r_palm_offset_skeleton)
				wrists["left_palm"] = sk.global_transform * (left_pose * l_palm_offset_skeleton)
				wrists["elbow"] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(chains[0][1])).origin
				wrists["chest"] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(rig._chest_bone())).origin)
			for i in 4:
				rig.animate(s, 0.016, 1.8)
				await wait_process_frames(1)
			assert_gt(int(wrists["sample_count"]), 0,
					"%s %s: HoldWeapon modifier did not publish a final-pose sample" % [style, id])
			var w: Node3D = rig._weapon_node
			var grip := (w.get_node("Grip") as Node3D).global_position
			var support := (w.get_node("Support") as Node3D).global_position
			assert_lt((wrists["right_palm"] as Vector3).distance_to(grip), 0.12, "%s %s: right palm at the handle" % [style, id])
			var right := rig.global_basis.x
			var chest: Vector3 = wrists["chest"]
			# Clear of the torso: the right hand out from the chest (a long gun
			# brought back puts it beside the chest rather than in front) and
			# the elbow out to the side, not folded into the armour.
			var off := (wrists[0] as Vector3) - chest
			assert_gt(Vector2(off.x, off.z).length(), 0.18, "%s %s: right hand clear of the chest" % [style, id])
			# Less for the pistol, held out in front with both hands.
			assert_gt(((wrists["elbow"] as Vector3) - chest).dot(right), 0.12 if ArmoredRig.HOLDS.has(id) else 0.14,
					"%s %s: right elbow out to the side" % [style, id])
			# Left palm cradling the fore-end (or wrapping the gun hand on the pistol).
			var left_palm: Vector3 = wrists["left_palm"]
			var on_gun := Geometry3D.get_closest_point_to_segment(left_palm, grip, support)
			var slack := 0.12 if ArmoredRig.HOLDS.has(id) else 0.03
			# All bone transforms below were captured during HoldWeapon.modification_processed.
			var left_hand_pose: Transform3D = wrists["left_pose"]
			var left_forearm_pose: Transform3D = wrists["left_forearm_pose"]
			var left_shoulder_pose: Transform3D = wrists["left_shoulder_pose"]
			var support_target := support + w.global_basis.orthonormalized() * ArmoredRig.TP_SUPPORT_AT
			# Rebuild the requested support-hand frame in rig space.
			var weapon_basis_rig := rig._weapon_local.basis.orthonormalized()
			var support_fingers := (weapon_basis_rig * ArmoredRig.SUPPORT_FINGERS).normalized()
			var support_palm_normal := weapon_basis_rig * ArmoredRig.SUPPORT_PALM
			support_palm_normal = (support_palm_normal - support_fingers * support_palm_normal.dot(support_fingers)).normalized()
			var local_support_frame: Basis = fp[3]
			var requested_hand_basis := Basis(support_fingers.cross(support_palm_normal),
					support_fingers, support_palm_normal) * local_support_frame.inverse()
			var actual_hand_basis_rig := rig.global_basis.orthonormalized().inverse() * sk.global_transform.basis.orthonormalized() * left_hand_pose.basis.orthonormalized()
			var to_skel := (rig.global_transform.affine_inverse() * sk.global_transform).affine_inverse()
			var requested_hand_basis_skel := (to_skel.basis * requested_hand_basis).orthonormalized()
			var expected_local_basis := (left_forearm_pose.basis.orthonormalized().inverse()
					* requested_hand_basis_skel).orthonormalized()
			var actual_local_basis: Basis = wrists["left_hand_local_basis"]
			var basis_delta := rad_to_deg(actual_hand_basis_rig.get_rotation_quaternion().angle_to(
					requested_hand_basis.orthonormalized().get_rotation_quaternion()))
			var local_basis_delta := rad_to_deg(actual_local_basis.get_rotation_quaternion().angle_to(
					expected_local_basis.get_rotation_quaternion()))
			# Target wrist is calculated from the requested hand frame, not the observed one.
			var expected_wrist := support_target - requested_hand_basis * l_palm_offset_m
			var shoulder := sk.global_transform * (left_shoulder_pose * (rig._arm_rests[1][3] as Vector3))
			var expected_reach := shoulder.distance_to(expected_wrist)
			var max_reach := (float(rig._arm_rests[1][4]) + float(rig._arm_rests[1][5])) * sk.global_transform.basis.get_scale().x
			var diagnostic := "actual_palm=%s closest=%s support_target=%s palm_to_target=%.4f actual_wrist=%s expected_wrist=%s wrist_delta=%.4f basis_delta_deg=%.2f local_basis_delta_deg=%.2f requested_basis=%s actual_basis=%s actual_local_basis=%s expected_local_basis=%s target_reach=%.4f max_reach=%.4f" % [
					str(left_palm), str(on_gun), str(support_target), left_palm.distance_to(support_target),
					str(wrists[1]), str(expected_wrist), (wrists[1] as Vector3).distance_to(expected_wrist),
					basis_delta, local_basis_delta, str(requested_hand_basis), str(actual_hand_basis_rig),
					str(actual_local_basis), str(expected_local_basis), expected_reach, max_reach]
			assert_lt(left_palm.distance_to(on_gun), slack,
					"%s %s: left palm on the weapon; %s" % [style, id, diagnostic])
			if ArmoredRig.HOLDS.has(id):
				assert_lt(left_palm.distance_to(grip), 0.12,
						"%s %s: pistol support hand wraps the grip" % [style, id])
			else:
				assert_true(left_palm.distance_to(support) < 0.1 or left_palm.distance_to(grip) > 0.18,
						"%s %s: left palm near the support" % [style, id])


## First person (FirstPersonView): both hands reach the weapon on every
## character and weapon: the right wrist by the handle, the left at the
## fore-end's Support marker.
func test_first_person_hands_reach_the_weapon() -> void:
	var view := FirstPersonView.new()
	add_child_autofree(view)
	var s := PlayerSimState.new()
	s.alive = true
	s.move_state = PlayerSimState.Move.GROUND
	s.reload = PackedInt32Array([0, 0])
	s.weapons = PackedInt32Array([0, 0])
	for style: String in MeshyRig.CORE_CHARACTERS:
		view.set_character(style, Color.WHITE)
		for id: StringName in WeaponModels.MODELS:
			for i in 3:
				view.update_view(Vector3.ZERO, 1.6, 0.0, 0.0, s, Weapons.by_id(id), 1.0 / 60.0)
			var arms: ArmoredRig = view._arms
			var sk := arms._skeleton
			var chains := arms._arm_chains()
			var fp_hand := arms._fp_hand()
			var units_per_metre := arms._grip_local().basis.get_scale().x / arms._grip_scale()
			var right_offset: Vector3 = (fp_hand[2] as Vector3) * arms._hand_scale / units_per_metre
			var left_offset: Vector3 = (fp_hand[4] as Vector3) * arms._hand_scale / units_per_metre
			var right_pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(chains[0][2]))
			var left_pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(chains[1][2]))
			var right := sk.global_transform * (right_pose * right_offset)
			var left := sk.global_transform * (left_pose * left_offset)
			var w: Node3D = view._models[id]
			var handle := (w.get_node("Grip") as Node3D).global_position
			assert_lt(right.distance_to(handle), 0.12, "%s %s: right hand at the handle" % [style, id])
			var support := (w.get_node("Support") as Node3D).global_position
			assert_lt(left.distance_to(support), 0.08, "%s %s: left hand at the fore-end" % [style, id])
			# The hands drawn smaller than the third-person ones.
			assert_lt(sk.get_bone_pose_scale(sk.find_bone(chains[0][2])).x, 0.9, "%s: smaller hands" % style)
