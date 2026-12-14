shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap;
uniform sampler2D lots: filter_linear, repeat_disable, hint_default_black;
uniform float wet = 0.0;
uniform float precipitation = 0.0;
uniform float far_land = 0.0;
varying vec3 place;
varying vec4 biomes;
varying float steep;
void vertex() {
	place = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec2 p=place.xz;
	float alpine=smoothstep(0.,805.,-p.y+170.-.18*p.x)*smoothstep(0.,801.,366.-p.x);
	float arid=smoothstep(0.,538.,p.y-195.-.124*p.x)*smoothstep(0.,642.,135.-p.x);
	float coast=smoothstep(848.,1472.,p.x);
	float ice=smoothstep(186.,269.,place.y)*alpine;
	biomes=vec4(alpine,arid,coast,ice);
	steep=1.-clamp(NORMAL.y,0.,1.);
}
void fragment() {
	vec2 p=place.xz+vec2(.21,.46)*place.y;
	float d=distance(CAMERA_POSITION_WORLD,place);
	vec3 a=texture(mineral,p*.0048).rgb;
	vec3 b=texture(mineral,p*.037).rgb;
	float small=texture(mineral,p*.281).g;
	float m=a.r*.46+a.b*.288+b.b*.252;
	float rough=small*.13+b.r*.3+a.b*.57;
	float pasture=clamp(m*1.7-.33,0.,1.);
	vec3 grass=mix(vec3(.055,.152,.039),vec3(.43,.518,.134),pasture);
	float fields=smoothstep(.485,.54,texture(mineral,floor(place.xz*vec2(.007,.014))*.068).r);
	float rows=smoothstep(.5,.81,sin(place.x*.81+place.z*.237)*.5+.5);
	grass=mix(grass,mix(vec3(.476,.311,.049),vec3(.665,.551,.133),m+rows*.12),fields*.72*(1.-smoothstep(.017,.081,steep)));
	vec3 land=mix(grass,mix(vec3(.021,.075,.034),vec3(.186,.304,.124),m),biomes.x);
	land=mix(land,mix(vec3(.364,.14,.049),vec3(.757,.426,.153),m),biomes.y);
	land=mix(land,mix(vec3(.117,.237,.04),vec3(.63,.521,.169),m),biomes.z*.85);
	float escarp=smoothstep(.131,.39,steep+(m-.5)*.42);
	float line=sin(place.y*1.652+a.b*3.)*.12+sin(place.y*.534+b.r)*.17;
	vec3 rock=mix(vec3(.107,.106,.115),vec3(.395,.397,.372),rough+line*.38);
	rock=mix(rock,mix(vec3(.22,.06,.028),vec3(.68,.245,.073),rough+line),biomes.y);
	land=mix(land,rock,escarp);
	float snow=smoothstep(.32,.75,biomes.w+(a.r-.52)*.83-steep*.86);
	float powder=precipitation*biomes.x*smoothstep(138.,198.,place.y);
	snow=max(snow,powder*smoothstep(.06,.47,.49+.35*(b.b-.5)+.43*(a.r-.5)-steep));
	land=mix(land,vec3(.761,.846,.922)*(.96+.086*b.b),snow);
	float sand=1.-smoothstep(1.5,6.1,place.y+(m-.5)*4.3);
	land=mix(land,vec3(.736,.539,.291)*(.67+.61*m),sand);
	land*=.79+.179*b.g+.18*b.b+.105*small;
	vec3 lot=texture(lots,(place.xz+vec2(2001.25))/4002.5).rgb;
	if(max(lot.r,max(lot.g,lot.b))>.001) {
		float grime=small*.41+b.b*.32+a.g*.27;
		vec3 stone=mix(vec3(.128,.104,.077),vec3(.487,.41,.321),grime);
		land=mix(land,stone,smoothstep(.081,.819,lot.b+.198*(small-.5)));
		land=mix(land,vec3(.291,.131,.051)*(.51+grime),smoothstep(.079,.79,lot.g+.137*(small-.5)));
		land=mix(land,vec3(.192,.204,.201)*(.59+.73*grime),smoothstep(.224,.65,lot.r+.08*(small-.5)));
	}
	ALBEDO=land*(1.-.268*wet);
	ROUGHNESS=mix(.949,.57,wet);
	SPECULAR=.12+.087*wet;
}
