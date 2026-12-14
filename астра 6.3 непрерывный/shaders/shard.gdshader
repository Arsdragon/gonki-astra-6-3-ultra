shader_type spatial;
render_mode cull_disabled;
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	float highlight=pow(abs(dot(NORMAL,VIEW)),7.);
	ALBEDO=COLOR.rgb*(.34+.737*highlight);
	ROUGHNESS=.14;
	METALLIC=.392;
	EMISSION=COLOR.rgb*(.067+.58*highlight);
}

