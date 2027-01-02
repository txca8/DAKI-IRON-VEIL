extends GutTest
## Regression coverage for the main-menu hero display pose.
## A root Hips bone must retain its authored rest height and orientation.

func test_display_pose_reset_restores_authored_hips_transform() -> void:
	var skeleton := Skeleton3D.new()
	add_child_autofree(skeleton)
	skeleton.add_bone("Hips")
	var rest := Transform3D(Basis(Vector3.UP, deg_to_rad(23.0)), Vector3(0.0, 0.94, 0.0))
	skeleton.set_bone_rest(0, rest)
	skeleton.set_bone_pose_rotation(0, Quaternion.IDENTITY)
	skeleton.set_bone_pose_position(0, Vector3.ZERO)

	ArmoredRig._restore_bone_to_rest(skeleton, 0, true)

	assert_almost_eq(skeleton.get_bone_pose_position(0).y, rest.origin.y, 0.0001,
			"root Hips must not be moved to the skeleton origin")
	assert_almost_eq(skeleton.get_bone_pose_rotation(0).angle_to(rest.basis.get_rotation_quaternion()), 0.0, 0.0001,
			"root Hips must recover its authored rest orientation")
