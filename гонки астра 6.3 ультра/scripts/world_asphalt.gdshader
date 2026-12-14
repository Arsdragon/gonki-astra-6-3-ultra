shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float wet : hint_range(0,1);
varying vec3 wp;
void vertex(){
	wp = VERTEX;
}
float line(float x,float w,float blur){
	return 1.0-smoothstep(w-blur,w+blur,abs(x));
}
void fragment() {
	vec2 p=wp.xz;
	float x=abs(UV.x);
	float edge=UV2.x-x;
	float type=UV2.y;
	float grain=texture(grit,p*0.185).r;
	float dust=texture(grit,p*0.011).g;
	float patches=texture(grit,p*0.0014).b;
	float fine=texture(grit,p*0.36).b;
	float wear=texture(grit,vec2(UV.x*0.053,UV.y*0.0013)).r;
	float shoulder=1.0-smoothstep(0.23,0.36,edge+grain*0.07);
	float wheel=line(x-3.75,0.19,0.22)+line(x-2.08,0.19,0.22);
	float grainmix=(grain-0.5)*0.34+(fine-0.5)*0.50;
	vec3 col=vec3(0.086,0.093,0.105)*(0.74+grainmix+dust*0.24+wear*0.19);
	col*=1.0-wheel*0.19;
	if(type>0.5 && type<1.5){
		col=vec3(0.278,0.263,0.234)*(0.92+grainmix+dust*0.20-wheel*0.09);
		col*=1.0-line(mod(UV.y,12.0)-6.0,0.017,max(fwidth(UV.y),0.015))*0.45;
	}
	float soft=min(0.10,0.5*fwidth(UV.x)+0.006);
	float dash=1.0-smoothstep(2.15,2.3,abs(mod(UV.y,11.0)-5.5));
	float markings=smoothstep(9.0,12.0,COLOR.r*100.0);
	if(type<1.5){
		vec3 white=vec3(0.84,0.86,0.82);
		vec3 orange=vec3(0.99,0.63,0.13);
		float linefade=(1.0-smoothstep(0.20,0.7,fwidth(UV.x)))*markings;
		float paint=clamp(0.77+grainmix,0.5,1.0)*linefade;
		col=mix(col,white,paint*line(edge-0.82,0.091,soft));
		col=mix(col,orange,paint*(line(x-0.158,0.072,soft)*mix(0.15,1.0,dash)));
		col=mix(col,vec3(0.24,0.216,0.176)*(0.70+grainmix*1.4+dust*0.58),shoulder*markings);
	}else{
		vec3 dry=type<2.5?vec3(0.414,0.227,0.106):vec3(0.285,0.24,0.185);
		col=dry*(0.52+grainmix*1.5+wear*0.31+patches*0.29+dust*0.39-wheel*0.22);
	}
	float puddles=smoothstep(0.37,0.67,patches*0.68+dust*0.32)*wet;
	ALBEDO=col*(1.0-wet*0.22-puddles*0.18)*COLOR.g;
	ROUGHNESS=clamp(0.78+0.07*grain-wet*0.32-puddles*0.38,0.095,1.0);
	SPECULAR=0.34+wet*0.32;
}
