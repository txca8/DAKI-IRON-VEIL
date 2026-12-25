extends GutTest
## ReducedMesh and the character quality tiers (MeshyRig.TIERS): medium and
## low draw and skin their mesh's first and second LOD; first person and the
## character screen keep the full mesh.


func test_protected_head_triangles_survive_skinned_lods() -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(0, 2, 0), Vector3(1, 2, 0), Vector3(0, 3, 0),
		Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)
	])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 3, 4, 5])
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for vertex in 6:
		bones.append(0 if vertex < 3 else 1)
		bones.append_array(PackedInt32Array([0, 0, 0]))
		weights.append(1.0)
		weights.append_array(PackedFloat32Array([0.0, 0.0, 0.0]))
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var skin := Skin.new()
	skin.add_named_bind("Head", Transform3D.IDENTITY)
	skin.add_named_bind("Hips", Transform3D.IDENTITY)
	var lods: Array = [[12.0, PackedInt32Array([3, 4, 5])]]
	var preserved := ReducedMesh.preserve_bone_regions(arrays, lods, skin, PackedStringArray(["Head", "neck"]))
	assert_eq(preserved.size(), 1)
	assert_eq(preserved[0][1], PackedInt32Array([3, 4, 5, 0, 1, 2]),
			"keep the simplified body triangle and restore the original head triangle")


func test_compact_keeps_only_used_vertices() -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(2, 0, 0), Vector3(3, 0, 0)])
	arrays[Mesh.ARRAY_TANGENT] = PackedFloat32Array([0, 0, 0, 1, 1, 0, 0, 1, 2, 0, 0, 1, 3, 0, 0, 1])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 1, 2, 3])
	var levels: Array[PackedInt32Array] = [PackedInt32Array([3, 2, 1]), PackedInt32Array([1, 2, 3])]
	var r := ReducedMesh.compact(arrays, levels)
	var out: Array = r[0]
	assert_eq(out[Mesh.ARRAY_VERTEX], PackedVector3Array([Vector3(3, 0, 0), Vector3(2, 0, 0), Vector3(1, 0, 0)]), "vertex 0 dropped")
	assert_eq(out[Mesh.ARRAY_TANGENT], PackedFloat32Array([3, 0, 0, 1, 2, 0, 0, 1, 1, 0, 0, 1]), "strided arrays follow")
	assert_eq(out[Mesh.ARRAY_INDEX], PackedInt32Array([0, 1, 2]))
	assert_eq(r[1][1], PackedInt32Array([2, 1, 0]), "coarser levels remapped")


## The characters halve their triangles and drop over half their vertices.
func test_characters_reduce_to_their_first_lod() -> void:
	for c: String in CharacterRig.SELECTABLE:
		if MeshyRig.MIXAMO.has(c):
			continue
		var mesh: ArrayMesh = load(MeshyRig.finger_mesh_path(c))
		var arrays := mesh.surface_get_arrays(0)
		var lods := ReducedMesh.lods_of(mesh, 0)
		assert_gt(lods.size(), 1, c)
		var levels: Array[PackedInt32Array] = []
		for l: Array in lods:
			levels.append(l[1])
		var r := ReducedMesh.compact(arrays, levels)
		var verts := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var tris := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_lt((r[0][Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), verts / 2, c + ": vertices")
		assert_lt((r[1][0] as PackedInt32Array).size() / 3, tris * 6 / 10, c + ": triangles")
		var bones_per := (arrays[Mesh.ARRAY_BONES] as PackedInt32Array).size() / verts
		assert_eq((r[0][Mesh.ARRAY_BONES] as PackedInt32Array).size(),
				(r[0][Mesh.ARRAY_VERTEX] as PackedVector3Array).size() * bones_per, c + ": skin weights kept per vertex")


## Native GLBs use their own material-specific LODs rather than Meshy tiers.
func test_native_characters_keep_their_source_lods() -> void:
	for c: String in CharacterRig.SELECTABLE:
		if not MeshyRig.MIXAMO.has(c):
			continue
		var model: Node = (load(MeshyRig.scene_path(c)) as PackedScene).instantiate()
		var mesh := (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh as ArrayMesh
		assert_gt(mesh.get_surface_count(), 1, c + ": native material surfaces retained")
		var largest_surface := 0
		for surface in mesh.get_surface_count():
			largest_surface = maxi(largest_surface, mesh.surface_get_array_len(surface))
		var lod_surfaces := 0
		for surface in mesh.get_surface_count():
			var lods := ReducedMesh.lods_of(mesh, surface)
			if lods.is_empty():
				assert_lt(mesh.surface_get_array_len(surface), largest_surface / 10,
						"%s surface %d: only tiny details omit source LODs" % [c, surface])
				continue
			lod_surfaces += 1
			assert_lt((lods[0][1] as PackedInt32Array).size(), mesh.surface_get_array_index_len(surface),
					"%s surface %d: LOD reduces indices" % [c, surface])
		assert_gt(lod_surfaces, 0, c + ": source LODs retained")
		model.free()


## The saved tier meshes (tools/bake_character_tiers.gd) are the current
## full meshes: high in full, medium from LOD 1, low from LOD 2, each with
## its coarser LODs and no material.
func test_saved_tier_meshes_match_the_full_ones() -> void:
	for c: String in CharacterRig.SELECTABLE:
		if MeshyRig.MIXAMO.has(c):
			continue
		var full: ArrayMesh = load(MeshyRig.finger_mesh_path(c))
		var lods := ReducedMesh.lods_of(full, 0)
		var high: ArrayMesh = load(MeshyRig.tier_mesh_path(c, "high"))
		assert_eq(high.surface_get_array_index_len(0), full.surface_get_array_index_len(0), c + ": high is the full mesh")
		for t: int in [1, 2]:
			var saved: ArrayMesh = load(MeshyRig.tier_mesh_path(c, MeshyRig.TIERS[t]))
			assert_eq(saved.surface_get_array_index_len(0), (lods[t - 1][1] as PackedInt32Array).size(),
					"%s %s: base is LOD %d" % [c, MeshyRig.TIERS[t], t])
			assert_eq(ReducedMesh.lods_of(saved, 0).size(), lods.size() - t, c + ": coarser LODs kept")
			assert_eq(saved.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS,
					full.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS, c + ": same skinning")
		var medium: ArrayMesh = load(MeshyRig.tier_mesh_path(c, "medium"))
		var low: ArrayMesh = load(MeshyRig.tier_mesh_path(c, "low"))
		assert_lt(medium.surface_get_array_len(0), full.surface_get_array_len(0) / 2, c + ": medium skins under half")
		assert_lt(low.surface_get_array_len(0), full.surface_get_array_len(0) / 3, c + ": low skins under a third")
		assert_lt(low.surface_get_array_index_len(0), full.surface_get_array_index_len(0) / 3, c + ": low draws under a third")
		for m: ArrayMesh in [high, medium, low]:
			assert_null(m.surface_get_material(0), c + ": no material (the tier's comes with the rig)")


## Match preloading must load the appearance resource used by the selected tier.
## Low builds a shared PBR material from its 1K albedo; the legacy stylized
## low-tier .tres is not used and must not be preloaded.
func test_tier_preload_paths_match_runtime_materials() -> void:
	for character: String in MeshyRig.CORE_CHARACTERS:
		var low_path := MeshyRig.tier_appearance_preload_path(character, "low")
		assert_eq(low_path, MeshyRig.DIR + character + "/" + character + "_albedo_1k.png",
				character + ": Low preloads its runtime albedo")
		assert_true(ResourceLoader.exists(low_path), character + ": Low albedo resource exists")
		assert_ne(low_path, MeshyRig.tier_material_path(character, "low"),
				character + ": legacy stylized material is not the Low runtime dependency")
		for tier: String in ["medium", "high"]:
			var material_path := MeshyRig.tier_appearance_preload_path(character, tier)
			assert_eq(material_path, MeshyRig.tier_material_path(character, tier),
					character + ": %s preloads its material" % tier)
			assert_true(ResourceLoader.exists(material_path),
					character + ": %s material resource exists" % tier)
		for tier: String in ["low", "medium", "high"]:
			var mesh_paths := MeshyRig.tier_mesh_preload_paths(character, tier)
			assert_true(mesh_paths.has(MeshyRig.tier_mesh_path(character, tier)),
					character + ": %s body mesh is preloaded" % tier)
			if tier != "high":
				assert_true(mesh_paths.has(MeshyRig.tier_mesh_path(character, "high")),
						character + ": first-person High arms mesh is preloaded from %s" % tier)
			else:
				assert_eq(mesh_paths.size(), 1, character + ": High mesh is not duplicated")
			for mesh_path: String in mesh_paths:
				assert_true(ResourceLoader.exists(mesh_path), character + ": mesh preload path exists: " + mesh_path)


## First-person extraction accepts valid unindexed surfaces and float bone-index arrays.
func test_first_person_arm_cut_accepts_unindexed_integer_bone_arrays() -> void:
	var mesh := _first_person_arm_fixture(false, false, false, false)
	var skin := Skin.new()
	skin.add_named_bind("RightArm", Transform3D.IDENTITY)
	var skeleton := Skeleton3D.new()
	var cut := ArmoredRig._arms_only(mesh, skin, skeleton, {"RightArm": true})
	assert_eq(cut.get_surface_count(), 1, "valid unindexed triangle survives extraction")
	assert_eq(cut.get_faces().size(), 3, "all three arm vertices remain")


## Invalid skin influence indices and mismatched weight arrays reject the whole cut.
func test_first_person_arm_cut_rejects_invalid_skin_arrays() -> void:
	var skin := Skin.new()
	skin.add_named_bind("RightArm", Transform3D.IDENTITY)
	var skeleton := Skeleton3D.new()
	var invalid_bone := ArmoredRig._arms_only(
			_first_person_arm_fixture(false, true, false, true), skin, skeleton, {"RightArm": true})
	var invalid_weights := ArmoredRig._arms_only(
			_first_person_arm_fixture(false, false, true, true), skin, skeleton, {"RightArm": true})
	assert_eq(invalid_bone.get_surface_count(), 0, "out-of-range Skin bind index is rejected")
	assert_eq(invalid_weights.get_surface_count(), 0, "out-of-range influence weights are rejected")


## A zero-length bind-space upper arm must not divide by zero during the shoulder cut.
func test_first_person_shoulder_cut_ignores_degenerate_segments() -> void:
	assert_false(ArmoredRig._near_shoulder(Vector3.ZERO, [[Vector3.ZERO, Vector3.ZERO]]))


func _first_person_arm_fixture(float_bones: bool, invalid_bone: bool, invalid_weights: bool, indexed: bool) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)
	])
	var bone_index := 1.0 if invalid_bone else 0.0
	if float_bones:
		arrays[Mesh.ARRAY_BONES] = PackedFloat32Array([
			bone_index, 0, 0, 0, bone_index, 0, 0, 0, bone_index, 0, 0, 0
		])
	else:
		arrays[Mesh.ARRAY_BONES] = PackedInt32Array([
			int(bone_index), 0, 0, 0, int(bone_index), 0, 0, 0, int(bone_index), 0, 0, 0
		])
	var weights := PackedFloat32Array([
		1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0
	])
	if invalid_weights:
		weights[0] = 1.5
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	if indexed:
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Each tier's material keeps PBR lighting; low uses only a 1K albedo map.
func test_tier_materials() -> void:
	for c: String in CharacterRig.SELECTABLE:
		if MeshyRig.MIXAMO.has(c):
			continue
		var high: ShaderMaterial = load(MeshyRig.tier_material_path(c, "high"))
		var medium: ShaderMaterial = load(MeshyRig.tier_material_path(c, "medium"))
		var low: ShaderMaterial = MeshyRig.make_tier_material(c, "low", Color.ORANGE)
		assert_eq(high.shader, MeshyRig.SHADER)
		assert_eq((high.get_shader_parameter("albedo_tex") as Texture2D).get_width(), 2048, c + ": high 2K")
		assert_eq((medium.get_shader_parameter("normal_tex") as Texture2D).get_width(), 1024, c + ": medium 1K")
		assert_eq(low.shader, MeshyRig.SHADER, c + ": low keeps the shared PBR shader")
		assert_eq((low.get_shader_parameter("albedo_tex") as Texture2D).get_width(), 1024, c + ": low uses one 1K albedo")
		assert_false(low.get_shader_parameter("use_pbr_maps"), c + ": low omits extra PBR maps")
		assert_eq(low.get_shader_parameter("fallback_roughness"), 0.72, c + ": low roughness fallback")
		assert_eq(low.get_shader_parameter("fallback_metallic"), 0.35, c + ": low metallic fallback")


func test_rigs_pick_the_tier_for_their_view() -> void:
	var third := MeshyRig.new("vanguard")
	add_child_autofree(third)
	third.setup(Color.ORANGE)
	var close := MeshyRig.new("vanguard")
	close.full_detail = true
	add_child_autofree(close)
	close.setup(Color.ORANGE)
	var mi_of := func(r: Node) -> MeshInstance3D:
		return r.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	assert_eq(third.tier, MeshyRig.current_tier(), "third person: the quality's tier")
	assert_same(mi_of.call(third).mesh, load(MeshyRig.tier_mesh_path("vanguard", third.tier)))
	assert_eq(close.tier, "high", "close-up: high")
	assert_same(mi_of.call(close).mesh, load(MeshyRig.tier_mesh_path("vanguard", "high")))
	var mat := mi_of.call(third).material_override as ShaderMaterial
	assert_ne(mat, load(MeshyRig.tier_material_path("vanguard", third.tier)), "a copy: the colour is per player")
	assert_eq(mat.get_shader_parameter("team_color"), Color.ORANGE)
	assert_true(third.make_first_person())
	var arms: Mesh = mi_of.call(third).mesh
	assert_gt(arms.get_faces().size(), (load(MeshyRig.tier_mesh_path("vanguard", "medium")) as Mesh).get_faces().size() / 10,
			"first person: arms cut from the full mesh")


## Meshy rigs load only their tier's textures; native Mixamo rigs keep their
## source scene's own mesh and materials.
func test_rig_scenes_match_their_character_pipeline() -> void:
	for c: String in CharacterRig.SELECTABLE:
		if MeshyRig.MIXAMO.has(c):
			var native: Node = (load(MeshyRig.scene_path(c)) as PackedScene).instantiate()
			var native_meshes := native.find_children("*", "MeshInstance3D", true, false)
			assert_eq(native_meshes.size(), 1, c)
			assert_not_null((native_meshes[0] as MeshInstance3D).mesh, c + ": native mesh kept")
			assert_not_null((native_meshes[0] as MeshInstance3D).mesh.surface_get_material(0), c + ": native material kept")
			assert_eq(native.find_children("*", "Skeleton3D", true, false).size(), 1, c + ": skeleton kept")
			native.free()
			continue
		var model: Node = (load(MeshyRig.rig_scene_path(c)) as PackedScene).instantiate()
		var mis := model.find_children("*", "MeshInstance3D", true, false)
		assert_eq(mis.size(), 1, c)
		assert_null((mis[0] as MeshInstance3D).mesh, c + ": no mesh")
		assert_eq(model.find_children("*", "Skeleton3D", true, false).size(), 1, c + ": skeleton kept")
		model.free()
