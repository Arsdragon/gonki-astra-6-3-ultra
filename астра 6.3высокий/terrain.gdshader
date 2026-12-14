shader_type spatial;
render_mode cull_disabled;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 q=floor(pos.xz*5.);
 float fleck=fract(52.982*fract(.06711*q.x+.00583*q.y));
 ALBEDO=COLOR.rgb*(.975+.05*fleck);
 ROUGHNESS=1.;
}
