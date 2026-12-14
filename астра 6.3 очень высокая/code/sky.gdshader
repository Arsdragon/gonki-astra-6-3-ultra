shader_type sky;
uniform vec3 zenith=vec3(.04,.38,.82);
uniform vec3 skyline=vec3(.86,.88,.98);
uniform vec3 cloud=vec3(1.);
uniform vec3 disc=vec3(.25,.5,-.65);
uniform float coverage=.3;
uniform float daylight=1.;
uniform float clock=0.;
float hash(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float n(vec2 p){
 vec2 t=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(t),hash(t+vec2(1,0)),f.x),mix(hash(t+vec2(0,1)),hash(t+vec2(1)),f.x),f.y);
}
void sky(){
 vec3 d=EYEDIR;
 float y=max(.001,d.y);
 vec2 p=d.xz/(y+.045)*1.52+clock*.01;
 float f=n(p)*.52+n(p*2.2)*.28+n(p*4.6)*.14+n(p*10.)*.06;
 float m=smoothstep(.74-coverage*.56,.917-coverage*.57,f);
 float a=max(dot(d,normalize(disc)),0.);
 vec3 c=mix(skyline,zenith,pow(min(y*1.34,1.),.52));
 c+=vec3(1.,.6,.24)*pow(a,14.)*.36;
 c+=vec3(1.,.84,.54)*(smoothstep(.99948,.99966,a)*4.+pow(a,360.)*1.1);
 c=mix(c,cloud*(.8+.46*f),m*smoothstep(.001,.16,y));
 c+=smoothstep(.9987,1.,hash(floor(d.xz*650.)))*(1.-daylight)*smoothstep(.03,.35,y);
 COLOR=c;
}
