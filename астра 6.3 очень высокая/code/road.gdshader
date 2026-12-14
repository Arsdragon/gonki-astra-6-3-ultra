shader_type spatial;
render_mode cull_disabled;
uniform float wet=0.;
uniform float night=0.;
float noise2(vec2 p){
	vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
void fragment(){
	float u=UV.x;
	float w=abs(u);
	float s=UV.y;
	float road=UV2.x;
	float edge=UV2.y;
	float grain=noise2(floor(UV*78.));
	float patch=noise2(floor(UV*vec2(19.,.25)));
	float line=1.-smoothstep(.064,.092,abs(w-edge+.24));
	vec3 base=mix(vec3(.065,.078,.10),vec3(.24,.236,.23),step(.6,road));
	if(road>1.5) base=road>2.5?vec3(.32,.278,.24):vec3(.44,.212,.08);
	float tracks=abs(abs(w-edge*.46)-.86);
	base*=.93+.10*patch+.18*grain-.12*(1.-smoothstep(.12,.58,tracks));
	base*=mix(1.,.94+.035*sin(u*27.4),smoothstep(.02,.09,w));
	float center=(1.-smoothstep(.061,.096,w))*step(mod(s,10.),5.7);
	if(road<1.5){
		base=mix(base,vec3(.9,.9,.8),line*COLOR.r);
		base=mix(base,vec3(1.,.72,.26),center*COLOR.r);
	}
	if(w>edge)base=mix(base,vec3(.35,.30,.254)*(.65+grain*.5),COLOR.r);
	ALBEDO=base*(1.-wet*.32);
	ROUGHNESS=.84-wet*(.48+patch*.15);
	SPECULAR=.3+.44*wet;
}
