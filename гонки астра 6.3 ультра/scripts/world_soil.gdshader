shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float wet;
varying vec3 wp;
varying vec3 world_normal;
void vertex(){
	wp = VERTEX;
	world_normal = NORMAL;
}
void fragment(){
	vec2 p=wp.xz;
	vec3 near_grain = texture(grit,(p+wp.yy*0.53)*0.067).rgb;
	vec3 patch = texture(grit,p*0.0013).rgb;
	vec3 macro = texture(grit,p*0.000105).rgb;
	float n=dot(near_grain,vec3(0.45,0.27,0.28));
	float steep=1.0-world_normal.y;
	float north=smoothstep(490.0,805.0,-p.y+macro.b*83.0);
	float desert=smoothstep(476.0,822.0,p.y+60.0*macro.r)*(1.0-smoothstep(66.0,412.0,p.x));
	float coast=smoothstep(954.0,1480.0,p.x+macro.g*50.0);
	float rock=smoothstep(0.06,0.39,steep+0.1*patch.g);
	float snow=smoothstep(212.0,310.0,wp.y+20.0*patch.g-74.0*steep+25.0*macro.r);
	float beach=smoothstep(11.0,1.7,wp.y+patch.b*1.5)*coast;
	vec3 meadow=mix(vec3(0.088,0.195,0.056),vec3(0.47,0.417,0.106),smoothstep(0.3,0.82,macro.r*0.69+patch.r*0.31));
	vec2 rows=vec2(p.x+p.y*0.24,p.y-p.x*0.24);
	float crop=smoothstep(0.63,0.72,texture(grit,floor(rows*0.009)*0.0078125+0.00390625).b)*(1.0-rock);
	float furrows=0.92+0.08*cos(rows.x*2.1);
	meadow=mix(meadow,vec3(0.472,0.329,0.08)*furrows,crop*0.7);
	vec3 limestone=vec3(0.262,0.258,0.233);
	vec3 clay=mix(vec3(0.525,0.30,0.143),vec3(0.83,0.518,0.229),patch.g*0.54+macro.g*0.46);
	float strata=0.9+0.1*sin(wp.y*0.77+patch.r*0.38);
	vec3 col=mix(meadow,vec3(0.127,0.168,0.133),north);
	col=mix(col,limestone,rock);
	col=mix(col,mix(clay,vec3(0.40,0.16,0.078)*strata,rock),desert);
	col=mix(col,vec3(0.72,0.61,0.358),beach);
	col=mix(col,vec3(0.80,0.89,0.93),snow);
	float edge=smoothstep(0.0,0.074,COLOR.r);
	col=mix(mix(vec3(0.216,0.172,0.117),clay,desert),col,0.28+0.72*edge);
	col*=0.62+0.35*(n-0.5)+0.39*patch.b+0.37*macro.b;
	ALBEDO=col*(1.0-wet*0.25);
	ROUGHNESS=0.96-wet*0.32;
}
