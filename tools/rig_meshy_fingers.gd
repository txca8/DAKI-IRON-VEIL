extends SceneTree
## Adds finger bones to a Meshy character (Meshy's auto-rig has none): three
## per finger and thumb on each hand, placed from the hand mesh and skinned by
## distance to the bone segments. Writes a re-weighted mesh and a skin with
## the extra binds next to the model; MeshyRig adds the bones to its skeleton
## from the skin. Then bakes the character's retargeted animation clips
## (MeshyRig.anims_path), so the game doesn't bake them at run time.
##
##   godot --headless -s tools/rig_meshy_fingers.gd -- sentinel
##
## In the hand bone's space (centimetres) the fingers run along +Y; the
## thumb's tip is the cluster across a gap from the four fingers.

const FINGERS := ["Index", "Middle", "Ring", "Pinky"]
const KNUCKLE_Y := 13.0  ## where the fingers leave the palm
const MCP_DEPTH := 1.5  ## knuckle joints sit this far inside the palm
const PALM_FADE := 2.0  ## finger weights fade out over this far below the knuckles
const MIN_HAND := 0.5  ## vertices mostly on the hand place the bones


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("rig_meshy_fingers: expected one selectable Meshy character argument.")
		quit(1)
		return
	var character: String = args[0]
	if not CharacterRig.SELECTABLE.has(character) or MeshyRig.MIXAMO.has(character):
		push_error("rig_meshy_fingers: '%s' is not a Meshy character; use a selectable Meshy character only." % character)
		quit(1)
		return
	var packed := load(MeshyRig.scene_path(character)) as PackedScene
	if packed == null:
		push_error("rig_meshy_fingers: could not load source scene for '%s'." % character)
		quit(1)
		return
	var scene: Node = packed.instantiate()
	var meshes := scene.find_children("*", "MeshInstance3D", true, false)
	if meshes.size() != 1:
		push_error("rig_meshy_fingers: expected one MeshInstance3D for '%s', found %d." % [character, meshes.size()])
		scene.free()
		quit(1)
		return
	var mi := meshes[0] as MeshInstance3D
	var source_mesh := mi.mesh as ArrayMesh
	var skin: Skin
	if mi.skin != null:
		skin = mi.skin.duplicate() as Skin
	if source_mesh == null or source_mesh.get_surface_count() != 1 or skin == null:
		push_error("rig_meshy_fingers: '%s' requires one ArrayMesh surface and a Skin." % character)
		scene.free()
		quit(1)
		return
	var arrays := source_mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	if verts.is_empty() or bones.size() != verts.size() * 4 or weights.size() != verts.size() * 4:
		push_error("rig_meshy_fingers: '%s' has empty vertices or unsupported skin influence arrays." % character)
		scene.free()
		quit(1)
		return
	var hand_binds := {"Right": _bind(skin, "RightHand"), "Left": _bind(skin, "LeftHand")}
	for side: String in ["Right", "Left"]:
		if int(hand_binds[side]) < 0:
			push_error("rig_meshy_fingers: '%s' is missing the %sHand skin bind." % [character, side])
			scene.free()
			quit(1)
			return
	var added := 0
	for side: String in ["Right", "Left"]:
		var hand: int = hand_binds[side]
		var hand_pose := skin.get_bind_pose(hand)
		var pts := PackedVector3Array()
		for i in verts.size():
			if _weight(bones, weights, i, hand) >= MIN_HAND:
				pts.append(hand_pose * verts[i])
		var chains := _chains(pts)  ## name -> [joint0, joint1, joint2, tip], hand space
		if chains.size() != FINGERS.size() + 1:
			push_error("rig_meshy_fingers: could not derive all finger chains for '%s' %s hand." % [character, side])
			scene.free()
			quit(1)
			return
		# Bones: each joint, parented to the previous one (the first to the hand).
		var segments := []  ## [bind, from, to, fades]
		for name: String in chains:
			var chain: Array = chains[name]
			for k in 3:
				var bind := skin.get_bind_count()
				skin.add_named_bind("%sHand%s%d" % [side, name, k + 1], Transform3D(Basis(), -(chain[k] as Vector3)) * hand_pose)
				segments.append([bind, chain[k], chain[k + 1], name != "Thumb" and k == 0])
				added += 1
		var knuckle := 0.0
		for name: String in FINGERS:
			knuckle += (chains[name][0] as Vector3).y / FINGERS.size()
		var palm_tip := Vector3.ZERO
		for name: String in FINGERS:
			palm_tip += (chains[name][0] as Vector3) / FINGERS.size()
		segments.append([hand, Vector3.ZERO, palm_tip, false])
		# Re-weight: each vertex's hand share goes to the nearest segments.
		for i in verts.size():
			var wh := _weight(bones, weights, i, hand)
			if wh <= 0.0:
				continue
			var p := hand_pose * verts[i]
			var fade := smoothstep(knuckle - PALM_FADE, knuckle, p.y)
			var share := {}
			var total := 0.0
			for segment: Array in segments:
				var d := maxf(_seg_dist(p, segment[1], segment[2]), 0.3)
				var w := 1.0 / pow(d, 4.0)
				if segment[3]:
					w *= fade
				share[segment[0]] = share.get(segment[0], 0.0) + w
				total += w
			var influences := {}
			for k in 4:
				var b := bones[i * 4 + k]
				if b != hand and weights[i * 4 + k] > 0.0:
					influences[b] = influences.get(b, 0.0) + weights[i * 4 + k]
			for b: int in share:
				influences[b] = influences.get(b, 0.0) + wh * share[b] / total
			_write(bones, weights, i, influences)
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, source_mesh.surface_get_material(0))
	im.generate_lods(60.0, 0.0, [])
	var mesh := im.get_mesh()
	var err := ResourceSaver.save(mesh, MeshyRig.finger_mesh_path(character))
	var err2 := ResourceSaver.save(skin, MeshyRig.finger_skin_path(character))
	print("rig_meshy_fingers %s: %d bones added, mesh %s, skin %s" % [character, added, error_string(err), error_string(err2)])
	scene.free()
	if err != OK or err2 != OK:
		quit(1)
		return
	var err3 := _bake_anims(character)
	quit(0 if err3 == OK else 1)


func _bake_anims(character: String) -> Error:
	var packed := load(MeshyRig.scene_path(character)) as PackedScene
	if packed == null:
		push_error("rig_meshy_fingers: could not reload model '%s' for animation baking." % character)
		return ERR_FILE_NOT_FOUND
	var model := packed.instantiate()
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		push_error("rig_meshy_fingers: model '%s' has no Skeleton3D." % character)
		model.free()
		return ERR_INVALID_DATA
	var sk := skeletons[0] as Skeleton3D
	var lib: AnimationLibrary = MeshyRig._retarget_to(character, sk, String(model.get_path_to(sk)), true)
	if lib == null:
		push_error("rig_meshy_fingers: retargeting failed for '%s'; animation resource was not saved." % character)
		model.free()
		return ERR_INVALID_DATA
	for clip: String in ArmoredRig.CLIPS:
		if not lib.has_animation(clip):
			push_error("rig_meshy_fingers: '%s' is missing required clip '%s'." % [character, clip])
			model.free()
			return ERR_INVALID_DATA
	var err := ResourceSaver.save(lib, MeshyRig.anims_path(character))
	if err == OK and MeshyRig.CORE_CHARACTERS.has(character):
		var manifest_error := MeshyRig._save_retarget_manifest(
				lib, String(model.get_path_to(sk)), MeshyRig.baked_retarget_manifest_path(character))
		if manifest_error != OK:
			push_error("rig_meshy_fingers: could not save retarget manifest for '%s': %s" % [
					character, error_string(manifest_error)])
			err = manifest_error
	print("rig_meshy_fingers %s: %d clips baked, %s" % [character, lib.get_animation_list().size(), error_string(err)])
	model.free()
	return err


## Finger and thumb chains from the hand's vertices (hand space).
func _chains(pts: PackedVector3Array) -> Dictionary:
	if pts.size() < 8:
		return {}
	# Past the knuckles: the thumb's tip and the fingers, split at the widest gap in x.
	var up := []
	for p in pts:
		if p.y > KNUCKLE_Y:
			up.append(p)
	if up.size() < 8:
		return {}
	up.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	var gap := 0
	for i in up.size() - 1:
		if up[i + 1].x - up[i].x > up[gap + 1].x - up[gap].x:
			gap = i
	var low := up.slice(0, gap + 1)
	var high := up.slice(gap + 1)
	var thumb_low := low.size() < high.size()  ## thumb on -x (right hand) or +x
	var fingers: Array = high if thumb_low else low
	var thumb: Array = low if thumb_low else high
	# Fingers: four equal bands across the finger cluster, index next to the thumb.
	var xs := []
	for p: Vector3 in fingers:
		if p.y > KNUCKLE_Y + 2.0:
			xs.append(p.x)
	if xs.size() < 8 or thumb.is_empty():
		return {}
	xs.sort()
	var lo: float = xs[int(xs.size() * 0.02)]
	var hi: float = xs[int(xs.size() * 0.98)]
	if not is_finite(lo) or not is_finite(hi) or hi - lo < 1e-4:
		return {}
	var out := {}
	for k in 4:
		var band := k if thumb_low else 3 - k
		var a := lerpf(lo, hi, band / 4.0)
		var b := lerpf(lo, hi, (band + 1) / 4.0)
		var member := []
		for p: Vector3 in fingers:
			if (p.x >= a or band == 0) and (p.x < b or band == 3):
				member.append(p)
		if member.is_empty():
			return {}
		var top := 0.0
		for p: Vector3 in member:
			top = maxf(top, p.y)
		top -= 0.3
		var length := top - KNUCKLE_Y
		var base := _slice(member, KNUCKLE_Y + 0.3) - Vector3(0.0, MCP_DEPTH, 0.0)
		out[FINGERS[k]] = [base, _slice(member, KNUCKLE_Y + length * 0.42),
				_slice(member, KNUCKLE_Y + length * 0.72), _slice(member, top - 0.3)]
	# Thumb: from the ball of the thumb, through the middle of its tip cluster, to its farthest point.
	var sign := -1.0 if thumb_low else 1.0
	var side := []
	for p in pts:
		side.append(p.x * sign)
	side.sort()
	var edge: float = side[int(side.size() * 0.85)]
	var ball := Vector3.ZERO
	var n := 0
	for p in pts:
		if p.x * sign > edge and p.y > 4.0 and p.y < 11.0:
			ball += p
			n += 1
	ball /= maxi(n, 1)
	var base := Vector3(ball.x * 0.45, 3.0, ball.z)
	var tip: Vector3 = thumb[0]
	for p: Vector3 in thumb:
		if p.distance_to(base) > tip.distance_to(base):
			tip = p
	out["Thumb"] = [base, ball, ball.lerp(tip, 0.55), tip]
	for name: String in out:
		var chain: Array = out[name]
		if chain.size() != 4:
			return {}
		for joint in 3:
			var segment: Vector3 = chain[joint + 1] - chain[joint]
			if not segment.is_finite() or segment.length_squared() < 1e-8:
				return {}
	return out


## Centroid of `pts` within a thin slice around height `y`.
func _slice(pts: Array, y: float) -> Vector3:
	var c := Vector3.ZERO
	var n := 0
	for p: Vector3 in pts:
		if absf(p.y - y) < 0.8:
			c += p
			n += 1
	return c / n if n > 0 else Vector3(0.0, y, 0.0)


func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var length_squared := ab.length_squared()
	if length_squared < 1e-8:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / length_squared, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _bind(skin: Skin, name: String) -> int:
	for b in skin.get_bind_count():
		if skin.get_bind_name(b) == name:
			return b
	return -1


func _weight(bones: PackedInt32Array, weights: PackedFloat32Array, i: int, bind: int) -> float:
	var w := 0.0
	for k in 4:
		if bones[i * 4 + k] == bind:
			w += weights[i * 4 + k]
	return w


## The four largest influences, normalised.
func _write(bones: PackedInt32Array, weights: PackedFloat32Array, i: int, influences: Dictionary) -> void:
	var keys := influences.keys()
	if keys.is_empty():
		return
	keys.sort_custom(func(a: int, b: int) -> bool: return influences[a] > influences[b])
	var total := 0.0
	for k in mini(4, keys.size()):
		total += influences[keys[k]]
	if not is_finite(total) or total <= 1e-8:
		return
	for k in 4:
		bones[i * 4 + k] = keys[k] if k < keys.size() else 0
		weights[i * 4 + k] = influences[keys[k]] / total if k < keys.size() else 0.0
