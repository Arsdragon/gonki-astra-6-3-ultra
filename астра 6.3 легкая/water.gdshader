shader_type spatial;
render_mode unshaded;
varying vec2 p;
uniform float daylight=1.;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 float a=sin(p.y*1.7+TIME*1.22+sin(p.x*.6))+sin(p.x*.4-p.y*2.2+TIME);
 float b=pow(1.-abs(VIEW.y),4.);
 ALBEDO=(mix(vec3(.018,.27,.29),vec3(.21,.52,.67),b)+.15*smoothstep(1.76,2.,a))*daylight;
}
