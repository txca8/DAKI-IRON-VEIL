extends GutTest
## Remote player presentation interpolates the lower-body facing independently
## from view yaw, including the wrap at +/- PI.


func _entity(body_yaw: float, generation: int = 0) -> NetEntity:
	var entity := NetEntity.new()
	entity.gen = generation
	entity.body_yaw = PlayerCommand.quantize_yaw(body_yaw)
	return entity


func test_body_yaw_interpolates_between_snapshots() -> void:
	var interpolator := RemoteInterpolator.new()
	interpolator.push(0, {1: _entity(0.0)})
	interpolator.push(10, {1: _entity(PI * 0.5)})

	var sampled: Dictionary = interpolator.sample(5.0)
	var state := sampled[1] as PlayerSimState
	assert_almost_eq(state.body_yaw, PI * 0.25, 0.001,
			"remote body facing advances smoothly between snapshots")


func test_body_yaw_interpolates_across_angle_wrap() -> void:
	var interpolator := RemoteInterpolator.new()
	interpolator.push(0, {1: _entity(deg_to_rad(179.0))})
	interpolator.push(10, {1: _entity(deg_to_rad(-179.0))})

	var sampled: Dictionary = interpolator.sample(5.0)
	var state := sampled[1] as PlayerSimState
	assert_lt(absf(absf(state.body_yaw) - PI), 0.002,
			"remote body facing takes the shortest path across +/- PI")
