shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Shared opaque coachwork. Vertex colours hold the sRGB swatch, UV the PBR
// settings, and UV2 the paint/light slot. Windows and gauges stay separate.
uniform vec4 paint:source_color = vec4(1.);
uniform vec3 finish = vec3(.21,.32,.625);
uniform vec3 lamps = vec3(1.,1.,0.);
void fragment() {
	vec3 col=COLOR.rgb;
	if(!OUTPUT_IS_SRGB) {
		col=mix(col/12.92,pow((col+.055)/1.055,vec3(2.4)),step(vec3(.04045),col));
	}
	float skin=step(.5,UV2.x);
	ALBEDO=mix(col,paint.rgb,skin);
	ROUGHNESS=mix(UV.x,finish.x,skin);
	METALLIC=mix(UV.y,finish.y,skin);
	CLEARCOAT=finish.z*skin;
	CLEARCOAT_ROUGHNESS=.18;
	float type=UV2.y;
	float glow=type<-.5?(type< -2.5? lamps.z:(type< -1.5? lamps.y:lamps.x)):max(type,0.);
	EMISSION=col*glow;
}
