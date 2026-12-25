shader_type spatial;
// Meshy characters (MeshyRig): shared PBR lighting across all quality tiers.
// High/Medium use PBR maps; Low uses one albedo map and scalar roughness/metallic.
// glow = spawn-protection shimmer, flash = hit flash.
#include "res://presentation/characters/meshy_team.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap_anisotropic;  // glTF: G roughness, B metallic
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec3 team_color : source_color = vec3(0.31, 0.89, 1.0);
uniform float plate_tint = 0.6;  // how strongly light plates take the colour
uniform float rim = 0.35;
uniform float floor_light = 0.04;
uniform float glow = 0.0;
uniform float flash = 0.0;
uniform bool use_pbr_maps = true;
uniform float fallback_roughness = 0.72;
uniform float fallback_metallic = 0.35;

void fragment() {
	float strip;
	ALBEDO = team_albedo(texture(albedo_tex, UV).rgb, team_color, plate_tint, strip);
	if (use_pbr_maps) {
		vec4 mr = texture(mr_tex, UV);
		ROUGHNESS = mr.g;
		METALLIC = mr.b;
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	} else {
		ROUGHNESS = fallback_roughness;
		METALLIC = fallback_metallic;
	}
	EMISSION = team_color * strip * (1.6 + glow * 2.0) + team_color * glow * 0.25 + vec3(flash * 1.5)
			+ rim_and_floor(ALBEDO, NORMAL, VIEW, team_color, rim, floor_light);
}
