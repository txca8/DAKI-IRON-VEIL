class_name ReducedMesh
extends RefCounted
## The selectable characters' meshes cut down for third person (PLAN §3.10
## GPU budget): the base level becomes the mesh's own first LOD (about half
## the triangles), the coarser LODs stay, and the vertices none of them use
## are dropped. LODs alone only trim indices: every remote player was still
## skinning all 26-31k vertices of the full mesh each frame, at any
## distance. The reduced mesh skins about half that. First person and the
## character screen keep the full mesh (MeshyRig.full_detail).
##
## Built from the mesh's own LODs (no new simplification) and saved by
## tools/bake_character_tiers.gd as MeshyRig.tier_mesh_path.


## `mesh` with LOD `base_lod` (1 = the first coarser level) as its base level
## and no surface materials (the rig brings its quality tier's), or `mesh`
## itself where it has no LODs (or no CPU-side data).
static func build(mesh: ArrayMesh, base_lod: int = 1, skin: Skin = null) -> ArrayMesh:
	var out := ArrayMesh.new()
	out.custom_aabb = mesh.custom_aabb
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var lods := lods_of(mesh, s).slice(base_lod - 1)
		if lods.is_empty() or (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
			return mesh
		# Godot's skinned-mesh LOD simplifier can collapse small but important
		# regions such as the head. Replace those regions in each LOD with their
		# original triangles before compacting the vertex buffers.
		if skin != null:
			lods = preserve_bone_regions(arrays, lods, skin, PackedStringArray(["Head", "neck"]))
		var levels: Array[PackedInt32Array] = []
		for l: Array in lods:
			levels.append(l[1])
		var reduced := compact(arrays, levels)
		var coarser := {}
		for i in range(1, lods.size()):
			coarser[lods[i][0]] = reduced[1][i]
		var flags: int = mesh.surface_get_format(s) & (Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, reduced[0], [], coarser, flags)
		out.surface_set_name(s, mesh.surface_get_name(s))
	return out


## Replaces simplified triangles touching protected bone regions with the
## original triangles, preserving the silhouette while retaining reduction
## elsewhere. Skin bind indices are the same indices stored in ARRAY_BONES.
static func preserve_bone_regions(arrays: Array, lods: Array, skin: Skin, bone_names: PackedStringArray) -> Array:
	var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var bones := arrays[Mesh.ARRAY_BONES] as PackedInt32Array
	var weights := arrays[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array
	var full_indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
	if vertices.is_empty() or bones.is_empty() or weights.is_empty() or full_indices.is_empty():
		return lods
	var stride := int(weights.size() / vertices.size())
	if (stride != 4 and stride != 8) or bones.size() != weights.size():
		return lods
	var protected_binds: Dictionary = {}
	for bind in skin.get_bind_count():
		if bone_names.has(String(skin.get_bind_name(bind))):
			protected_binds[bind] = true
	if protected_binds.is_empty():
		return lods
	var protected := PackedByteArray()
	protected.resize(vertices.size())
	protected.fill(0)
	for vertex in vertices.size():
		for influence in stride:
			var at := vertex * stride + influence
			if weights[at] > 0.01 and protected_binds.has(bones[at]):
				protected[vertex] = 1
				break
	var original_region := PackedInt32Array()
	for i in range(0, full_indices.size(), 3):
		var a := full_indices[i]
		var b := full_indices[i + 1]
		var c := full_indices[i + 2]
		if protected[a] != 0 or protected[b] != 0 or protected[c] != 0:
			original_region.append(a)
			original_region.append(b)
			original_region.append(c)
	if original_region.is_empty():
		return lods
	var preserved: Array = []
	for level: Array in lods:
		var source := level[1] as PackedInt32Array
		var indices := PackedInt32Array()
		for i in range(0, source.size(), 3):
			var a := source[i]
			var b := source[i + 1]
			var c := source[i + 2]
			if protected[a] == 0 and protected[b] == 0 and protected[c] == 0:
				indices.append(a)
				indices.append(b)
				indices.append(c)
		indices.append_array(original_region)
		preserved.append([level[0], indices])
	return preserved


## Surface `s`'s LODs, finest first: [edge length, indices] pairs.
static func lods_of(mesh: ArrayMesh, s: int) -> Array:
	var d := RenderingServer.mesh_get_surface(mesh.get_rid(), s)
	var count: int = d.get("index_count", 0)
	var base: PackedByteArray = d.get("index_data", PackedByteArray())
	if count == 0 or base.is_empty():
		return []
	var wide := base.size() / count == 4
	var out := []
	for l: Dictionary in d.get("lods", []):
		var bytes: PackedByteArray = l.index_data
		var idx := PackedInt32Array()
		if wide:
			idx = bytes.to_int32_array()
		else:
			idx.resize(bytes.size() / 2)
			for i in idx.size():
				idx[i] = bytes.decode_u16(i * 2)
		out.append([float(l.edge_length), idx])
	return out


## `arrays` (a surface's, decompressed) keeping only the vertices `levels`
## use, `levels[0]` as the index array. Returns [arrays, levels remapped].
static func compact(arrays: Array, levels: Array[PackedInt32Array]) -> Array:
	var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var remap := PackedInt32Array()
	remap.resize(count)
	remap.fill(-1)
	var order := PackedInt32Array()
	var out_levels: Array[PackedInt32Array] = []
	for level in levels:
		var mapped := PackedInt32Array()
		mapped.resize(level.size())
		for i in level.size():
			var v := level[i]
			if remap[v] < 0:
				remap[v] = order.size()
				order.append(v)
			mapped[i] = remap[v]
		out_levels.append(mapped)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for k in Mesh.ARRAY_MAX:
		if k == Mesh.ARRAY_INDEX or arrays[k] == null:
			continue
		out[k] = _gather(arrays[k], order, count)
	out[Mesh.ARRAY_INDEX] = out_levels[0]
	return [out, out_levels]


## The per-vertex entries of `src` (a packed array, any stride) at `order`.
static func _gather(src: Variant, order: PackedInt32Array, count: int) -> Variant:
	var stride: int = src.size() / count
	var dst: Variant = src.duplicate()
	dst.resize(order.size() * stride)
	if stride == 1:
		for j in order.size():
			dst[j] = src[order[j]]
	else:
		for j in order.size():
			var o := order[j] * stride
			var p := j * stride
			for t in stride:
				dst[p + t] = src[o + t]
	return dst
