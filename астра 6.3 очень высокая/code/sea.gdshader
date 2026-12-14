shader_type spatial;
varying vec2 at;
void vertex(){at=VERTEX.xz;}
void fragment(){
	float d=sin(at.x*1.3+at.y*.9+TIME)*cos(at.y*.57+at.x*.32-TIME*.7);
	float s=sin(at.y*3.2+sin(at.x*4.1+TIME)+TIME*1.8);
	NORMAL=normalize(NORMAL+vec3(.07*s,.08*d,0.));
	ALBEDO=mix(vec3(.009,.186,.28),vec3(.018,.55,.5),.5+.42*cos(at.x*.008+at.y*.003))+vec3(.23)*smoothstep(1.55,2.,s+d);
	ROUGHNESS=.18;
}
