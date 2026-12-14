extends Node3D
var hour=16.2
var state=0
var wet=0.0
var daylight=1.0
var env=Environment.new()
var sun=DirectionalLight3D.new()
var sky=ShaderMaterial.new()
var rain=CPUParticles3D.new()
var water=StandardMaterial3D.new()
var world
var lamps=[]
var timer=0.
func setup(w,cam):
	world=w
	var e=WorldEnvironment.new()
	e.environment=env
	add_child(e)
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky.shader=preload("res://sky.gdshader")
	env.sky.sky_material=sky
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled=true
	env.fog_sky_affect=.075
	env.fog_sun_scatter=.14
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=119
	sun.shadow_bias=.072
	sun.shadow_normal_bias=1.4
	var sea=MeshInstance3D.new()
	sea.mesh=PlaneMesh.new()
	sea.mesh.size=Vector2(11000,11000)
	sea.material_override=water
	water.albedo_color=Color("25abb5")
	water.roughness=.67
	water.metallic_specular=.12
	water.albedo_color=Color("037f9e")
	add_child(sea)
	add_child(rain)
	rain.amount=1100
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(13,4,13)
	rain.direction=Vector3(-.16,-1,0)
	rain.spread=3
	rain.initial_velocity_min=24
	rain.initial_velocity_max=33
	rain.lifetime=.49
	rain.mesh=BoxMesh.new()
	rain.mesh.size=Vector3(.012,.43,.012)
	var m=StandardMaterial3D.new()
	m.transparency=1
	m.albedo_color=Color(.77,.9,1,.48)
	rain.mesh.material=m
	for i in 5:
		var light=OmniLight3D.new()
		light.light_color=Color("ffcb83")
		light.omni_range=15
		light.light_energy=4
		add_child(light)
		lamps.append(light)
	refresh()
func refresh():
	var a=(hour-6.)*PI/12.
	var dir=Vector3(cos(a),sin(a),-.49).normalized()
	var cloud=[0.,.74,.86,.66,.968][state]
	daylight=smoothstep(-.15,.22,dir.y)
	var dusk=1.-smoothstep(.02,.51,absf(dir.y))
	wet=[0.,.05,.83,.22,1.][state]
	for m in world.mats:m.set_shader_parameter("wet",wet)
	sky.set_shader_parameter("sun",dir)
	sky.set_shader_parameter("day",daylight)
	sky.set_shader_parameter("dusk",dusk)
	sky.set_shader_parameter("overcast",cloud)
	sun.look_at(-dir if dir.y>0 else dir)
	sun.light_energy=.11+daylight*(1.14-cloud*.87)
	sun.light_color=Color("fff0cd").lerp(Color("ff965b"),dusk).lerp(Color("a4c1fb"),1-daylight)
	env.ambient_light_color=Color("cadafa").lerp(Color("8093ce"),1-daylight)
	env.ambient_light_energy=.27+.38*daylight+.065*cloud
	env.fog_light_color=Color("263556").lerp(Color("ffebce").lerp(Color("acbbc9"),cloud),daylight)
	env.fog_density=[.00095,.0013,.0022,.0085,.0041][state]
	rain.emitting=wet>.5
func tick(dt,p):
	hour=fposmod(hour+dt*.012,24.)
	timer+=dt
	rain.position=p+Vector3.UP*8
	if timer>.38:
		timer=0
		refresh()
		var i=0
		for lamp in lamps:lamp.visible=false
		if daylight<.7:
			for key in world.batches:
				if not world.batches[key].has("Lamp"):continue
				for t in world.batches[key]["Lamp"]:
					if t.origin.distance_to(p)<68 and i<lamps.size():
						lamps[i].position=t.origin+Vector3.UP*6.7
						lamps[i].visible=true
						i+=1
