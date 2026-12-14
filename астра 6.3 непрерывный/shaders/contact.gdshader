shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform float opacity=.68;
void fragment() {
	vec2 d=abs(UV*2.-1.);
	float fade=1.-smoothstep(.45,1.,length(d*d));
	ALBEDO=vec3(.005,.008,.017);
	ALPHA=opacity*fade;
}
