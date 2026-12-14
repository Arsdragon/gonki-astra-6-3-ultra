shader_type spatial;
render_mode cull_disabled;
uniform float wet;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	if(n.z<0.)n=-n;
	NORMAL=n;
	float grain=fract(sin(dot(floor(pos.xz*3.),vec2(18.31,37.84)))*3472.123);
	ALBEDO=COLOR.rgb*(.92+.12*grain)*(1.-wet*.24);
	ROUGHNESS=.98-wet*.26;
}
