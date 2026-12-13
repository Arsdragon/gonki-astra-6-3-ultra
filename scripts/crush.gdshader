shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/crush.gdshaderinc"
uniform vec4 tint : source_color;
uniform vec3 glow;
uniform float metal;
uniform float rough;
uniform float coat;
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 plane = vec2(panel.x+panel.z*0.78,panel.y+panel.x*0.23+panel.z*0.075);
	float scratch = noise21(floor(plane*vec2(8.0,118.0)));
	float pit = noise21(floor(plane*vec2(72.0,81.0)));
	float raw = smoothstep(0.053,0.62,wear-0.18*wreck);
	float scuff = raw*smoothstep(0.67,0.92,scratch*0.76+pit*0.24);
	float soot = min(0.89,raw*(0.46+0.21*pit)+wreck*(0.27+0.13*smoothstep(.32,.94,panel.y)));
	ALBEDO = mix(tint.rgb,vec3(0.022,0.023,0.026),soot);
	ALBEDO = mix(ALBEDO,vec3(0.32,0.33,0.34)*(.33+pit),scuff);
	METALLIC = mix(metal,0.86,scuff);
	ROUGHNESS = mix(rough,0.89,soot);
	CLEARCOAT = coat*(1.0-soot);
	CLEARCOAT_ROUGHNESS = 0.16;
	EMISSION = glow*(1.0-wreck);
}
