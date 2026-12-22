extends GutTest
## Airport: the baked presentation resources load and gameplay navigation connects all spawns.

var gameplay: Node3D
var presentation: Node3D
var nav: BotNavigation


func before_all() -> void:
	gameplay = Maps.gameplay("airport")
	add_child(gameplay)
	presentation = Maps.presentation("airport")
	assert_not_null(presentation)
	if presentation == null:
		return
	add_child(presentation)
	await wait_physics_frames(2)
	nav = BotNavigation.new()
	add_child(nav)
	await nav.build(gameplay)


func after_all() -> void:
	if is_instance_valid(nav):
		nav.free()
	if is_instance_valid(presentation):
		presentation.free()
	if is_instance_valid(gameplay):
		gameplay.free()


func test_baked_presentation_has_lightmap_and_navigation() -> void:
	var lightmaps := presentation.find_children("*", "LightmapGI", true, false)
	assert_eq(lightmaps.size(), 1)
	if lightmaps.size() == 1:
		var data := (lightmaps[0] as LightmapGI).light_data
		assert_not_null(data)
		if data != null:
			var light_texture := data.get_light_texture() as TextureLayered
			var shadow_textures: Array = data.get_lightmap_textures()
			assert_not_null(light_texture)
			if light_texture != null:
				assert_eq(light_texture.get_width(), 512)
				assert_eq(light_texture.get_height(), 512)
				assert_eq(light_texture.get_layers(), 24)
			assert_eq(shadow_textures.size(), 1)
			if shadow_textures.size() == 1:
				assert_eq(shadow_textures[0].get_layers(), 24)
	var regions := presentation.find_children("*", "NavigationRegion3D", true, false)
	assert_eq(regions.size(), 1)
	if regions.size() == 1:
		var mesh := (regions[0] as NavigationRegion3D).navigation_mesh
		assert_not_null(mesh)
		if mesh != null:
			assert_gt(mesh.get_polygon_count(), 0)


func test_spawns_are_clear_and_stand_on_ground() -> void:
	var space := gameplay.get_world_3d().direct_space_state
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	for spawn: Transform3D in gameplay.spawn_points():
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = capsule
		q.transform = Transform3D(Basis(), spawn.origin + Vector3.UP)
		q.collision_mask = Sim.LAYER_WORLD
		assert_eq(space.intersect_shape(q).size(), 0, "spawn %s is clear" % spawn.origin)
		var ray := PhysicsRayQueryParameters3D.create(
				spawn.origin + Vector3.UP * 0.5, spawn.origin + Vector3.DOWN, Sim.LAYER_WORLD)
		var hit := space.intersect_ray(ray)
		assert_false(hit.is_empty(), "spawn %s has ground" % spawn.origin)
		if not hit.is_empty():
			assert_almost_eq(hit.position.y, spawn.origin.y, 0.15)


func test_every_spawn_reaches_every_other() -> void:
	var spawns: Array[Transform3D] = gameplay.spawn_points()
	for a: Transform3D in spawns:
		for b: Transform3D in spawns:
			if a == b:
				continue
			var path := nav.path(a.origin, b.origin)
			assert_false(path.is_empty(), "path %s -> %s" % [a.origin, b.origin])
			if not path.is_empty():
				assert_lt(path[-1][0].distance_to(b.origin), 1.5,
						"path %s -> %s arrives" % [a.origin, b.origin])


func test_airport_ground_materials_and_mobile_exposure() -> void:
	var terrain := presentation.get_node_or_null("Terrain") as MeshInstance3D
	assert_not_null(terrain)
	if terrain == null:
		return
	var mesh := terrain.mesh as ArrayMesh
	assert_not_null(mesh)
	if mesh == null:
		return
	var arrays := mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	assert_eq(colors.size(), vertices.size())
	var has_splat_weights := false
	for color: Color in colors:
		if color.r > 0.001 or color.g > 0.001 or color.b > 0.001:
			has_splat_weights = true
			break
	var material := terrain.material_override as ShaderMaterial
	assert_not_null(material)
	if material != null:
		assert_eq(material.shader.resource_path, "res://content/materials/ground.gdshader")
		assert_eq(material.get_shader_parameter("use_vertex_splat"), has_splat_weights)
		for parameter in ["base_albedo", "base_normal", "base_arm"]:
			var texture := material.get_shader_parameter(parameter) as Texture2D
			assert_not_null(texture)
	var ground := presentation.get_node_or_null("Navigation/Ground0/@MeshInstance3D@2") as MeshInstance3D
	assert_not_null(ground)
	if ground != null:
		var ground_mesh := ground.mesh as ArrayMesh
		var ground_arrays := ground_mesh.surface_get_arrays(0)
		var ground_colors: PackedColorArray = ground_arrays[Mesh.ARRAY_COLOR]
		assert_eq(ground_colors.size(), (ground_arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		var has_red_weight := false
		for color: Color in ground_colors:
			if color.r > 0.001:
				has_red_weight = true
				break
		assert_true(has_red_weight)
		var ground_material := ground.material_override as ShaderMaterial
		assert_eq(ground_material.shader.resource_path, "res://content/materials/ground.gdshader")
		for parameter in ["base_albedo", "base_normal", "base_arm", "r_albedo", "g_albedo", "b_albedo"]:
			assert_not_null(ground_material.get_shader_parameter(parameter))
	var airport_floor_materials := 0
	for mesh_instance: MeshInstance3D in presentation.find_children("*", "MeshInstance3D", true, false):
		var shader_material := mesh_instance.material_override as ShaderMaterial
		if shader_material == null or shader_material.shader.resource_path != "res://content/materials/airport_floor.gdshader":
			continue
		airport_floor_materials += 1
		assert_not_null(shader_material.get_shader_parameter("grain_tex"))
	assert_gt(airport_floor_materials, 0)
	var environments := presentation.find_children("*", "WorldEnvironment", true, false)
	var environment_node := environments[0] as WorldEnvironment if not environments.is_empty() else null
	assert_not_null(environment_node)
	if environment_node == null:
		return
	var camera_attributes := environment_node.camera_attributes as CameraAttributesPractical
	if environment_node != null and environment_node.environment != null and camera_attributes != null:
		var renderer := RenderingServer.get_current_rendering_method()
		if Platform.is_mobile() or Platform.is_web() or renderer in ["mobile", "gl_compatibility"]:
			assert_almost_eq(camera_attributes.exposure_multiplier, 1.42, 0.001)
			assert_almost_eq(environment_node.environment.ambient_light_energy, 1.0, 0.001)
			assert_false(environment_node.environment.ssao_enabled)
			assert_false(environment_node.environment.ssil_enabled)
			assert_false(environment_node.environment.volumetric_fog_enabled)
		MapDetail.apply(presentation, "airport", "high")
		assert_almost_eq(environment_node.environment.tonemap_exposure, Maps.LIST.airport.exposure, 0.001)


func test_governor_tracks_mobile_renderer_on_desktop() -> void:
	assert_true(AirportArena.governor_enabled_for("mobile", false, false))
	assert_false(AirportArena.governor_enabled_for("forward_plus", false, false))
	assert_true(AirportArena.governor_enabled_for("forward_plus", true, false))
	assert_true(AirportArena.governor_enabled_for("gl_compatibility", false, true))
	assert_eq(AirportArena.governor_target_fps(120.0, 30), 30.0)
	assert_eq(AirportArena.governor_target_fps(120.0, 90), 60.0)
	assert_eq(AirportArena.governor_target_fps(0.0, 0), 60.0)


func test_airport_detail_ranges_keep_quality_tiers_ordered() -> void:
	assert_eq(AirportArena.SMALL_PROP_REACH.low, 38.0)
	assert_eq(AirportArena.SMALL_PROP_REACH.medium, 58.0)
	assert_eq(AirportArena.SMALL_PROP_REACH.high, 88.0)
	assert_lt(AirportArena.BATCH_REACH_SCALE.low, AirportArena.BATCH_REACH_SCALE.medium)
	assert_lt(AirportArena.BATCH_REACH_SCALE.medium, AirportArena.BATCH_REACH_SCALE.high)
