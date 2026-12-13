// The whole shell uses common coordinates from the GLB, including trim and
// decals. Each hit concentrates around a contact point on one of five faces.
uniform vec4 dents[5];
uniform vec4 inward[5];
uniform int hit_count;
uniform vec3 dimensions;
uniform float wreck;
uniform float damage;
varying float wear;
varying vec3 panel;

vec4 fold(vec3 p) {
	vec3 offset = vec3(0.0);
	float strain = 0.0;
	// Runtime count avoids compiling fifteen fully expanded dent functions
	// for the three samples of the tangent plane. Only damaged faces are sent.
	for (int i=0; i<hit_count; i++) {
		float q = dents[i].w;
		vec3 axis = inward[i].xyz;
		float endcap = abs(axis.z);
		vec3 delta = p-dents[i].xyz;
		float depth = dot(delta,axis);
		vec3 run = delta-axis*depth;
		float rib = dot(run,vec3(4.1,2.6,3.8));
		run.y *= 1.32;
		float r = length(run);
		float breadth = (0.92-0.14*endcap) + 1.02*q;
		float reach = (0.42+0.31*endcap) + (0.52+0.42*endcap)*q;
		float amount = (1.0-smoothstep(0.03,breadth,r)) *
			(1.0-smoothstep(-0.13,reach,depth));
		float c = amount*inward[i].w;
		strain += c;
		float buckle = sin(depth*14.0+rib)*0.76+sin(depth*27.0-rib*2.08)*0.24;
		offset += c*axis*((0.44+0.35*endcap) + 0.12*buckle);
		offset.y += (1.0+axis.y)*c*(0.09 + buckle*0.22 + 0.065*sin(rib*2.0));
		offset.xz += c*axis.zx*(0.075*sin(17.0*p.y+rib));
		offset.x -= axis.y*c*0.095*sin(8.0*p.z);
	}
	float roof = smoothstep(dimensions.y*0.46,dimensions.y,p.y);
	float edge = smoothstep(dimensions.z*0.19,dimensions.z*0.52,abs(p.z));
	// A buckled roof has one broad hinge and a few shallow creases.
	float hinge = 1.0-smoothstep(0.02,0.75,abs(p.z-.23*p.x+.14));
	float twist = sin(p.z*3.9+p.x*2.7)+sin(p.z*13.6-p.y*8.2)*0.28;
	float crush = wreck*(1.0-0.65*min(strain,1.0));
	offset += crush*vec3((0.048*twist+0.07*hinge)*roof, -dimensions.y*roof*(0.184+0.14*hinge+0.042*twist)
		+edge*(0.088*twist+0.12), -edge*p.z*0.103);
	offset.y = max(offset.y,0.08-p.y);
	return vec4(p+offset,min(1.0,strain+0.26*wreck));
}
void vertex() {
	panel = VERTEX;
	vec4 warped = fold(panel);
	// Transform the local tangent plane through the same field as its position.
	vec3 t = normalize(cross(NORMAL,abs(NORMAL.x)<0.85 ? vec3(1,0,0) : vec3(0,1,0)));
	vec3 b = cross(NORMAL,t);
	vec3 a1 = fold(panel+t*0.005).xyz-warped.xyz;
	vec3 a2 = fold(panel+b*0.005).xyz-warped.xyz;
	NORMAL = normalize(cross(a1,a2)+0.0000001*NORMAL);
	VERTEX = warped.xyz;
	wear = warped.w;
}
float noise21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
