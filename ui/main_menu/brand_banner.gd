class_name BrandBanner
extends Control
## The lobby's title card: a FIXED, extruded, glowing 3D title (it does not
## move) over a glowing, continuously animated backdrop: breathing teal glow,
## concentric rings, a sweeping band of light, faint scan lines and drifting
## sparks. The 3D part lives in its own transparent SubViewport, so it never
## touches the lobby's hangar scene.

const CYAN := Color("2EC5FF")
const CAMERA_DISTANCE := 2.6
const CAMERA_FOV := 24.0
## Share of the card's width the title may take.
const TITLE_WIDTH := 0.84

const BACKDROP_SHADER := """
shader_type canvas_item;
uniform float aspect = 2.0;
uniform vec4 dark : source_color = vec4(0.012, 0.035, 0.055, 1.0);
uniform vec4 glow : source_color = vec4(0.035, 0.16, 0.22, 1.0);
uniform vec4 line_color : source_color = vec4(0.30, 0.85, 1.0, 1.0);

void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(aspect, 1.0);
	float d = length(p);
	float breathe = 0.82 + 0.18 * sin(TIME * 1.2);
	vec3 col = mix(dark.rgb, glow.rgb * 1.5, smoothstep(1.0, 0.0, d) * breathe);
	// Concentric rings that breathe slowly.
	float rings = 0.0;
	for (int i = 0; i < 5; i++) {
		float r = 0.30 + 0.20 * float(i) + 0.012 * sin(TIME * 0.7 + float(i) * 1.3);
		rings += smoothstep(0.006, 0.0, abs(d - r)) * (0.55 / (1.0 + 0.6 * float(i)));
	}
	// A soft band of light sweeping across, slightly slanted.
	float x = fract(TIME * 0.16) * (aspect + 1.2) - 0.6 - aspect * 0.5;
	float band = exp(-pow((p.x - x + p.y * 0.35) * 5.0, 2.0));
	// Faint scan lines.
	float scan = 0.5 + 0.5 * sin(UV.y * 150.0 + TIME * 2.0);
	col += line_color.rgb * (rings * 0.42 + band * 0.30);
	col += vec3(0.10, 0.28, 0.36) * scan * 0.035;
	col *= 0.5 + 0.5 * smoothstep(1.25, 0.25, d);
	COLOR = vec4(col, 1.0);
}
"""

var _title: String
var _font: Font
var _backdrop := ColorRect.new()
var _container := SubViewportContainer.new()
var _viewport := SubViewport.new()
var _camera := Camera3D.new()
var _pivot := Node3D.new()
var _text_instance := MeshInstance3D.new()
var _text_mesh := TextMesh.new()
var _text_material := StandardMaterial3D.new()
var _sweep_light := OmniLight3D.new()
var _sparks: GPUParticles3D


func _init(title: String = "IONFALL", font: Font = null) -> void:
	_title = title
	_font = font
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	add_to_group("menu_3d")
	# Animated 2D backdrop.
	var shader := Shader.new()
	shader.code = BACKDROP_SHADER
	var backdrop_material := ShaderMaterial.new()
	backdrop_material.shader = shader
	_backdrop.material = backdrop_material
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_backdrop)

	# Transparent 3D layer for the title.
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.stretch = true
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	# Render at 2x and scale down: crisper letter edges at small card sizes.
	_viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	_viewport.scaling_3d_scale = 2.0
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.size = Vector2i(512, 256)
	_container.add_child(_viewport)
	_build_scene()
	resized.connect(_fit)
	_fit()


func _build_scene() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.62, 0.75)
	env.ambient_light_energy = 0.55
	env.glow_enabled = true
	env.glow_intensity = 0.75
	env.glow_bloom = 0.10
	env.glow_hdr_threshold = 0.9
	world.environment = env
	_viewport.add_child(world)

	_camera.fov = CAMERA_FOV
	_camera.near = 0.1
	_camera.far = 20.0
	_viewport.add_child(_camera)
	_camera.position = Vector3(0.0, 0.0, CAMERA_DISTANCE)
	_camera.look_at(Vector3.ZERO, Vector3.UP)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -22.0, 0.0)
	key.light_energy = 0.9
	key.light_color = Color(0.9, 0.97, 1.0)
	_viewport.add_child(key)
	# A cyan light that travels back and forth in front of the title.
	_sweep_light.position = Vector3(0.0, 0.3, 1.4)
	_sweep_light.light_color = CYAN
	_sweep_light.light_energy = 1.4
	_sweep_light.omni_range = 4.0
	_viewport.add_child(_sweep_light)

	# The title: metallic, extruded, with a cyan emissive edge.
	_text_mesh.text = _title
	_text_mesh.depth = 0.06
	_text_mesh.font_size = 220
	_text_mesh.pixel_size = 0.0016
	_text_mesh.line_spacing = 0.0
	_text_mesh.curve_step = 0.12
	_text_mesh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font != null:
		_text_mesh.font = _font
	_text_material.albedo_color = Color(0.86, 0.97, 1.0)
	_text_material.metallic = 0.25
	_text_material.roughness = 0.22
	_text_material.emission_enabled = true
	_text_material.emission = CYAN
	_text_material.emission_energy_multiplier = 0.9
	_text_mesh.material = _text_material
	_text_instance.mesh = _text_mesh
	_pivot.add_child(_text_instance)
	_viewport.add_child(_pivot)

	_add_sparks()


## Small cyan sparks drifting upwards around the title.
func _add_sparks() -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var round_texture := GradientTexture2D.new()
	round_texture.gradient = gradient
	round_texture.fill = GradientTexture2D.FILL_RADIAL
	round_texture.fill_from = Vector2(0.5, 0.5)
	round_texture.fill_to = Vector2(1.0, 0.5)
	round_texture.width = 64
	round_texture.height = 64
	var sparks := GPUParticles3D.new()
	sparks.amount = 40
	sparks.lifetime = 4.0
	sparks.preprocess = 4.0
	sparks.visibility_aabb = AABB(Vector3(-3, -2, -2), Vector3(6, 4, 4))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(1.5, 0.45, 0.3)
	process.direction = Vector3(0.0, 1.0, 0.0)
	process.spread = 25.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 0.08
	process.initial_velocity_max = 0.22
	process.scale_min = 0.5
	process.scale_max = 1.4
	sparks.process_material = process
	var quad := QuadMesh.new()
	quad.size = Vector2(0.045, 0.045)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = round_texture
	mat.albedo_color = Color(0.45, 0.9, 1.0, 0.9)
	quad.material = mat
	sparks.draw_pass_1 = quad
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.position = Vector3(0.0, -0.1, 0.1)
	_sparks = sparks
	_viewport.add_child(sparks)


## Scales the title to the card and keeps the mesh centred on the pivot.
func _fit() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var aspect := size.x / size.y
	(_backdrop.material as ShaderMaterial).set_shader_parameter("aspect", aspect)
	var view_height := 2.0 * tan(deg_to_rad(CAMERA_FOV) * 0.5) * CAMERA_DISTANCE
	var view_width := view_height * aspect
	var box := _text_mesh.get_aabb()
	if box.size.x <= 0.0:
		return
	var factor := minf(view_width * TITLE_WIDTH / box.size.x, view_height * 0.72 / maxf(box.size.y, 0.001))
	_pivot.scale = Vector3.ONE * factor
	_text_instance.position = -box.get_center()
	queue_redraw()


## Stops this card's own 3D (its SubViewport and sparks). Called before a
## match loads: the loading flow only switches off the root viewport's 3D, and
## a SubViewport that keeps drawing keeps queueing pipeline compiles on the
## worker pool, which is what the cold-cache deadlock needs (see
## docs/perf/cold-shader-cache.md).
func suspend_3d() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_viewport.disable_3d = true
	if _sparks != null:
		_sparks.emitting = false
		_sparks.visible = false
	set_process(false)


func _process(_delta: float) -> void:
	# The title is fixed on purpose. Only the backdrop (shader) and the sparks
	# move, and both animate on their own: nothing to update here.
	pass


func _draw() -> void:
	# Corner brackets, like the reference's glowing frame.
	var c := Color(CYAN, 0.75)
	var l := minf(size.x, size.y) * 0.16
	draw_polyline(PackedVector2Array([Vector2(1, l), Vector2(1, 1), Vector2(l, 1)]), c, 2.0)
	draw_polyline(PackedVector2Array([Vector2(size.x - l, size.y - 1), Vector2(size.x - 1, size.y - 1), Vector2(size.x - 1, size.y - l)]), c, 2.0)
