extends Node3D
## Main-menu backdrop: Meridian Station (baked lighting) under a slow
## cinematic camera, with presentation-only characters roaming the clear
## central floor. This scene is separate from match simulation and networking.

const RUNNERS := 4
const COLORS := [
	Color(0.31, 0.89, 1.0),
	Color(1.0, 0.6, 0.24),
	Color(0.36, 0.95, 0.63),
	Color(0.85, 0.5, 1.0),
]

# Meridian Station's central floor is 48 x 40 m. Keep display runners in
# the clear central ring: away from the ion core, cover and raised decks.
const ROAM_RADIUS_MIN := 7.2
const ROAM_RADIUS_MAX := 10.0
const ROAM_Z_SCALE := 0.82
const ROAM_ANGLE_STEP := 1.15
const ARRIVE_DISTANCE := 0.55
const SPEED_MIN := 1.55
const SPEED_MAX := 2.65

var _camera := Camera3D.new()
var _runners: Array[PlayerVisual] = []
var _runner_targets: Array[Vector3] = []
var _runner_speeds: Array[float] = []
var _runner_waits: Array[float] = []
var _blobs := BlobShadows.new()
var _time: float = 0.0


func _ready() -> void:
	var station := Maps.presentation(Maps.DEFAULT)
	add_child(station)
	RenderLayers.light_dynamic_with_baked_lights(station, Settings.video("lights") == true)
	Settings.apply_environment(station)
	for light in station.find_children("*", "DirectionalLight3D", true, false):
		(light as DirectionalLight3D).shadow_enabled = Settings.video("shadows")
	Events.settings_changed.connect(func(section: String, _key: String, _value: Variant) -> void:
		if section == "video" and is_inside_tree():
			Settings.apply_environment(station)
			RenderLayers.light_dynamic_with_baked_lights(station, Settings.video("lights") == true)
			for light in station.find_children("*", "DirectionalLight3D", true, false):
				(light as DirectionalLight3D).shadow_enabled = Settings.video("shadows"))

	_camera.fov = 62.0
	_camera.current = true
	add_child(_camera)

	for i in RUNNERS:
		var visual := PlayerVisual.new()
		add_child(visual)
		visual.setup("", false, COLORS[i % COLORS.size()], i)
		visual.hide_nameplate()

		# Start each runner at a different safe point, then give it an
		# independently selected destination and pace.
		var start := _random_roam_point(Vector3.ZERO, true)
		visual.position = start
		_runners.append(visual)
		_runner_targets.append(_random_roam_point(start))
		_runner_speeds.append(randf_range(SPEED_MIN, SPEED_MAX))
		_runner_waits.append(randf_range(0.0, 0.8))

	_blobs.floor_at_feet = true
	add_child(_blobs)
	_time = randf() * 100.0
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta

	# Slow camera orbit with a restrained vertical drift. The ion core stays
	# visible while the changing angle gives the station some life.
	var a := _time * 0.035
	_camera.position = Vector3(sin(a) * 23.0, 8.5 + sin(_time * 0.09) * 0.45, cos(a) * 17.0)
	var right := Vector3(cos(a), 0.0, -sin(a))
	_camera.look_at(Vector3(0.0, 2.0, 0.0) - right * 6.0)

	var feet := PackedVector3Array()
	for i in _runners.size():
		var runner := _runners[i]
		var target := _runner_targets[i]
		var wait_left := _runner_waits[i]

		if wait_left > 0.0:
			_runner_waits[i] = maxf(wait_left - delta, 0.0)
			_update_runner(runner, runner.position, Vector3.ZERO)
		else:
			var offset := target - runner.position
			var distance := offset.length()
			if distance <= ARRIVE_DISTANCE:
				_runner_waits[i] = randf_range(0.15, 1.1)
				_runner_speeds[i] = randf_range(SPEED_MIN, SPEED_MAX)
				_runner_targets[i] = _random_roam_point(runner.position)
				_update_runner(runner, runner.position, Vector3.ZERO)
			else:
				var direction := offset / distance
				var step := minf(_runner_speeds[i] * delta, distance)
				var next_position := runner.position + direction * step
				_update_runner(runner, next_position, direction * _runner_speeds[i])

		feet.append(runner.global_position)

	if _blobs.visible:
		_blobs.show_at(feet)


## Pick a new point in the central floor ring. Subsequent destinations are
## limited to a random angular step, so a runner does not cut straight
## through the central reactor. The rejected cover positions match the
## StationLayout's two pairs of central cover blocks.
func _random_roam_point(origin: Vector3, initial: bool = false) -> Vector3:
	var origin_angle := randf_range(-PI, PI)
	if not initial:
		origin_angle = atan2(origin.z / ROAM_Z_SCALE, origin.x)

	for attempt in 32:
		var angle := origin_angle + randf_range(-ROAM_ANGLE_STEP, ROAM_ANGLE_STEP)
		var radius := randf_range(ROAM_RADIUS_MIN, ROAM_RADIUS_MAX)
		var point := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius * ROAM_Z_SCALE)
		if _is_clear_roam_point(point):
			return point

	# Deterministic safe fallback if random candidates repeatedly land near cover.
	var fallback_angle := origin_angle + 0.8
	return Vector3(cos(fallback_angle) * 8.5, 0.0, sin(fallback_angle) * 8.5 * ROAM_Z_SCALE)


func _is_clear_roam_point(point: Vector3) -> bool:
	var cover_points := [
		Vector3(4.5, 0.0, 4.5),
		Vector3(-4.5, 0.0, 4.5),
		Vector3(4.5, 0.0, -4.5),
		Vector3(-4.5, 0.0, -4.5),
	]
	for cover in cover_points:
		if point.distance_to(cover) < 2.25:
			return false
	return absf(point.x) < 11.0 and absf(point.z) < 9.5


func _update_runner(runner: PlayerVisual, position: Vector3, velocity: Vector3) -> void:
	var state := PlayerSimState.new()
	state.position = position
	state.velocity = velocity
	if velocity.length_squared() > 0.01:
		state.yaw = atan2(velocity.x, velocity.z) + PI
	else:
		state.yaw = runner.rotation.y
	state.move_state = PlayerSimState.Move.GROUND
	state.alive = true
	runner.update_from(null, state, 1.0, _time)
