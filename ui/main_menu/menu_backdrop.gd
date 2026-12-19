extends Node3D
## Lobby hangar: a grey concrete military hangar at human scale. The operator
## stands inside it (set_hero) on the same floor, under the same lights, seen
## by the same camera. One glowing cyan pillar is the scene's only strong
## colour, matching UiStyle.ACCENT.
##
## Scale: metres. The operator is 1.8 m tall and stands at the origin (floor at
## y = 0). The camera sits at +Z looking towards -Z. All positions below are
## starting values to tune by eye against the reference image.

const CYAN := Color(0.30, 0.86, 1.0)
const CONCRETE := Color(0.125, 0.13, 0.135)
const CONCRETE_DARK := Color(0.11, 0.115, 0.12)
const STEEL := Color(0.16, 0.17, 0.18)
const OLIVE := Color(0.17, 0.20, 0.12)
const OLIVE_DARK := Color(0.10, 0.12, 0.075)
const YELLOW := Color(0.95, 0.72, 0.08)
const TUBE_WHITE := Color(0.86, 0.93, 1.0)
const SCREEN_GREEN := Color(0.25, 0.9, 0.7)

## Camera: fixed with a tiny hand-held sway (+-0.1 m at most).
const CAM_POS := Vector3(0.0, 1.2, 1.9)
const CAM_TARGET := Vector3(0.0, 1.2, 0.0)
const CAM_FOV := 45.0
const CAM_SWAY := 0.08

## Primaries shown on the weapon rack (ids from WeaponModels.MODELS).
const RACK_WEAPONS: Array[StringName] = [&"pulse_rifle", &"burst_rifle", &"scatter_gun", &"flux_smg"]

var _camera := Camera3D.new()
var _time: float = 0.0
var _hero: Node3D
var _materials := {}  ## one material per look, shared by every box


func _ready() -> void:
	# With the background plate present the hangar is the image and only the
	# operator, lights, glows and dust are real 3D on top of it. Without it
	# (image missing) the procedural hangar below is built instead.
	var has_plate := _build_plate()
	_build_environment(has_plate)
	if not has_plate:
		_build_hangar()
		_build_dressing()
	_build_camera()
	if has_plate:
		_build_plate_overlays()
	_time = randf() * 20.0
	_process(0.0)


## Puts the operator into the scene, standing on the floor at the origin.
## Replaces the previous one (the caller frees it).
func set_hero(rig: Node3D) -> void:
	_hero = rig
	if rig == null:
		return
	if rig.get_parent() != self:
		add_child(rig)
	rig.position = Vector3.ZERO


# --- Environment and lighting ---

func _build_environment(plate: bool = false) -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.045, 0.05)
	if plate:
		# Canvas layers up to -1 are drawn behind the 3D scene: the plate.
		env.background_mode = Environment.BG_CANVAS
		env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.56, 0.56, 0.58)
	env.ambient_light_energy = 0.4
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if plate else Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = not plate
	env.glow_intensity = 0.6
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.0
	# Haze: depth fog only (volumetric fog is not available on Mobile).
	env.fog_enabled = not plate
	env.fog_light_color = Color(0.20, 0.23, 0.27)
	env.fog_density = 0.036
	world.environment = env
	add_child(world)

	# Key light: cool white from above and in front. The only shadow caster.
	var sun := DirectionalLight3D.new()
	sun.name = "KeyLight"
	sun.rotation_degrees = Vector3(-52.0, 18.0, 0.0)
	sun.light_color = Color(0.92, 0.96, 1.0)
	sun.light_energy = 0.8
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 9.0
	sun.shadow_bias = 0.04
	add_child(sun)

	# Cyan rim behind and to the right of the operator, beside the pillar.
	_add_point_light("RimLight", Vector3(1.6, 1.7, -1.4), CYAN, 0.9, 4.5)
	# Soft fill from the camera side so the shadow side is not black.
	_add_point_light("FillLight", Vector3(-1.8, 1.9, 2.2), Color(0.95, 0.94, 0.92), 1.6, 6.0)


func _add_point_light(label: String, at: Vector3, tint: Color, power: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = label
	light.position = at
	light.light_color = tint
	light.light_energy = power
	light.omni_range = reach
	light.shadow_enabled = false
	add_child(light)
	return light


# --- Architecture ---

func _build_hangar() -> void:
	# Floor: dark wet concrete.
	_add_box("Floor", Vector3(0, -0.1, -4), Vector3(30, 0.2, 30), CONCRETE_DARK, 0.1, 0.45)
	# Walls: back wall, side walls, ceiling.
	_add_box("BackWall", Vector3(0, 4.5, -14), Vector3(30, 9, 0.5), CONCRETE, 0.05, 0.85)
	_add_box("LeftWall", Vector3(-15, 4.5, -4), Vector3(0.5, 9, 30), CONCRETE, 0.05, 0.85)
	_add_box("RightWall", Vector3(15, 4.5, -4), Vector3(0.5, 9, 30), CONCRETE, 0.05, 0.85)
	_add_box("Ceiling", Vector3(0, 9.2, -4), Vector3(30, 0.4, 30), CONCRETE_DARK, 0.2, 0.7, Color.BLACK, 0.0, false)

	# Steel ribs on the back wall.
	for x in range(-13, 14, 4):
		_add_box("Rib_%d" % x, Vector3(x, 4.5, -13.65), Vector3(0.4, 9, 0.3), STEEL, 0.6, 0.45)
	_add_box("BackBeam", Vector3(0, 6.2, -13.6), Vector3(30, 0.35, 0.35), STEEL, 0.6, 0.45)
	_add_existing_prop("Door_Frame_Square.gltf", Vector3(-7.5, 0.0, -13.4), 0.0, 1.0)
	_add_existing_prop("Door_Frame_Square.gltf", Vector3(8.5, 0.0, -13.4), 0.0, 1.0)

	# Yellow floor markings: a bay outline around the operator.
	for x in [-5.5, 5.5]:
		_add_box("BayLineSide_%s" % str(x), Vector3(x, 0.005, -3.5), Vector3(0.12, 0.01, 11.0), YELLOW, 0.0, 0.5, YELLOW, 0.25)
	_add_box("BayLineBack", Vector3(0, 0.005, -9.0), Vector3(11.0, 0.01, 0.12), YELLOW, 0.0, 0.5, YELLOW, 0.25)
	var diagonal := _add_box("BayLineDiagonal", Vector3(-2.0, 0.005, -6.2), Vector3(0.12, 0.01, 7.5), YELLOW, 0.0, 0.5, YELLOW, 0.25)
	diagonal.rotation.y = deg_to_rad(52.0)

	# The cyan pillar: the one strong colour in the room (right of centre).
	var px := 2.9
	var pz := -9.0
	_add_box("PillarHousing", Vector3(px, 1.5, pz), Vector3(1.0, 3.0, 0.9), CONCRETE_DARK, 0.7, 0.35)
	_add_box("PillarBarL", Vector3(px - 0.2, 1.6, pz + 0.48), Vector3(0.13, 2.3, 0.06), TUBE_WHITE, 0.0, 0.2, CYAN, 3.5)
	_add_box("PillarBarR", Vector3(px + 0.2, 1.6, pz + 0.48), Vector3(0.13, 2.3, 0.06), TUBE_WHITE, 0.0, 0.2, CYAN, 3.5)
	_add_box("PillarTop", Vector3(px, 3.55, pz), Vector3(0.8, 0.95, 0.8), Color(0.8, 0.97, 1.0), 0.0, 0.2, CYAN, 1.8)
	_add_box("PillarBase", Vector3(px, 0.1, pz), Vector3(1.6, 0.2, 1.3), STEEL, 0.7, 0.4)
	# Glowing floor outline around the pillar's platform.
	_add_box("PlatformFront", Vector3(px, 0.005, pz + 1.6), Vector3(3.2, 0.01, 0.06), CYAN, 0.0, 0.3, CYAN, 2.0)
	_add_box("PlatformBack", Vector3(px, 0.005, pz - 1.6), Vector3(3.2, 0.01, 0.06), CYAN, 0.0, 0.3, CYAN, 1.2)
	_add_box("PlatformLeft", Vector3(px - 1.6, 0.005, pz), Vector3(0.06, 0.01, 3.2), CYAN, 0.0, 0.3, CYAN, 1.6)
	_add_box("PlatformRight", Vector3(px + 1.6, 0.005, pz), Vector3(0.06, 0.01, 3.2), CYAN, 0.0, 0.3, CYAN, 1.6)
	_add_point_light("PillarLight", Vector3(px, 2.2, pz + 1.5), CYAN, 1.1, 5.5)

	# Warm light from a doorway in the back wall: the one warm accent.
	_add_box("DoorGlow", Vector3(-7.5, 1.7, -13.55), Vector3(3.6, 3.4, 0.05), Color(0.9, 0.5, 0.15), 0.0, 0.5, Color(1.0, 0.55, 0.15), 1.4)
	_add_point_light("DoorLight", Vector3(-7.5, 2.0, -11.5), Color(1.0, 0.6, 0.25), 0.9, 7.0)

	# Upper catwalks with yellow guard rails: back, left, right.
	_build_catwalk("RearCatwalk", Vector3(0, 3.2, -12.4), Vector3(26.0, 0.18, 2.2), true)
	_build_catwalk("LeftCatwalk", Vector3(-13.4, 3.2, -4.5), Vector3(2.2, 0.18, 17.0), false)
	_build_catwalk("RightCatwalk", Vector3(13.4, 3.2, -4.5), Vector3(2.2, 0.18, 17.0), false)

	# Two rows of cold-white ceiling tubes hanging from the girders.
	for z in [-2.0, -8.0]:
		_add_box("Girder_%s" % str(z), Vector3(0, 8.7, z), Vector3(30, 0.3, 0.5), STEEL, 0.6, 0.5, Color.BLACK, 0.0, false)
		for x in [-7.0, 0.0, 7.0]:
			_add_box("Tube_%s_%s" % [str(x), str(z)], Vector3(x, 8.35, z), Vector3(3.2, 0.1, 0.2), TUBE_WHITE, 0.0, 0.3, TUBE_WHITE, 3.0)
	# Lower hanging tubes, visible in the upper part of the frame.
	_add_box("HangTubeA", Vector3(-4.4, 3.9, -7.5), Vector3(2.4, 0.08, 0.18), TUBE_WHITE, 0.0, 0.3, TUBE_WHITE, 3.0, false)
	_add_box("HangTubeB", Vector3(-0.9, 3.6, -9.5), Vector3(2.0, 0.08, 0.18), TUBE_WHITE, 0.0, 0.3, TUBE_WHITE, 3.0, false)
	_add_point_light("TubeLightFront", Vector3(0.0, 7.5, -2.0), Color(0.9, 0.95, 1.0), 1.1, 14.0)
	_add_point_light("TubeLightBack", Vector3(0.0, 7.5, -8.0), Color(0.9, 0.95, 1.0), 1.0, 14.0)


## Deck, yellow rail (top bar + posts). `along_x`: the run goes along X.
func _build_catwalk(label: String, at: Vector3, size: Vector3, along_x: bool) -> void:
	_add_box(label, at, size, STEEL, 0.6, 0.5)
	var length := size.x if along_x else size.z
	var rail_z := at.z + size.z * 0.5 - 0.05 if along_x else at.z
	var rail_x := at.x if along_x else at.x + (-size.x * 0.5 + 0.05 if at.x > 0.0 else size.x * 0.5 - 0.05)
	var rail_size := Vector3(length, 0.07, 0.07) if along_x else Vector3(0.07, 0.07, length)
	_add_box(label + "Rail", Vector3(rail_x, at.y + 1.0, rail_z), rail_size, YELLOW, 0.2, 0.5)
	_add_box(label + "RailMid", Vector3(rail_x, at.y + 0.5, rail_z), rail_size, YELLOW, 0.2, 0.5)
	# Posts share one mesh and one material through a MultiMesh: one draw call.
	var count := int(length / 1.6)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var post := BoxMesh.new()
	post.size = Vector3(0.07, 1.0, 0.07)
	multi.mesh = post
	multi.instance_count = count + 1
	for i in count + 1:
		var t := -length * 0.5 + (length * i) / float(count)
		var p := Vector3(t, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, t)
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(rail_x, at.y + 0.5, rail_z) + p))
	var instance := MultiMeshInstance3D.new()
	instance.name = label + "Posts"
	instance.multimesh = multi
	instance.material_override = _material(YELLOW, 0.2, 0.5)
	add_child(instance)


# --- Dressing: vehicles, weapon rack, crates, consoles ---

func _build_dressing() -> void:
	# Two military vehicles (primitives until glTF models are supplied).
	_add_vehicle("VehicleLeft", Vector3(-3.2, 0.0, -8.5), deg_to_rad(28.0), 0.65)
	_add_vehicle("VehicleRight", Vector3(7.5, 0.0, -9.0), deg_to_rad(-12.0), 0.65)

	_build_weapon_rack(Vector3(-3.0, 0.0, -5.0))

	# Foreground crates, cut by the frame at the lower left and right.
	_add_existing_prop("Prop_Crate.gltf", Vector3(-2.2, 0.0, -0.6), deg_to_rad(-8.0), 0.55)
	_add_existing_prop("Prop_Crate4.gltf", Vector3(-4.6, 0.39, -2.0), deg_to_rad(15.0), 0.7)
	_add_existing_prop("Prop_Crate_Large.gltf", Vector3(-6.2, 0.0, -3.5), deg_to_rad(17.0), 0.9)
	_add_existing_prop("Prop_Crate_Tarp_Large.gltf", Vector3(6.4, 0.0, -3.4), deg_to_rad(-9.0), 0.9)

	# Edge clutter from the shipped prop kit.
	_add_existing_prop("Prop_Locker.gltf", Vector3(-10.0, 0.0, -12.6), 0.0, 1.0)
	_add_existing_prop("Prop_Locker.gltf", Vector3(-8.9, 0.0, -12.6), 0.0, 1.0)
	_add_existing_prop("Prop_Barrel_Large.gltf", Vector3(4.6, 0.0, -5.4), 0.3, 1.0)
	_add_existing_prop("Prop_Barrel_Large.gltf", Vector3(5.2, 0.0, -5.9), 0.0, 1.0)

	# Consoles and screens, back right.
	_add_existing_prop("Prop_Desk_Medium.gltf", Vector3(5.0, 0.0, -7.5), deg_to_rad(-28.0), 1.0)
	var screen_a := _add_box("ScreenA", Vector3(5.0, 1.45, -7.85), Vector3(1.1, 0.62, 0.05), Color(0.02, 0.05, 0.05), 0.0, 0.3, SCREEN_GREEN, 0.9)
	screen_a.rotation.y = deg_to_rad(-28.0)
	var screen_b := _add_box("ScreenB", Vector3(6.5, 1.5, -8.4), Vector3(1.4, 0.8, 0.05), Color(0.02, 0.05, 0.06), 0.0, 0.3, CYAN, 0.8)
	screen_b.rotation.y = deg_to_rad(-28.0)

	_build_light_shafts()


func _add_vehicle(label: String, at: Vector3, yaw: float, size_scale: float = 1.0) -> void:
	var root := Node3D.new()
	root.name = label
	root.position = at
	root.rotation.y = yaw
	root.scale = Vector3.ONE * size_scale
	add_child(root)
	var body := _material(OLIVE, 0.25, 0.8)
	var dark := _material(OLIVE_DARK, 0.3, 0.75)
	var rubber := _material(Color(0.04, 0.04, 0.04), 0.0, 0.9)
	_part(root, "Hull", Vector3(0, 1.05, 0), Vector3(4.6, 1.0, 2.1), body)
	_part(root, "Cabin", Vector3(0.9, 1.85, 0), Vector3(1.9, 0.8, 1.8), dark)
	_part(root, "Roof", Vector3(0.9, 2.3, 0), Vector3(2.1, 0.1, 2.0), body)
	_part(root, "Bed", Vector3(-1.2, 1.7, 0), Vector3(2.0, 0.4, 1.9), dark)
	_part(root, "Mount", Vector3(-1.2, 2.2, 0), Vector3(0.15, 0.7, 0.15), dark)
	_part(root, "Gun", Vector3(-1.5, 2.55, 0), Vector3(1.0, 0.12, 0.14), dark)
	for wx in [-1.5, 1.5]:
		for wz in [-1.05, 1.05]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.55
			cyl.bottom_radius = 0.55
			cyl.height = 0.45
			cyl.radial_segments = 14
			wheel.mesh = cyl
			wheel.material_override = rubber
			wheel.position = Vector3(wx, 0.55, wz)
			wheel.rotation.x = PI * 0.5
			root.add_child(wheel)


func _part(parent: Node3D, label: String, at: Vector3, size: Vector3, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.name = label
	var box := BoxMesh.new()
	box.size = size
	m.mesh = box
	m.material_override = mat
	m.position = at
	parent.add_child(m)


## Steel frame facing the camera with the shipped primaries hung on it.
func _build_weapon_rack(at: Vector3) -> void:
	var root := Node3D.new()
	root.name = "WeaponRack"
	root.position = at
	root.scale = Vector3.ONE * 0.8
	add_child(root)
	var steel := _material(STEEL, 0.7, 0.4)
	_part(root, "PostL", Vector3(-1.1, 1.1, 0), Vector3(0.1, 2.2, 0.1), steel)
	_part(root, "PostR", Vector3(1.1, 1.1, 0), Vector3(0.1, 2.2, 0.1), steel)
	_part(root, "Top", Vector3(0, 2.2, 0), Vector3(2.3, 0.1, 0.12), steel)
	_part(root, "RailUpper", Vector3(0, 1.45, 0), Vector3(2.2, 0.06, 0.1), steel)
	_part(root, "RailLower", Vector3(0, 0.75, 0), Vector3(2.2, 0.06, 0.1), steel)
	_part(root, "Backplate", Vector3(0, 1.1, -0.07), Vector3(2.1, 1.7, 0.03), _material(CONCRETE_DARK, 0.4, 0.6))
	var row := 0
	for id in RACK_WEAPONS:
		var weapon := WeaponModels.instantiate(id)
		if weapon == null:
			continue
		weapon.scale = Vector3.ONE * 2.1
		# Lying along X, muzzle to the left, one above the other.
		weapon.rotation.y = PI * 0.5
		weapon.position = Vector3(0.0, 0.55 + 0.42 * row, 0.05)
		root.add_child(weapon)
		row += 1


## 2-3 additive cones under the ceiling lights and by the pillar.
func _build_light_shafts() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(0.62, 0.78, 1.0, 0.016)
	mat.no_depth_test = false
	var cyan_mat := mat.duplicate() as StandardMaterial3D
	cyan_mat.albedo_color = Color(CYAN.r, CYAN.g, CYAN.b, 0.02)
	_add_shaft("ShaftLeft", Vector3(-5.0, 4.4, -6.0), 1.0, mat)
	_add_shaft("ShaftRight", Vector3(6.5, 4.4, -8.0), 1.0, mat)
	_add_shaft("ShaftPillar", Vector3(2.9, 4.4, -9.0), 0.7, cyan_mat)


func _add_shaft(label: String, at: Vector3, spread: float, mat: Material) -> void:
	var shaft := MeshInstance3D.new()
	shaft.name = label
	var cone := CylinderMesh.new()
	cone.top_radius = 0.15
	cone.bottom_radius = spread
	cone.height = 8.4
	cone.radial_segments = 16
	cone.cap_top = false
	cone.cap_bottom = false
	shaft.mesh = cone
	shaft.material_override = mat
	shaft.position = at
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shaft)


# --- Background plate (the painted hangar) with real 3D on top ---

const PLATE_PATH := "res://art/lobby/lobby_background.jpg"
## Where the glow sprites sit in front of the camera: behind the operator.
const PLATE_DEPTH := 30.0

var _plate_size := Vector2.ZERO
var _plate_rect: TextureRect
var _motes: CPUParticles2D
var _hall_motes: CPUParticles2D
## The plate drifts a few pixels against the camera sway (micro-parallax).
var _parallax := Vector2.ZERO
const PARALLAX_ZOOM := 1.015
## Size of the image the glow positions below were measured on.
const ART_SIZE := Vector2(1344.0, 756.0)
var _glows: Array[Dictionary] = []
var _tube_light: OmniLight3D
var _rim_light: OmniLight3D


## The painted hangar, drawn behind the 3D scene (Environment BG_CANVAS).
func _build_plate() -> bool:
	if not ResourceLoader.exists(PLATE_PATH):
		return false
	var texture := load(PLATE_PATH) as Texture2D
	if texture == null:
		return false
	_plate_size = texture.get_size()
	var layer := CanvasLayer.new()
	layer.name = "PlateLayer"
	layer.layer = -1
	var rect := TextureRect.new()
	rect.name = "Plate"
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	add_child(layer)
	_plate_rect = rect
	return true


## Screen position (in viewport units) of a point of the plate, given as 0..1
## image coordinates, and the plate's current screen scale.
func _plate_point(uv: Vector2) -> Array:
	var view := get_viewport().get_visible_rect().size
	var factor := maxf(view.x / _plate_size.x, view.y / _plate_size.y) * PARALLAX_ZOOM
	var drawn := _plate_size * factor
	return [(view - drawn) * 0.5 + _parallax + uv * drawn, factor]


## A round soft dot computed from the quad's UV: no texture and no material
## billboard flags, which drew as solid squares on Compatibility.
const DOT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 tint : source_color = vec4(1.0);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
			INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
			INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
			INV_VIEW_MATRIX[2] * length(MODEL_MATRIX[2].xyz),
			MODEL_MATRIX[3]);
}
void fragment() {
	float fade = clamp(1.0 - length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	fade *= fade;  // a soft halo, not a visible ball
	// Faded in the colour too: black adds nothing, whatever alpha does.
	ALBEDO = tint.rgb * fade;
	ALPHA = tint.a * fade;
}
"""


func _dot_material(tint: Color) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = DOT_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("tint", tint)
	return mat


func _build_plate_overlays() -> void:
	# Soft round glow texture shared by every sprite and the dust.
	# Glows placed over the lights painted in the image: (image coords in the
	# 1516 x 672 original, size in original px, colour, strength, pulse speed).
	# [centre, width, colour, strength, pulse speed, height / width]
	var spec := [
		[Vector2(876, 213), 120.0, CYAN, 0.05, 0.7, 1.5],  # the pillar's cube
		[Vector2(876, 368), 70.0, CYAN, 0.02, 0.7, 3.2],  # its neon column
		[Vector2(872, 495), 300.0, CYAN, 0.05, 0.7, 0.22],  # spill on the floor
		[Vector2(145, 128), 130.0, TUBE_WHITE, 0.16, 0.0, 0.4],
		[Vector2(418, 201), 90.0, TUBE_WHITE, 0.14, 0.0, 0.4],
		[Vector2(585, 244), 60.0, TUBE_WHITE, 0.12, 0.0, 0.5],
		[Vector2(145, 340), 110.0, TUBE_WHITE, 0.14, 0.0, 0.3],
		[Vector2(1200, 366), 80.0, TUBE_WHITE, 0.12, 0.0, 0.3],
	]
	var phase := 0.0
	for entry in spec:
		var sprite := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE
		sprite.mesh = quad
		var mat := _dot_material(Color(entry[2], entry[3]))
		sprite.material_override = mat
		sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sprite)
		_glows.append({
			"node": sprite, "mesh": quad, "mat": mat, "uv": entry[0] / ART_SIZE, "tall": float(entry[5]),
			"size": float(entry[1]) / ART_SIZE.x, "color": entry[2], "strength": entry[3],
			"pulse": entry[4], "phase": phase,
		})
		phase += 1.7

	# Real lights on the operator, matching the lights in the picture: a cold
	# overhead tube slightly in front, and the pillar's cyan from behind.
	_tube_light = _add_point_light("TubeKey", Vector3(-0.9, 2.3, 0.8), Color(0.92, 0.95, 1.0), 1.0, 6.0)
	_tube_light.shadow_enabled = true
	_rim_light = get_node_or_null("RimLight") as OmniLight3D
	_add_point_light("FloorBounce", Vector3(0.9, 0.15, 0.7), CYAN, 0.45, 3.0)

	# Dust motes in the pillar's light: drawn over the plate, behind the operator.
	var dot := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var edge := Vector2(x - 7.5, y - 7.5).length() / 7.5
			dot.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - edge, 0.0, 1.0)))
	var texture := ImageTexture.create_from_image(dot)
	_hall_motes = _make_motes("HallMotes", texture, 50, Color(0.82, 0.9, 1.0, 0.32))
	_motes = _make_motes("BeamMotes", texture, 14, Color(0.55, 0.88, 1.0, 0.29))


func _make_motes(label: String, texture: Texture2D, count: int, tint: Color) -> CPUParticles2D:
	var motes := CPUParticles2D.new()
	motes.name = label
	motes.texture = texture
	motes.amount = count
	motes.lifetime = 14.0
	motes.preprocess = 14.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.direction = Vector2(1.0, -0.35)
	motes.spread = 75.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 2.0
	motes.initial_velocity_max = 10.0
	motes.scale_amount_min = 0.3
	motes.scale_amount_max = 0.85
	motes.color = tint
	if label == "HallMotes":
		var front := CanvasLayer.new()
		front.name = "DustLayer"
		front.layer = 2  # above the operator and the HUD; takes no input
		add_child(front)
		front.add_child(motes)
	else:
		_plate_rect.get_parent().add_child(motes)
	return motes


## Keeps each glow on its painted light (the camera sways, the plate does not)
## and gives the lights a little life.
func _update_plate_overlays() -> void:
	if _glows.is_empty():
		return
	var view := get_viewport().get_visible_rect().size
	_parallax = Vector2(-_camera.position.x, _camera.position.y - CAM_POS.y) * view.x * 0.06 * (PARALLAX_ZOOM - 1.0) / CAM_SWAY
	_plate_rect.pivot_offset = view * 0.5
	_plate_rect.scale = Vector2.ONE * PARALLAX_ZOOM
	_plate_rect.position = _parallax
	if _motes != null:
		_motes.position = _plate_point(Vector2(876, 320) / ART_SIZE)[0]
		_motes.emission_rect_extents = view * Vector2(0.09, 0.28)
		_hall_motes.position = view * 0.5
		_hall_motes.emission_rect_extents = view * 0.5
	for glow in _glows:
		var point := _plate_point(glow["uv"])
		var screen: Vector2 = point[0]
		var factor: float = point[1]
		var world := _camera.project_position(screen, PLATE_DEPTH)
		var edge := _camera.project_position(screen + Vector2(float(glow["size"]) * _plate_size.x * factor, 0.0), PLATE_DEPTH)
		var node: MeshInstance3D = glow["node"]
		node.global_position = world
		(glow["mesh"] as QuadMesh).size = Vector2(1.0, float(glow["tall"])) * (edge - world).length()
		var life := 1.0
		if float(glow["pulse"]) > 0.0:
			life = 0.82 + 0.18 * sin(_time * float(glow["pulse"]) * 3.0 + float(glow["phase"]))
		else:
			# Tubes: steady, with a rare faint flicker.
			life = 1.0 - 0.18 * maxf(0.0, sin(_time * 0.9 + float(glow["phase"])) - 0.96) * 25.0
		(glow["mat"] as ShaderMaterial).set_shader_parameter("tint",
				Color(glow["color"], float(glow["strength"]) * life))
	if _rim_light != null:
		_rim_light.light_energy = 0.9 * (0.9 + 0.1 * sin(_time * 2.1))
	if _tube_light != null:
		_tube_light.light_energy = 1.0 * (0.95 + 0.05 * sin(_time * 7.0) * maxf(0.0, sin(_time * 0.9) - 0.9) * 10.0)


# --- Camera ---

func _build_camera() -> void:
	_camera.fov = CAM_FOV
	_camera.near = 0.05
	_camera.far = 80.0
	_camera.position = CAM_POS
	_camera.current = true
	add_child(_camera)
	_camera.look_at(CAM_TARGET, Vector3.UP)


# --- Helpers ---

## One StandardMaterial3D per distinct look, reused by every box.
func _material(color: Color, metallic: float, roughness: float,
		emission_color: Color = Color.BLACK, emission_power: float = 0.0) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f" % [color.to_html(), metallic, roughness, emission_color.to_html(), emission_power]
	if _materials.has(key):
		return _materials[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	if emission_power > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_color
		mat.emission_energy_multiplier = emission_power
	_materials[key] = mat
	return mat


func _add_box(label: String, at: Vector3, dimensions: Vector3, color: Color,
		metallic: float = 0.3, roughness: float = 0.6,
		emission_color: Color = Color.BLACK, emission_power: float = 0.0,
		casts_shadow: bool = true) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = at
	mesh_instance.material_override = _material(color, metallic, roughness, emission_color, emission_power)
	# The ceiling and girders must not shadow the key light from above.
	if emission_power > 0.0 or not casts_shadow:
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_instance)
	return mesh_instance


func _add_existing_prop(file_name: String, at: Vector3, yaw: float, scale_factor: float) -> void:
	var path := "res://art/environment/scifi/" + file_name
	if not ResourceLoader.exists(path):
		return
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var prop := packed.instantiate() as Node3D
	if prop == null:
		return
	prop.position = at
	prop.rotation.y = yaw
	prop.scale = Vector3.ONE * scale_factor
	add_child(prop)


func _process(delta: float) -> void:
	_time += delta
	# Nearly fixed camera: a faint sway only, so the operator stays framed.
	var sway := Vector3(sin(_time * 0.21) * CAM_SWAY, sin(_time * 0.17) * CAM_SWAY * 0.5, 0.0)
	_camera.position = CAM_POS + sway
	_camera.look_at(CAM_TARGET, Vector3.UP)
	_update_plate_overlays()
