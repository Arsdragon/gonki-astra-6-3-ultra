class_name Pavilion
extends Node3D

var host: Linefall
var car: CarShell
var desired:=-1
var spec: CarSpec
var stage: Node3D
var studio: Environment
var open:=false
var ghost:=false
var orbit_drag:=false

func setup(game: Linefall) -> void:
	host=game
	process_mode=Node.PROCESS_MODE_ALWAYS
	position=Vector3(0,1043,0)
	visible=false

func build() -> void:
	stage=host.bank.load_scene("Pavilion")
	add_child(stage)
	studio=Environment.new()
	studio.background_mode=Environment.BG_SKY
	studio.sky=Sky.new()
	var s:=ShaderMaterial.new()
	s.shader=preload("res://shaders/softbox.gdshader")
	studio.sky.sky_material=s
	studio.sky.radiance_size=Sky.RADIANCE_SIZE_256
	studio.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	studio.ambient_light_sky_contribution=.647
	studio.ambient_light_color=Color("a9bacb")
	studio.ambient_light_energy=.742
	studio.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	studio.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	studio.tonemap_exposure=1.09
	studio.tonemap_white=5.
	studio.adjustment_enabled=true
	studio.adjustment_saturation=1.048
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		studio.ssao_enabled=true
		studio.ssao_radius=.92
		studio.ssao_intensity=1.42
		studio.glow_enabled=true
		studio.glow_intensity=.464
		studio.glow_bloom=.018
		studio.glow_hdr_threshold=1.34
	light(Vector3(2.08,5.58,-2.09),Color("fff6e8"),3.24,true)
	light(Vector3(-4.,2.35,1.5),Color("87e6ff"),2.5)
	light(Vector3(1.4,2.1,4.6),Color("ffdab3"),1.75)
	light(Vector3(-.23,1.63,-5.32),Color("b4d4ff"),1.57)

func light(p: Vector3,c: Color,intensity: float,shadows:=false) -> void:
	var l:=SpotLight3D.new()
	add_child(l)
	l.spot_range=12.3
	l.spot_angle=55.
	l.spot_attenuation=.746
	l.spot_angle_attenuation=.548
	l.light_color=c
	l.light_energy=intensity
	l.light_specular=.712
	l.shadow_enabled=shadows
	l.shadow_bias=.033
	l.shadow_normal_bias=1.46
	l.position=p
	l.look_at(global_position+Vector3.UP*.43)

func enter(index: int) -> void:
	if not stage:build()
	visible=true
	open=true
	orbit_drag=false
	host.weather.sunlight.visible=false
	host.camera.orbit_time=0.
	host.camera.orbit_pitch=0.
	host.camera.orbit_manual=0.
	host.camera.orbit_zoom=1.
	host.camera.orbit=true
	host.camera.environment=studio
	host.camera.far=40.
	show_model(index)

func show_model(index: int) -> void:
	if desired==index and is_instance_valid(car):
		refresh()
		return
	if is_instance_valid(car):car.free()
	desired=index
	spec=Catalog.cars[index]
	car=CarShell.new()
	add_child(car)
	car.build(spec,host.configs[index])
	car.lights(true,false,false)
	refresh()
	host.camera.subject=car
	host.camera.frame_orbit(.0)

func refresh() -> void:
	car.customize(host.configs[desired])
	var empty:=PackedFloat32Array([0,0,0,0])
	car.animate(-.13,empty,empty,host.configs[desired].tune.camber)

func drag(rel: Vector2) -> void:
	var c:=host.camera
	c.orbit_manual+=rel.x*.00863
	c.orbit_pitch=clampf(c.orbit_pitch+rel.y*.012,-1.,3.65)

func zoom(dir: int) -> void:
	host.camera.orbit_zoom=clampf(host.camera.orbit_zoom+.07*dir,.664,1.17)

func _process(dt: float) -> void:
	if open:
		var vector:=Input.get_vector("look_l","look_r","look_u","look_d")
		if vector.length_squared()>.01:drag(vector*dt*183.)

func leave() -> void:
	if not open:return
	open=false
	visible=false
	host.camera.far=5900.
	host.camera.orbit=false
	host.camera.environment=null
	host.camera.subject=null
	host.weather.sunlight.visible=true
	host.camera.recenter()

