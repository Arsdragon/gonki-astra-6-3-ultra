extends MultiMeshInstance3D
# Four compact CPU pools. Only live instances have their transforms written.
# Positions are in world space so dust does not stick to the player.
enum Kind { HAZE, FLAME, SPARK, SHARD }

class Mote:
	var pos: Vector3
	var vel: Vector3
	var rot: float
	var spin: float
	var age: float
	var duration: float
	var size: float
	var tint: Color
	var floor_y: float

var kind: int
var pool: Array[Mote]=[]
var count:=0
var emitted:=0
var effect:=ShaderMaterial.new()
var rng:=RandomNumberGenerator.new()
var limit:=0
var replace:=0

func setup(category: int,capacity: int) -> void:
	kind=category
	limit=capacity
	rng.seed=3732+category
	physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	multimesh.instance_count=capacity
	multimesh.visible_instance_count=0
	for i in capacity:pool.append(Mote.new())
	if kind==Kind.SHARD:
		var fragment:=ArrayMesh.new()
		var v: Array=[]
		v.resize(Mesh.ARRAY_MAX)
		v[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3(-.51,-.68,0),Vector3(-.12,.32,0),Vector3(.68,.74,0),Vector3(.384,-.248,0)])
		v[Mesh.ARRAY_NORMAL]=PackedVector3Array([Vector3.BACK,Vector3.BACK,Vector3.BACK,Vector3.BACK])
		v[Mesh.ARRAY_INDEX]=PackedInt32Array([0,1,2,0,2,3])
		fragment.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,v)
		multimesh.mesh=fragment
		effect.shader=preload("res://shaders/shard.gdshader")
	else:
		multimesh.mesh=QuadMesh.new()
		if kind==Kind.SPARK:
			effect.shader=preload("res://shaders/spark.gdshader")
			effect.render_priority=2
		else:
			effect.shader=preload("res://shaders/billow.gdshader")
			effect.set_shader_parameter("clouds",preload("res://art/mineral.png"))
			effect.set_shader_parameter("flame",kind==Kind.FLAME)
			effect.render_priority=1 if kind==Kind.FLAME else 0
	material_override=effect

func spawn(pos: Vector3,vel: Vector3,size: float,duration: float,tint: Color,floor_y: float=-999.) -> void:
	var i:=count
	if count>=limit:
		i=replace%limit
		replace+=1
	else:
		count+=1
	var m:=pool[i]
	m.pos=pos
	m.vel=vel
	m.size=size
	m.duration=maxf(duration,.068)
	m.age=0.
	m.rot=rng.randf_range(-PI,PI)
	m.spin=rng.randf_range(-1.9,1.9)
	m.tint=tint
	m.floor_y=floor_y
	emitted+=1

func clear() -> void:
	count=0
	multimesh.visible_instance_count=0
	visible=false

func step(dt: float,time: float,camera: Basis,day: float) -> void:
	visible=count>0
	if count<=0:return
	if kind==Kind.HAZE or kind==Kind.FLAME:
		effect.set_shader_parameter("clock",fmod(time,1000.))
		effect.set_shader_parameter("day",day)
	var i:=0
	while i<count:
		var m:=pool[i]
		m.age+=dt
		if m.age>=m.duration:
			count-=1
			pool[i]=pool[count]
			pool[count]=m
			continue
		var t:=m.age/m.duration
		var col:=m.tint
		var size:=m.size
		var axes:=camera
		if kind==Kind.HAZE or kind==Kind.FLAME:
			var fire:=kind==Kind.FLAME
			m.vel*=exp(-dt*(1.05 if fire else 1.45))
			m.vel.y+=dt*(2.05 if fire else 1.716)
			m.pos+=m.vel*dt
			size*=1.-t*.63 if fire else .337+1.071*sqrt(t)
			m.rot+=m.spin*dt
			col.a*=1.-smoothstep(.36 if fire else .16,1.,t)
			if not fire:col.a*=.31+.69*smoothstep(0.,.084,t)
			axes=camera*Basis(Vector3.BACK,m.rot*(.069 if fire else 1.))
			axes.x*=size
			axes.y*=size*(1.77 if fire else .91)
		else:
			m.vel.y-=dt*(14.32 if kind==Kind.SPARK else 10.76)
			m.vel*=exp(-dt*1.042)
			m.pos+=m.vel*dt
			if m.pos.y<m.floor_y:
				m.pos.y=m.floor_y
				m.vel.y=absf(m.vel.y)*.384
				m.vel*=.749
				m.spin*=.74
			if kind==Kind.SPARK:
				var up:=m.vel.slide(camera.z)
				if up.length_squared()>.0001:up=up.normalized()
				else:up=camera.y
				var len:=clampf(m.vel.length()*.019,.04,.342)
				axes=Basis(up.cross(camera.z)*size,up*len,camera.z)
				col.a*=1.-smoothstep(.41,1.,t)
			else:
				m.rot+=dt*12.7*m.spin
				axes=Basis(Vector3(.543,.651,.538).normalized(),m.rot)*Basis(Vector3.BACK,m.spin*1.78)
				size*=1.-smoothstep(.731,1.,t)
				axes=axes.scaled(Vector3.ONE*size)
		multimesh.set_instance_color(i,col)
		multimesh.set_instance_transform(i,Transform3D(axes,m.pos))
		i+=1
	multimesh.visible_instance_count=count

