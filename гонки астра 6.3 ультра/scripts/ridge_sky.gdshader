shader_type sky;
uniform vec3 sunlight;
uniform vec3 zenith;
uniform vec3 horizon;
uniform vec3 cloud_tint;
uniform float cover;
uniform float day;
uniform float wind;
float hash(vec2 x) {
	vec3 p=fract(vec3(x.xyx)*vec3(.1031,.11369,.13787));
	p+=dot(p,p.yzx+19.19);
	return fract((p.x+p.y)*p.z);
}
float lattice(vec2 x) {
	vec2 p=floor(x);
	vec2 f=fract(x); f=f*f*(3.-2.*f);
	return mix(mix(hash(p),hash(p+vec2(1,0)),f.x),mix(hash(p+vec2(0,1)),hash(p+1.),f.x),f.y);
}
void sky() {
	vec3 dir=EYEDIR;
	float up=max(.0,dir.y);
	float facing=max(0.,dot(dir,sunlight));
	float moon=max(0.,dot(dir,-sunlight));
	vec3 c=mix(horizon,zenith,pow(smoothstep(-.025,.72,up),.43));
	if(dir.y<-.05){ c*=mix(.28,1.,smoothstep(-.8,-.05,dir.y)); }
	else {
		vec2 p=dir.xz*3.5/(up+.04)+vec2(wind,0);
		float n=.49*lattice(p)+.28*lattice(p*2.3)+.14*lattice(p*5.4)+.06*lattice(p*13.)+.03*lattice(p*30.);
		float a=smoothstep(.56-cover*.5,.79-cover*.49,n)*smoothstep(-.005,.16,up);
		vec3 light=vec3(1.,.8,.53)*day;
		c+=light*(pow(facing,8.)*.4+pow(facing,250.)*1.8+smoothstep(.99979,.99988,facing)*8.)*(1.-cover);
		c+=vec3(.7,.8,1.)*(1.-day)*(smoothstep(.9997,.9999,moon)*2.+.3*pow(moon,88.));
		c+=(1.-day)*smoothstep(.9985,1.,hash(floor(dir.xz/(up+.05)*450.)))*smoothstep(.0,.3,up);
		c=mix(c,cloud_tint*(1.21-.57*n+.27*pow(facing,8.)),a);
	}
	COLOR=c;
}
