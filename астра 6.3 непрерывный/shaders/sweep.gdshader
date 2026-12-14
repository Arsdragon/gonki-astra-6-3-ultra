shader_type spatial;
render_mode cull_disabled, unshaded, blend_add, depth_draw_never, fog_disabled;
uniform vec4 light : source_color;
uniform float power=1.;
void fragment(){
    float t=UV.x;
    float a=power*pow(max(0.,1.-t),2.)/(1.+t*9.);
    ALBEDO=light.rgb;
    ALPHA=.228*a;
}
