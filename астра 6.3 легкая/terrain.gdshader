shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
varying vec3 wp;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform bool road;
uniform float wet=0.;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=wp.xz;
 float fine=texture(grain,uv*.19).r;
 float patch=texture(grain,uv*.006).r;
 vec3 tint=COLOR.rgb;
 if(road){
  float lane=abs(UV.x);
  float tyre=1.-smoothstep(.08,.46,abs(abs(lane-2.55)-.84));
  float dark=1.-smoothstep(.23,.49,tint.r);
  tint*=mix(1.,.76+fine*.41+patch*.12-.16*tyre,dark);
  tint*=1.-wet*.26;
 }else{
  float n=texture(grain,uv*.019).r;
  tint*=.74+.36*patch+.11*fine+.1*n;
  tint=mix(tint,tint*vec3(.62,.82,.54),smoothstep(.47,.65,patch*.63+n*.37)*.75);
 }
 ALBEDO=tint;
 ROUGHNESS=road? .81-wet*.56 : .97;
}
