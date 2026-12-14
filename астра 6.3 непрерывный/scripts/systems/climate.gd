class_name Climate
extends Node3D

var sunlight: DirectionalLight3D
var env: Environment
var sky_mat: ShaderMaterial
var wet_targets: Array[ShaderMaterial]=[]
var weather_id:=0
var hour:=16.22
var cycle:=true
var day_rate:=.01667
var weather_auto:=false
var till_front:=206.0
var preset: WeatherSpec
var water:=0.0
var cover:=.204
var mist:=.00054
var sunlight_factor:=1.0
var grip:=1.0
var rain:=0.0
var alpine:=0.0
var canyon:=0.0

# Altitude and distance blend continuously, independently of HUD region timers.
func sample_biome(p: Vector3) -> void:
	alpine=smoothstep(138.,198.,p.y)*smoothstep(220.,540.,-p.z)*(1.-smoothstep(90.,324.,p.x))
	canyon=smoothstep(280.,578.,-p.x)*smoothstep(236.,561.,p.z)

func dust() -> float:
	return canyon*smoothstep(.283,.657,cover)*(1.-smoothstep(.058,.189,water))*(1.-smoothstep(.0,.05,rain))

func local_grip() -> float:
	return grip*(1.-.125*alpine*rain)

func local_title() -> String:
	if rain>.175 and alpine>.18:
		if alpine<.70:return "Мокрый снег"
		return "Метель" if rain>.849 else "Снег"
	if dust()>.37:return "Пыль"
	return preset.title

var flash:=0.0
var flash_timer:=6.1
var dark:=false
var golden:=0.0
var sun_height:=.8
var quality:=1
var wind:=0.0
var control_update:=.0
var rng:=RandomNumberGenerator.new()
var region:=0
var renderer: String
var time_hold:=false
var cloud_shape:=true
signal thunder
signal changed(id: int)

func setup(ground: Landscape,road: Roadworks) -> void:
	renderer=RenderingServer.get_current_rendering_method()
	rng.seed=17725
	if ground.material:
		wet_targets=[ground.material,ground.sea_material,road.material]
	var world:=WorldEnvironment.new()
	env=Environment.new()
	world.environment=env
	add_child(world)
	env.background_mode=Environment.BG_SKY
	var sky:=Sky.new()
	sky_mat=ShaderMaterial.new()
	sky_mat.shader=preload("res://shaders/vault.gdshader")
	sky_mat.set_shader_parameter("clouds",preload("res://art/mineral.png"))
	sky.sky_material=sky_mat
	sky.radiance_size=Sky.RADIANCE_SIZE_64
	sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution=.543
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.133
	env.tonemap_white=5.25
	env.fog_enabled=true
	env.fog_density=.00042
	env.fog_sky_affect=.205
	env.fog_aerial_perspective=.302
	env.fog_sun_scatter=.197
	env.adjustment_enabled=true
	env.adjustment_saturation=1.037
	env.adjustment_contrast=1.013
	sunlight=DirectionalLight3D.new()
	add_child(sunlight)
	sunlight.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sunlight.shadow_bias=.041
	sunlight.shadow_normal_bias=1.32
	sunlight.light_angular_distance=.28
	sunlight.light_specular=.731
	sunlight.directional_shadow_max_distance=143.0
	sunlight.shadow_opacity=.817
	set_quality(1)
	change_weather(0,true)
	apply()

func set_quality(level: int) -> void:
	quality=clampi(level,0,2)
	var advanced:=renderer=="forward_plus"
	sunlight.shadow_enabled=quality>0
	sunlight.directional_shadow_max_distance=187 if quality==2 else 98
	if advanced:
		env.ssao_enabled=quality==2
		env.ssao_radius=1.23
		env.ssao_intensity=1.37
		env.ssil_enabled=quality==2
		env.ssil_radius=5.1
		env.ssil_intensity=.52
		env.volumetric_fog_enabled=quality==2
		env.volumetric_fog_length=146
		env.volumetric_fog_density=.0014
		env.glow_enabled=quality>0
		env.glow_intensity=.416
		env.glow_strength=.798
		env.glow_bloom=.022
		env.glow_hdr_threshold=1.138
		get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if level>0 else Viewport.SCREEN_SPACE_AA_DISABLED
		get_viewport().msaa_3d=Viewport.MSAA_2X if level==2 else Viewport.MSAA_DISABLED
	if not advanced and renderer=="gl_compatibility":
		get_viewport().msaa_3d=Viewport.MSAA_2X if level==2 else Viewport.MSAA_DISABLED

func change_weather(idx: int,instant:=true) -> void:
	weather_id=clampi(idx,0,4)
	preset=Catalog.weather[weather_id]
	if instant:
		water=preset.wet
		cover=preset.cloud
		mist=preset.haze
		sunlight_factor=preset.light
		grip=preset.grip
		rain=preset.rain
		flash=0
		apply()
	changed.emit(weather_id)

func set_hour(t: float) -> void:
	hour = fposmod(t,24.)
	apply()

func clock_text() -> String:
	return "%02d:%02d"%[int(hour),int(fmod(hour,1)*60)]

func _process(delta: float) -> void:
	if time_hold:
		return
	var dt:=minf(delta,.174)
	if cycle:
		hour=fposmod(hour+dt*day_rate,24.)
	wind+=dt*(.00082+.00266*cover)
	if weather_auto:
		till_front-=dt
		if till_front<=0:
			till_front=rng.randf_range(143.,272.)
			change_weather((weather_id+rng.randi_range(1,4))%5,false)
	var k:=1.-exp(-dt*.281)
	water=lerpf(water,preset.wet,k*.65)
	cover=lerpf(cover,preset.cloud,k)
	mist=lerpf(mist,preset.haze,k)
	sunlight_factor=lerpf(sunlight_factor,preset.light,k)
	grip=lerpf(grip,preset.grip,k)
	rain=lerpf(rain,preset.rain,k)
	if weather_id==4:
		flash_timer-=dt
		if flash_timer<0:
			flash_timer=rng.randf_range(5.11,14.51)
			flash=.83
			thunder.emit()
	control_update-=dt
	if control_update<=0 or flash>0:
		control_update=.131
		apply()
	flash=maxf(0,flash-dt*5.72)

func apply() -> void:
	if not preset or not env:
		return
	var az:=(hour-6.)*PI/12.
	var path:=Vector3(cos(az),sin(az)*.813,.479*sin(az)+.29).normalized()
	sun_height=path.y
	var day:=smoothstep(-.184,.173,sun_height)
	dark=day<.671 or cover>.85
	golden=1.-smoothstep(.024,.45,absf(sun_height))
	var source:=path if sun_height>=0 else -path
	source.y=maxf(source.y,.139)
	sunlight.look_at(sunlight.global_position-source.normalized(),Vector3.UP)
	var gold:=Color("ffb56b")
	var noon:=Color("fff3de") if region!=1 else Color("faeff0")
	sunlight.light_color=Color("98b3ea").lerp(noon.lerp(gold,golden*.91),day)
	var power:=lerpf(.142,1.739-1.022*golden,day)*sunlight_factor
	if renderer=="gl_compatibility":
		power*=.812
	sunlight.light_energy=power+flash*1.82
	sunlight.shadow_opacity=clampf(.924-cover*.528,.28,.91)
	env.ambient_light_color=Color("506699").lerp(Color("ccdbef").lerp(Color("e6bfac"),golden*.71),day)
	env.ambient_light_energy=lerpf(.286,.684,day)*(.952-.113*cover)+flash*.9
	var grit:=dust()
	var flurry:=alpine*rain
	var haze:=mist+.00172*grit+.00153*flurry
	env.fog_density=haze*(.729+.167*golden)
	var tint:=preset.tint.lerp(Color("ffcca5"),golden*.59)
	tint=tint.lerp(Color("ffc081"),grit*.765).lerp(Color("c9dcf5"),flurry*.684)
	env.fog_light_color=Color("263b5b").lerp(tint,day)
	env.fog_light_energy=.199+day*.611+flash
	if quality==2 and renderer=="forward_plus":
		env.volumetric_fog_density=haze*.51
		env.volumetric_fog_albedo=env.fog_light_color
	sky_mat.set_shader_parameter("sun_path",path)
	sky_mat.set_shader_parameter("day",day)
	sky_mat.set_shader_parameter("twilight",golden)
	sky_mat.set_shader_parameter("overcast",cover)
	sky_mat.set_shader_parameter("wind",wind)
	sky_mat.set_shader_parameter("lightning",flash)
	for mat in wet_targets:
		mat.set_shader_parameter("wet",water)
	if wet_targets.size()==3:
		wet_targets[0].set_shader_parameter("precipitation",rain)
		wet_targets[2].set_shader_parameter("precipitation",rain)
