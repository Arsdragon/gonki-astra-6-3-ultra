shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform vec3 sun_path = vec3(.44,.59,-.65);
uniform float day = 1.0;
uniform float twilight = 0.;
uniform float overcast = 0.19;
uniform float wind = 0.;
uniform float lightning = 0.;
uniform vec3 zenith = vec3(.038,.19,.465);
uniform vec3 horizon = vec3(.654,.802,.862);
uniform vec3 storm_color = vec3(.32,.42,.57);
float hash(vec2 p) {
	vec3 f=fract(vec3(p.xyx)*vec3(.154,.1459,.2169));
	f+=dot(f,f.yzx+34.754);
	return fract((f.x+f.y)*f.z);
}
void sky(){
	vec3 ray=EYEDIR;
	float h=max(0.0,ray.y);
	float vertical=pow(h,.47);
	float angle=max(dot(ray,sun_path),0.);
	float moon_angle=max(dot(ray,-sun_path),0.);
	vec3 base=mix(horizon,zenith,smoothstep(.015,1.,vertical+.08));
	vec3 sunset=mix(vec3(.956,.365,.137),vec3(.154,.108,.23),vertical);
	base=mix(base,sunset,twilight*(.27+.73*angle));
	base=mix(base,storm_color*(1.-vertical*.44),overcast*.715);
	vec3 night=mix(vec3(.032,.058,.109),vec3(.0017,.005,.024),vertical);
	vec3 result=mix(night,base,day);
	float halo=pow(angle,6.)*.169+pow(angle,51.)*.333+pow(angle,460.)*.912;
	vec3 sunlight=mix(vec3(1.,.956,.791),vec3(1.,.56,.228),twilight);
	result+=sunlight*(halo+smoothstep(.99979,.9999,angle)*4.8)*day*(1.-overcast*.956);
	if (h>0.0) {
		vec2 uv=ray.xz/(h+.141);
		float sh=texture(clouds,uv*.099+vec2(wind,.163)).r;
		float dh=texture(clouds,uv*.341-vec2(wind*.675,.392)).b;
		float thin=texture(clouds,uv*vec2(.048,.183)+vec2(.173,wind*.22)).r;
		float f=sh*.61+dh*.23+thin*.16;
		float amount=smoothstep(.657-overcast*.451,.786-overcast*.45,f);
		vec3 cumulus=mix(vec3(.647,.728,.786),vec3(1.18,1.136,1.062),smoothstep(.43,.687,dh+sh*.156));
		cumulus=mix(cumulus,vec3(1.,.542,.326)*(.56+dh),twilight*.838);
		cumulus=mix(cumulus,storm_color*(.398+.81*dh),overcast*.857);
		cumulus*=.037+.963*day;
		cumulus+=sunlight*day*pow(angle,6.)*(1.-overcast)*.164;
		float star=step(.9971,hash(floor(uv*183.0)))*smoothstep(.99,1.,1.-length(fract(uv*183.)-.5)*.025);
		float crater=smoothstep(.99962,.99977,moon_angle);
		vec3 moon=vec3(.652,.796,1.0)*(pow(moon_angle,111.)*.072+crater);
		result+=(moon+vec3(star)*.773)*(1.-day)*smoothstep(.01,.25,h);
		result=mix(result,cumulus,amount*smoothstep(.013,.141,h));
		result+=vec3(.422,.576,.843)*lightning;
	} else {
		result=mix(result,vec3(.073,.092,.11)*(.11+.89*day),smoothstep(0.,.51,-ray.y));
	}
	COLOR=result;
}
