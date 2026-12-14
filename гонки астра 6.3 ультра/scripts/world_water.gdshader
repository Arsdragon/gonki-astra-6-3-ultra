shader_type spatial;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float wet;
varying vec2 p;
void vertex(){
	p=VERTEX.xz;
}
void fragment(){
	vec2 q=p*vec2(0.0014,0.004);
	float t=TIME*0.026;
	vec2 waves=texture(grit,q+vec2(t*0.4,t)).rg+texture(grit,q.yx*0.5-vec2(t*0.3,t*0.4)).br-1.0;
	float sparkle=texture(grit,p*vec2(0.003,0.09)+t*0.9).r;
	float fresnel=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	NORMAL=normalize(NORMAL+vec3(waves.x,waves.y,0.0)*(0.15+wet*0.17));
	ALBEDO=mix(vec3(0.019,0.24,0.28),vec3(0.036,0.21,0.30),fresnel)+sparkle*sparkle*0.055;
	ROUGHNESS=0.17+wet*0.16;
	SPECULAR=0.57;
}
