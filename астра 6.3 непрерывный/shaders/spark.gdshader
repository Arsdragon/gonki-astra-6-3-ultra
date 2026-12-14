shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
void fragment(){
	vec2 p=abs(UV-.5)*2.;
	float f=(1.-smoothstep(.2,1.,length(p)))*(1.239-.84*UV.y);
	ALBEDO=mix(COLOR.rgb,vec3(1.,.882,.414),.628*f)*1.55;
	EMISSION=COLOR.rgb*1.7;
	ALPHA=f*COLOR.a;
}

