shader_type spatial;
render_mode cull_disabled;
uniform bool dirt=false;
uniform float wet=0.;
varying vec3 pos;
void vertex(){pos=VERTEX;}
float band(float x,float width){float a=min(.25,fwidth(x))*.55;return 1.-smoothstep(width-a,width+a,abs(x));}
void fragment(){
 float x=abs(UV.x);
 vec2 q=floor(pos.xz*20.);
 float noise=fract(52.982*fract(.06711*q.x+.00583*q.y));
 float v=UV.y;
 vec3 base=dirt?vec3(.69,.48,.327):vec3(.258,.27,.312);
 base*=.975+.05*noise+.033*sin(pos.z*.68+sin(pos.x*.6))-.066*band(abs(x-.5)-.15,.055);
 float edge=smoothstep(.982,1.008,x);
 base=mix(base,vec3(.69,.605,.5)*(.8+.33*noise),edge);
 float border=band(x-.927,.014);
 float line=band(x,.015)*smoothstep(0.,.18,mod(v,12.))*(1.-smoothstep(4.1,4.25,mod(v,12.)));
 if(!dirt){
 base=mix(base,vec3(1.,.93,.81),border*COLOR.r);
 base=mix(base,vec3(1.,.785,.345),line*COLOR.r);
 }
 ALBEDO=base*(1.-wet*.24);
 ROUGHNESS=.88-wet*.65; SPECULAR=.22+wet*.47;
}
