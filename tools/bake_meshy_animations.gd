extends SceneTree
## Rebuilds the four core Meshy animation libraries before export.
## Source GLBs are build-time inputs only; the exported game ships the baked
## AnimationLibrary resources and never retargets the full library on Android.

const CORE_CHARACTERS: PackedStringArray = ["sentinel", "vanguard", "operative", "spacer"]


func _init() -> void:
	var failed := false
	for character: String in CORE_CHARACTERS:
		var rig := MeshyRig.new(character)
		root.add_child(rig)
		rig.setup(Color.WHITE)
		if not rig.is_setup_ready() or rig._tree == null or rig._hold == null or not rig._weapon_arm_setup_valid():
			push_error("Character animation bake failed for '%s': body, AnimationTree, HoldWeapon, or two-arm IK was not ready." % character)
			rig.free()
			failed = true
			break

		var library := MeshyRig._libraries.get(character) as AnimationLibrary
		var skeleton_path := String(rig._model.get_path_to(rig._skeleton))
		var errors := MeshyRig._animation_library_errors(library, skeleton_path, true)
		for clip: String in ArmoredRig.DIRECTIONAL_CLIPS:
			if not library.has_animation(clip):
				errors.append("missing generated directional clip '%s'" % clip)
		if not errors.is_empty():
			push_error("Character animation bake validation failed for '%s': %s" % [character, "; ".join(errors)])
			rig.free()
			failed = true
			break

		rig.set_weapon(&"pulse_rifle")
		if rig._weapon_node == null:
			push_error("Character animation bake failed for '%s': pulse rifle could not attach to the validated hand rig." % character)
			rig.free()
			failed = true
			break
		if not rig.make_first_person():
			push_error("Character animation bake failed for '%s': first-person arm extraction did not produce a valid mesh." % character)
			rig.free()
			failed = true
			break

		var output_path := MeshyRig.anims_path(character)
		var save_error := ResourceSaver.save(library, output_path)
		if save_error != OK:
			push_error("Could not save '%s': %s" % [output_path, error_string(save_error)])
			rig.free()
			failed = true
			break

		print("Baked %s animation library: %s (%d clips)" % [
				character, output_path, library.get_animation_list_size()])
		rig.free()

	if failed:
		quit(1)
	else:
		quit(0)
