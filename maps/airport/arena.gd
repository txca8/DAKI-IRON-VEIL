extends Node3D
## Presentation half of Chateau Mirelle: builds instanced detail, hides baked lights.
@export var nav_region: NavigationRegion3D
@export var lightmap: LightmapGI
@export var probe_volumes: Array[AABB] = []
@export var instance_batches: Array = []
@export var fixed_geometry_visibility := false

## Frame-rate governor (phones and Web): the 3D scale falls a step when the
## frame rate drops and climbs back when there is headroom. Textures and
## settings are untouched, and the interface stays sharp.
## Phone look: exposure replaces the map's 1.42 and far small props are dropped.
const MOBILE_EXPOSURE := 1.0
const SMALL_PROP_REACH := 45.0
const GOV_MIN := 0.6
const GOV_STEP := 0.05
var _gov_max := 1.0
var _gov_clock := 0.0
var _gov_calm := 0.0


func _ready() -> void:
	# Mobile platforms and compatibility-class renderers have no occlusion
	# culling or decals, and every shadow pass is paid in full.
	var renderer := RenderingServer.get_current_rendering_method()
	var mobile := Platform.is_mobile() or Platform.is_web() or renderer in ["mobile", "gl_compatibility"]
	_gov_max = get_viewport().scaling_3d_scale
	set_process(mobile)
	for batch in instance_batches:
		var reach: float = batch[5]
		if mobile and reach > 26.0:
			reach = 26.0
		var transforms:PackedFloat32Array=batch[3]
		var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=batch[1]
		multi.instance_count=transforms.size()/12;multi.buffer=transforms
		var node:=MultiMeshInstance3D.new();node.name=batch[0];node.multimesh=multi
		node.material_override=batch[2];node.gi_mode=batch[4]
		# An optional 7th entry switches shadow casting off (grass, small clutter).
		if batch.size()>6:node.cast_shadow=batch[6]
		if mobile:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if reach>0 and not fixed_geometry_visibility:
			node.visibility_range_end=reach;node.visibility_range_end_margin=reach*.15
			node.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			# Shadows are SET: a range-culled batch would drop its shadows as the camera
			# moves away. A shadow-only twin, never culled, casts them at every distance.
			if node.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var caster:=MultiMeshInstance3D.new();caster.name=node.name+"_Shadow";caster.multimesh=multi
				caster.material_override=node.material_override;caster.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
				caster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				add_child(caster)
		add_child(node)
	if fixed_geometry_visibility:
		for geometry:GeometryInstance3D in find_children("*","GeometryInstance3D",true,false):
			geometry.visibility_range_begin=0.0;geometry.visibility_range_end=0.0
			geometry.visibility_range_begin_margin=0.0;geometry.visibility_range_end_margin=0.0
			geometry.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		for decal:Decal in find_children("*","Decal",true,false):decal.distance_fade_enabled=false
	for volume in probe_volumes:
		var probe:=ReflectionProbe.new()
		probe.position=volume.get_center();probe.size=volume.size
		probe.box_projection=true;probe.interior=true;probe.blend_distance=1.5
		probe.update_mode=ReflectionProbe.UPDATE_ONCE
		probe.ambient_mode=ReflectionProbe.AMBIENT_DISABLED
		add_child(probe)
	for env: WorldEnvironment in find_children("*", "WorldEnvironment", true, false):
		if env.environment == null:
			continue
		env.environment.ssao_enabled = not mobile
		env.environment.ssil_enabled = not mobile
		env.environment.volumetric_fog_enabled = not mobile
	if mobile:
		for decal: Decal in find_children("*", "Decal", true, false):
			decal.visible = false
		for sun: DirectionalLight3D in find_children("*", "DirectionalLight3D", true, false):
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun.directional_shadow_max_distance = minf(sun.directional_shadow_max_distance, 45.0)
		for env: WorldEnvironment in find_children("*", "WorldEnvironment", true, false):
			if env.environment != null:
				env.environment.glow_enabled = false
				# The Forward+ look relies on SSAO/SSIL and a 1.42 exposure; without
				# them it washes out, so the phone profile is a little darker.
				env.environment.ambient_light_energy = minf(env.environment.ambient_light_energy, 0.8)
			if env.camera_attributes is CameraAttributesPractical:
				(env.camera_attributes as CameraAttributesPractical).exposure_multiplier = MOBILE_EXPOSURE
		# Many small props: draw them nearer in and without shadows.
		for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			if mesh.mesh == null or mesh.mesh.get_aabb().get_longest_axis_size() > 2.5:
				continue
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mesh.visibility_range_end == 0.0 or mesh.visibility_range_end > SMALL_PROP_REACH:
				mesh.visibility_range_end = SMALL_PROP_REACH
	# Fixture lights are fully baked (direct, bounce and shadows) and reach
	# dynamic objects through the lightmap probes. Rendering them again at run
	# time only re-draws their shadow maps, which cost 5-7 ms of GPU per frame.
	for light in find_children("*","Light3D",true,false):
		if light.light_bake_mode==Light3D.BAKE_STATIC and not light is DirectionalLight3D:light.visible=false
	# Static shadows are SET: buildings, terrain and props take their sun shadows from
	# the bake (shadowmask overlaid everywhere, not only past the real-time distance), so
	# they never crawl, shimmer or hand over as the camera moves. Real-time sun shadows
	# are cast only by things that move: soldiers, weapons, debris and foliage.
	for gi in find_children("*","LightmapGI",true,false):
		(gi as LightmapGI).shadowmask_mode=LightmapGIData.SHADOWMASK_MODE_OVERLAY
	for node in find_children("*","GeometryInstance3D",true,false):
		var geometry:GeometryInstance3D=node
		if geometry.gi_mode==GeometryInstance3D.GI_MODE_STATIC:geometry.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	_gov_clock += delta
	if _gov_clock < 0.5:
		return
	_gov_clock = 0.0
	var refresh := DisplayServer.screen_get_refresh_rate()
	var target := clampf(refresh if refresh > 0.0 else 60.0, 30.0, 60.0)
	var fps := Engine.get_frames_per_second()
	var vp := get_viewport()
	if fps < target * 0.9:
		_gov_calm = 0.0
		vp.scaling_3d_scale = maxf(vp.scaling_3d_scale - GOV_STEP, GOV_MIN)
	elif fps > target * 0.97:
		_gov_calm += 0.5
		if _gov_calm >= 3.0:
			_gov_calm = 0.0
			vp.scaling_3d_scale = minf(vp.scaling_3d_scale + GOV_STEP, _gov_max)


func _exit_tree() -> void:
	if is_inside_tree():
		get_viewport().scaling_3d_scale = _gov_max
