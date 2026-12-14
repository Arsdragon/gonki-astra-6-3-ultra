shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
uniform sampler2D clouds: repeat_enable,filter_linear;
uniform bool flame=false;
uniform float day=1.;
uniform float clock=0.;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	vec2 uv1=UV*.182+vec2(clock*.015,clock*.028);
	vec2 uv2=UV*.254+vec2(-clock*.02,clock*.012);
	if(flame){
		uv1.y+=clock*.38;
		uv2.y+=clock*.204;
	}
	vec3 a=texture(clouds,uv1).rgb;
	vec3 b=texture(clouds,uv2).rgb;
	float noise=(a.b*.439+a.r*.215+b.r*.146+b.b*.174+b.g*.026);
	if(flame){
		r=length(vec2(p.x*(1.224-.318*p.y)+.26*(b.b-.5),p.y));
		float shape=(1.-smoothstep(.322,.841,r+(.49-noise)*1.242))*(1.-smoothstep(.877,1.,abs(p.y)));
		float core=clamp(1.-r*1.249+(noise-.54)*1.733,0.,1.);
		vec3 fire=mix(vec3(1.,.036,.002),vec3(1.,.488,.017),core);
		fire=mix(fire,vec3(1.,.911,.476),smoothstep(.58,.98,core));
		ALBEDO=fire*1.86;
		EMISSION=fire*(.816+1.66*core);
		ALPHA=shape*COLOR.a;
	}else{
		float softness=1.-smoothstep(.131,.858,r+(.52-noise)*.848);
		ALBEDO=COLOR.rgb*(.688+.44*noise)*(.416+.584*day);
		ALPHA=clamp(softness*COLOR.a*(.414+noise*.904),0.,1.);
	}
}

