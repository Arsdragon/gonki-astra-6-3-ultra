shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 paint : source_color = vec4(1.);
uniform float rough = .3;
uniform float metal = .3;
uniform float coat = .6;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 local;
void vertex(){
	local=VERTEX;
}
void fragment(){
	// Amount of plastic deformation is baked into each surface at impact.
	float folded = COLOR.r;
	vec2 p = vec2(local.x+.731*local.z,local.y-.174*local.z+.206*local.x);
	vec2 chips = texture(grain,p*1.09).rg;
	float scrapes = texture(grain,p*vec2(.306,5.11)).r;
	float wear = folded*(.198+.196*chips.g+.68*chips.r)+1.315*(scrapes-.5)+.563*(chips.r-.5);
	float steel = smoothstep(.712,.846,wear) * smoothstep(.19,.57,folded);
	float primer = smoothstep(.578,.733,wear)*smoothstep(.13,.52,folded);
	vec3 raw=mix(vec3(.16,.176,.193),vec3(.67,.731,.764),chips.r);
	ALBEDO=mix(mix(paint.rgb,vec3(.048,.043,.044),primer),raw,steel);
	ROUGHNESS=mix(rough,.784,primer)-.367*steel;
	METALLIC=mix(metal,.726,steel);
	CLEARCOAT=coat*(1.-primer);
	CLEARCOAT_ROUGHNESS=.18;
}

