extends Node3D
const climate = preload("res://data/sky.tres")
var hour := 15.65
var state := "clear"
var wet := 0.0
var night := false
var frozen := false
var dynamic := false
var env := Environment.new()
var sun := DirectionalLight3D.new()
var sky := ShaderMaterial.new()
var rain := GPUParticles3D.new()
var clock := 0.0
var next := 0.0
var switch_at := 190.0
var flash := 0.0
var next_flash := 8.0
var high := true

func _ready() -> void:
	var node := WorldEnvironment.new()
	add_child(node)
	node.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	sky.shader = preload("res://scripts/ridge_sky.gdshader")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.01
	env.tonemap_white = 5.0
	env.fog_enabled = true
	env.fog_sky_affect = 0.025
	env.fog_sun_scatter = 0.23
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.09
	env.adjustment_saturation = 1.12
	env.glow_intensity = .38
	env.glow_bloom = .012
	env.ssao_radius = 1.15
	env.ssao_intensity = 1.5
	add_child(sun)
	sun.directional_shadow_max_distance = 180
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = .04
	sun.shadow_normal_bias = 1.25
	sun.light_angular_distance = .35
	quality(true)
	_make_rain()
	refresh()

func quality(full:bool) -> void:
	high = full
	var supported := RenderingServer.get_current_rendering_method()=="forward_plus"
	if supported:get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	env.glow_enabled = full and supported
	env.ssao_enabled = full and supported
	sun.directional_shadow_max_distance = 175 if full else 72
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if full else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	get_viewport().scaling_3d_scale = 1.0 if full else .78

func _make_rain() -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(19,10,19)
	pm.gravity = Vector3(-1,-13,1)
	pm.direction = Vector3(-.12,-1,0)
	pm.initial_velocity_min = 22
	pm.initial_velocity_max = 28
	pm.spread = 4
	rain.process_material = pm
	rain.lifetime = .85
	rain.amount = 3800
	rain.visibility_aabb = AABB(Vector3(-23,-30,-23), Vector3(46,48,46))
	var line := BoxMesh.new()
	line.size = Vector3(.016,.4,.016)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(.77,.85,1,.43)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	line.material = m
	rain.draw_pass_1 = line
	rain.local_coords = true
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.emitting = false
	add_child(rain)

func run(dt:float, p:Vector3) -> void:
	if not frozen:
		hour = fposmod(hour+dt/92.,24.)
		clock += dt
		if dynamic and clock>switch_at:
			state = climate.ids[(climate.ids.find(state)+randi_range(1,4))%5]
			switch_at = clock + randf_range(140,270)
		if state=="storm" and clock>next_flash:
			flash = .16
			next_flash = clock + randf_range(6,14)
		if flash>0:
			flash -= dt
			next = 0
		if clock>=next:
			refresh()
	rain.global_position = p+Vector3.UP*8

func show_time() -> String:
	return "%02d:%02d" % [int(hour),int(hour*60)%60]

func refresh() -> void:
	next = clock+.33
	var i:int = maxi(climate.ids.find(state),0)
	var c:float = climate.cover[i]
	wet = climate.grip_loss[i]
	rain.emitting = state=="rain" or state=="storm"
	rain.amount_ratio = 1. if state=="storm" else .55
	var a := (hour-6.)*PI/12.
	var s := Vector3(cos(a),sin(a)*.82,-.52).normalized()
	var t := smoothstep(-.17,.28,s.y)
	night = s.y<.10
	var sunset := (1.-smoothstep(.0,.5,absf(s.y)))*t
	var zenith := Vector3(.008,.013,.049).lerp(Vector3(.055,.35,.85),t)
	var horizon := Vector3(.033,.058,.12).lerp(Vector3(1.06,1.31,1.52),t)
	horizon = horizon.lerp(Vector3(2.2,.76,.26),sunset*.95)
	var clouds := Vector3(.12,.15,.21).lerp(Vector3(2.3,2.35,2.34),t)
	clouds = clouds.lerp(Vector3(2.3,.91,.3),sunset)
	var heavy := Vector3(.27,.355,.48)*(.19+.81*t)
	if state=="fog":
		heavy = Vector3(.8,.88,.94)*(.16+.84*t)
	horizon = horizon.lerp(heavy,c)
	zenith = zenith.lerp(heavy*.66,c)
	clouds = clouds.lerp(heavy*1.22,c)
	sky.set_shader_parameter("sunlight",s)
	sky.set_shader_parameter("zenith",zenith)
	sky.set_shader_parameter("horizon",horizon)
	sky.set_shader_parameter("cloud_tint",clouds)
	sky.set_shader_parameter("day",t)
	sky.set_shader_parameter("cover",c)
	sky.set_shader_parameter("wind",clock*.013)
	sun.look_at(-s if s.y>0 else s,Vector3.UP)
	sun.light_color = Color("a3bfff") if s.y<0 else Color("ffedcf").lerp(Color("ff8846"),sunset)
	sun.light_energy = (.14 if s.y<0 else 1.67*smoothstep(.0,.32,s.y))*(1.-c*.86)+maxf(0,flash)*19
	sun.shadow_enabled = c<.90
	env.ambient_light_color = Color("708bd7").lerp(Color("d2e5ff"),t)
	env.ambient_light_energy = (.25+t*.52)*(1.-.37*c)+maxf(0,flash)*6
	env.fog_density = climate.visibility[i]
	env.fog_light_color = Color(horizon.x,horizon.y,horizon.z).linear_to_srgb()
	env.fog_light_energy = .94
