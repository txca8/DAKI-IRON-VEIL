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
		assert_not_null((lightmaps[0] as LightmapGI).light_data)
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
