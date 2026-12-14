shader_type spatial;
render_mode cull_disabled;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform float wet=0.;
varying vec3 p;
void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 w=p.xz;
	float f=texture(mineral,vec2(w.x*.013,w.y*.041)+vec2(TIME*.009,TIME*.01)).r;
	float g=texture(mineral,w*.021-vec2(TIME*.007,TIME*.006)).b;
	float r=texture(mineral,w*vec2(.09,.262)+TIME*vec2(.015,.039)).r;
	float s=f*.49+g*.36+r*.15;
	float fres=pow(1.-max(dot(NORMAL,VIEW),0.),3.);
	vec3 col=mix(vec3(.012,.099,.191),vec3(.013,.419,.441),s);
	ALBEDO=col+vec3(.099,.133,.154)*fres+vec3(.48,.54,.51)*smoothstep(.793,.859,s+r*.09);
	NORMAL=normalize(NORMAL+vec3(f-.5,0.,r-.5)*.135);
	ROUGHNESS=.27+.12*wet;
	METALLIC=.23;
}
