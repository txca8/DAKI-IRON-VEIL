extends SceneTree
## Saves each native Mixamo character's main skinned surface and skin beside
## its GLB. The source GLB keeps the full model and materials; this surface's
## complete LOD chain and native finger weights are retained for rig tooling.


func _initialize() -> void:
	var failed := false
	for character: String in MeshyRig.MIXAMO:
		failed = _bake(character) or failed
	quit(1 if failed else 0)


func _bake(character: String) -> bool:
	var packed := load(MeshyRig.scene_path(character)) as PackedScene
	if packed == null:
		push_error("bake_native_character_meshes: could not load %s" % character)
		return true
	var model := packed.instantiate()
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if meshes.size() != 1:
		push_error("bake_native_character_meshes: expected one mesh for %s, found %d" % [character, meshes.size()])
		model.free()
		return true
	var instance := meshes[0] as MeshInstance3D
	if instance.mesh == null or instance.skin == null:
		push_error("bake_native_character_meshes: mesh or skin is missing for %s" % character)
		model.free()
		return true
	var source_mesh := instance.mesh as ArrayMesh
	if source_mesh == null or source_mesh.get_surface_count() != 1:
		push_error("bake_native_character_meshes: expected one ArrayMesh surface for %s" % character)
		model.free()
		return true
	var arrays := source_mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	if vertices.is_empty() or bones.is_empty() or weights.is_empty() or bones.size() != weights.size() \
			or bones.size() % vertices.size() != 0:
		push_error("bake_native_character_meshes: invalid vertex or skin-weight arrays for %s" % character)
		model.free()
		return true
	var influences_per_vertex := bones.size() / vertices.size()
	if influences_per_vertex != 4 and influences_per_vertex != 8:
		push_error("bake_native_character_meshes: unsupported skin influence count %d for %s" % [influences_per_vertex, character])
		model.free()
		return true
	var mesh := ArrayMesh.new()
	mesh.custom_aabb = source_mesh.custom_aabb
	var lods := {}
	for level: Array in ReducedMesh.lods_of(source_mesh, 0):
		lods[level[0]] = level[1]
	var flags: int = source_mesh.surface_get_format(0) & (
			Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods, flags)
	mesh.surface_set_name(0, source_mesh.surface_get_name(0))
	var mesh_error := ResourceSaver.save(mesh, MeshyRig.finger_mesh_path(character))
	var skin_error := ResourceSaver.save(instance.skin.duplicate(), MeshyRig.finger_skin_path(character))
	print("bake_native_character_meshes %s: mesh %s, skin %s" % [
			character, error_string(mesh_error), error_string(skin_error)])
	model.free()
	return mesh_error != OK or skin_error != OK
