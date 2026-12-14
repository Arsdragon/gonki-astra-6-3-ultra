shader_type sky;
uniform vec3 sun=vec3(-.31,.4,-.77);
uniform float day=1.;
uniform float overcast=0.;
uniform float dusk=0.;
float hash(vec2 p){return fract(sin(dot(p,vec2(32.721,84.34)))*5334.413);}
float noise(vec2 p){
 vec2 f=fract(p);f=f*f*(3.-2.*f);vec2 q=floor(p);
 return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1)),f.x),f.y);
}
void sky(){
 vec3 d=EYEDIR;
 float t=max(d.y,0.);
 vec3 horizon=mix(vec3(.99,.91,.737),vec3(1,.57,.35),dusk);
 vec3 noon=mix(horizon,vec3(.035,.429,.841),1.-exp(-4.2*t));
 vec3 color=mix(vec3(.026,.06,.15)+.06*(1.-t),noon,day);
 float a=distance(d,sun);
 color+=vec3(1.,.67,.32)*(.22*exp(-3.3*a)+.53*exp(-10.*a)+1.-smoothstep(.033,.036,a));
 vec2 p=d.xz/(.09+t)*vec2(1.1,2.6);
 float clouds=noise(p)*.59+noise(p*2.3)*.245+noise(p*5.)*.124+noise(p*12.)*.064;
 color=mix(color,mix(vec3(.91,.88,.88),vec3(1,.99,.901),smoothstep(.55,.66,clouds))*(.15+.85*day),smoothstep(.55,.63,clouds)*smoothstep(.02,.18,t)*.91);
 color=mix(color,vec3(.57,.638,.704)*(.2+.8*day)*(1.24-t*.55+clouds*.33),overcast);
 COLOR=color;
}
