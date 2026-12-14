shader_type spatial;
render_mode cull_disabled,depth_draw_never,diffuse_lambert;
uniform sampler2D grain: repeat_enable,filter_linear;
uniform float clock;
varying float life;
void vertex(){
	life=1.-smoothstep(12.,17.,clock-INSTANCE_CUSTOM.x);
}
void fragment(){
	float lateral=abs(UV.x-.5)*2.;
	float streak=mix(.734,1.,smoothstep(.043,.19,abs(fract(UV.x*4.6+.271)-.5)));
	float detail=texture(grain,UV*vec2(.069,.167)).g;
	float fade=1.-smoothstep(58.,134.,length(VERTEX));
	float gradient=1.-smoothstep(.756,1.,lateral+.18*(detail-.5));
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.86;
	ALPHA=life*COLOR.a*gradient*streak*fade*(.76+.413*detail);
}

