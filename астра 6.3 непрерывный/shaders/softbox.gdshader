shader_type sky;
void sky() {
	vec3 ray=EYEDIR;
	vec3 color=mix(vec3(.027,.044,.074),vec3(.266,.354,.434),smoothstep(-.4,.6,ray.y));
	float theta=atan(ray.x,ray.z);
	float area=pow(abs(sin(theta*3.0)),14.0);
	float upper=smoothstep(.21,.255,ray.y)*(1.-smoothstep(.54,.576,ray.y));
	float strip=smoothstep(.012,.021,ray.y)*(1.-smoothstep(.068,.082,ray.y));
	vec2 uv=ray.xz/max(.02,ray.y);
	float roof=1.-smoothstep(.024,.041,abs(length(uv)-.625));
	color+=vec3(1.,.94,.91)*area*upper*3.45;
	color+=vec3(.78,.944,1.)*(strip*.925+(1.-smoothstep(.025,.039,abs(ray.x+.36)))*upper*1.5+roof*2.72);
	COLOR=color;
}

