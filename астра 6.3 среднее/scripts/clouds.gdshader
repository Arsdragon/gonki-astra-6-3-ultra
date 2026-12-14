shader_type sky;
uniform vec3 horizon : source_color;
uniform vec3 zenith : source_color;
uniform float lightness;
uniform float overcast;
uniform float clock;
float hash(vec2 p){
 vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float value(vec2 v){
 vec2 a=floor(v);vec2 t=smoothstep(vec2(0.),vec2(1.),fract(v));
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),t.x),mix(hash(a+vec2(0.,1.)),hash(a+vec2(1.)),t.x),t.y);
}
void sky(){
 float e=max(0.,EYEDIR.y);
 vec2 p=EYEDIR.xz/(e+.025)*vec2(1.25,1.9)+vec2(.006*clock,2.);
 float f=value(p)*.58+.26*value(2.3*p)+.11*value(5.*p)+.05*value(12.*p);
 float cover=smoothstep(.53,.7,f+overcast*.48)*smoothstep(.012,.064,e);
 vec3 c=mix(horizon,zenith,1.-exp(-5.2*e));
 vec3 cloud=mix(horizon,vec3(1.,.99,.95),.9*lightness)*(.84+.25*f-overcast*.27);
 float sun=pow(max(dot(EYEDIR,normalize(vec3(-.55,.21+.22*lightness,-1.))),0.),360.);
 COLOR=mix(c+vec3(1.,.91,.64)*sun*lightness,cloud,cover);
}
