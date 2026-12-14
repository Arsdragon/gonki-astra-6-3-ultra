shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D mineral : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float wet = 0.0;
uniform float precipitation = 0.0;
varying vec3 world;
varying vec4 pinfo;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	pinfo=COLOR;
}
float stripe(float x,float c,float w,float blur){
	return 1.-smoothstep(w-blur,w+blur,abs(x-c));
}
void fragment(){
	vec2 p=world.xz;
	float x=abs(UV.x);
	float y=UV.y;
	float width=UV2.x;
	float surface=UV2.y;
	float highway=step(8.,width);
	float stone=step(1.5,surface);
	vec3 broad=texture(mineral,p*.0143).rgb;
	vec3 grit=texture(mineral,p*.165).rgb;
	vec3 tar=texture(mineral,p*.817).rgb;
	float d=distance(CAMERA_POSITION_WORLD,world);
	float variance=broad.b*.246+grit.b*.215+grit.g*.163+tar.g*.257+tar.r*.119;
	float detail=(variance-.5)*.154+(tar.g-.5)*.094;
	vec3 asphalt=vec3(.105,.115,.131)+vec3(detail);
	float concrete=1.-step(.4,abs(surface-1.));
	asphalt=mix(asphalt,vec3(.174,.172,.15)+detail*1.37,concrete);
	float lane=mix(min(width*.435,2.4),2.21,highway);
	float mirror_x=mix(x,abs(x-4.125)*(-1.)+4.125,highway);
	float track=exp(-pow(abs(abs(mirror_x-lane)-.796)*2.3,2.));
	asphalt*=1.035-.201*track;
	float join=1.-smoothstep(.018,.066,abs(mod(y+grit.b*.027+5.,10.)-5.));
	asphalt*=1.-join*(.065+concrete*.22);
	float stain=1.-smoothstep(.009,.032,abs(grit.r-.397)*4.);
	asphalt*=1.-stain*.17*(1.-smoothstep(9.,72.,d));
	vec3 unpaved=mix(vec3(.277,.141,.065),vec3(.244,.209,.165),step(2.5,surface));
	unpaved*=.68+.77*variance-.18*track;
	vec3 road=mix(asphalt,unpaved,stone);
	float blur=clamp(fwidth(x)*.54,.008,.143);
	float shoulder=width-mix(.845,1.213,highway);
	float rim=smoothstep(width-.52,width+.013,x+grit.r*.21);
	road=mix(road,mix(vec3(.214,.154,.097),vec3(.288,.263,.217),variance),rim*.92);
	float active=smoothstep(.12,.581,pinfo.r);
	float colorFade=1.-smoothstep(105.,480.,d);
	float broken=smoothstep(.0,.141,mod(y,12.))*(1.-smoothstep(4.71,4.85,mod(y,12.)));
	float edge=stripe(x,shoulder,.082,blur);
	float centre=mix(stripe(x,0.,.078,blur)*broken,stripe(x,.173,.068,blur),max(highway,smoothstep(.42,.63,pinfo.g)));
	float lanes=highway*stripe(x,4.19,.078,blur)*broken;
	float wear=clamp(.785+grit.b*.29-(.472-tar.g)*.83,.32,1.);
	road=mix(road,vec3(.762,.761,.694),max(edge,lanes)*wear*active*colorFade*(1.-stone));
	road=mix(road,vec3(.907,.61,.124),centre*active*wear*colorFade*(1.-stone));
	float puddles=smoothstep(.252,.53,broad.r*.317+grit.r*.31+broad.b*.373);
	float alpine=smoothstep(138.,198.,world.y)*smoothstep(220.,540.,-world.z)*(1.-smoothstep(90.,324.,world.x));
	float snow=precipitation*alpine*(1.-pinfo.b);
	// Snow sticks to the shoulder and collects between the tyre tracks.
	float verge=smoothstep(shoulder-.47,shoulder+.37,x+(grit.b-.52)*.86);
	float slush=snow*clamp(.075+.595*verge+.41*(1.-track)*smoothstep(.242,.624,variance),0.,1.);
	road=mix(road,vec3(.713,.814,.904)*(.825+grit.b*.24),slush);
	float damp=wet*mix(.37,1.,puddles)*(1.-slush);
	ALBEDO=road*(1.-.393*damp)*(1.-.52*pinfo.b);
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(ALBEDO,vec3(.002)),vec3(.79));}
	ROUGHNESS=mix(.812+.168*grit.r,.242+.075*grit.r,damp);
	SPECULAR=.168+damp*.51;
	METALLIC=.055+damp*.133;
}
