shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float reach=1.;
uniform float wet=0.;
uniform float breeze=0.;
varying vec3 tone;
void vertex() {
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float radius=distance(CAMERA_POSITION_WORLD.xz,origin.xz);
	vec2 seed=fract(origin.xz*.0371+origin.zx*.0487);
	float phase=seed.y*6.2831853;
	vec3 tint=vec3(.77+.296*seed.x,.81+.158*seed.y,.75+.223*(1.-seed.x));
	float prop=UV.x;
	float shade=1.;
	float h=VERTEX.y;
	if (prop>1.5) {
		float wave=sin(phase+breeze*1.637+world.x*.567+world.z*.184);
		float ripple=smoothstep(.07,3.1,h)*.107+.074*smoothstep(.1,1.,h);
		VERTEX.x+=wave*ripple;
		VERTEX.z+=sin(wave*1.86+breeze)*ripple*.37;
		NORMAL=mix(NORMAL,vec3(.0,1.,.0),.391);
		shade=mix(.66,1.074,smoothstep(.025,1.2,h));
	}
	if (UV.y>2.) {
		float limit=(UV.y-2.)*reach;
		float fade=1.-smoothstep(.77*limit,limit,radius+phase*1.53);
		if(limit<160.)VERTEX.y=VERTEX.y*fade-(1.-fade)*.264;
		else VERTEX*=fade;
	}
	shade*=mix(.673,1.,smoothstep(-.01,2.87,h));
	tone=COLOR.rgb*tint*shade;
}
void fragment() {
	vec3 color=tone*(1.-wet*.255);
	if(OUTPUT_IS_SRGB)color=pow(max(color,vec3(.00001)),vec3(.49));
	ALBEDO=color;
	ROUGHNESS=.986-.23*wet;
}

