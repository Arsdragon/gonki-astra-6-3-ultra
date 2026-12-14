class_name CarShell
extends Node3D

signal shattered(center: Vector3, extent: Vector3, momentum: Vector3, force: float)

const Batch=preload("res://scripts/vehicle/coach_batch.gd")
var batch:Batch
const WreckParts=preload("res://scripts/vehicle/wreck_parts.gd")
const TAGS := ["FL","FR","RL","RR"]
const PANELS := ["Bumper_F","Bumper_R","Panel_FL","Panel_FR","Panel_RL","Panel_RR","Door_L","Door_R","Hood","Hatch","Sill_L","Sill_R","Roof","Spoiler","Engine","Body","Scoop","Rack","Trim","Vents"]
var nodes: Dictionary = {}
var mats: Dictionary = {}
var wounded:=ShaderMaterial.new()
var cracks: Dictionary={}
var fresh: Dictionary={}
var originals: Dictionary = {}
var origins: Dictionary = {}
var strains: Dictionary = {}
var lost: Dictionary = {}
var bends: Array[Dictionary] = []
var wheels: Array[Node3D] = []
var hubs: Array[Node3D] = []
var disc: Array[MeshInstance3D] = []
var spill: OmniLight3D
var lamps: Array[SpotLight3D] = []
var axle: Array[Vector3] = []
var car: CarSpec
var damage: float = 0.0
var variant: Dictionary
var headlamps := false
var cockpit := false
var readouts: Array[Label3D]=[]
var last_speed:=-1
var last_gear:=-5
var last_rpm:=-1
var imperial:=false
var light_state := -1
var original_color := Color.WHITE
var shadow: MeshInstance3D
var debris: Array[RigidBody3D] = []
var rng := RandomNumberGenerator.new()

func build(spec: CarSpec, config: Dictionary) -> void:
	car = spec
	wounded.shader=preload("res://shaders/distressed.gdshader")
	wounded.set_shader_parameter("grain",preload("res://art/mineral.png"))
	rng.seed = 9817
	var res := load("res://assets/imported/cars/"+spec.model+".glb") as PackedScene
	var assembly := res.instantiate()
	add_child(assembly)
	for child in assembly.find_children("*","MeshInstance3D",true,false):
		var node := child as MeshInstance3D
		var key := String(node.name).get_slice("__",1)
		nodes[key] = node
		origins[key] = node.transform
		originals[key] = node.mesh
		var table: Array[Material] = []
		for k in node.mesh.get_surface_count():
			var original := node.mesh.surface_get_material(k) as StandardMaterial3D
			var id := original.resource_name
			if id.begins_with("Paint_"):
				id = "Paint"
			if not mats.has(id):
				var material := original.duplicate() as StandardMaterial3D
				material.resource_name = id
				if id == "Glass":
					material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					material.albedo_color = Color(.068,.149,.227,.43)
					material.roughness = .148
					material.metallic = .37
					material.cull_mode = BaseMaterial3D.CULL_BACK
				elif id in ["LED","Tail","Reverse","Dial"]:
					material.emission_enabled = true
					material.emission = material.albedo_color
				mats[id] = material
			table.append(mats[id])
			node.set_surface_override_material(k,mats[id])
		fresh[key]=table
		if key.begins_with("Glass"):
			var fracture:=ShaderMaterial.new()
			fracture.shader=preload("res://shaders/fracture.gdshader")
			fracture.set_shader_parameter("side",key in ["Glass_L","Glass_R"])
			fracture.set_shader_parameter("lean",1. if key=="Glass_F" else -1.)
			cracks[key]=fracture
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for tag: String in TAGS:
		var tp: Vector3 = nodes["Wheel_"+tag].position
		axle.append(tp)
		var hub := Node3D.new()
		hub.name = "Suspension"+tag
		hub.position = tp
		add_child(hub)
		hubs.append(hub)
		var wheel := Node3D.new()
		hub.add_child(wheel)
		wheels.append(wheel)
		for prefix: String in ["Wheel_","Spokes_","Aero_","Disc_"]:
			var segment: MeshInstance3D = nodes[prefix+tag]
			segment.reparent(hub if prefix == "Disc_" else wheel,false)
			segment.position = Vector3.ZERO
			if prefix == "Disc_":
				disc.append(segment)
	for side in [-1,1]:
		var lamp := SpotLight3D.new()
		add_child(lamp)
		lamp.light_color = Color("e6f6ff")
		lamp.position = Vector3(side*spec.size.x*.31, spec.size.y*.55, -spec.size.z*.5-.16)
		lamp.rotation_degrees = Vector3(-3.1,-side*4.5,0)
		lamp.spot_angle = 20.5
		lamp.spot_range = 96.0
		lamp.spot_attenuation = .273
		lamp.light_energy = 14.3
		lamp.light_specular = .098
		lamp.light_volumetric_fog_energy=.025
		lamp.spot_angle_attenuation = 1.64
		lamp.visible = false
		lamps.append(lamp)
	spill=OmniLight3D.new()
	spill.position=Vector3(0,.627,spec.size.z*.5+.396)
	spill.omni_attenuation=.669
	spill.omni_range=3.563
	spill.light_specular=.179
	spill.light_volumetric_fog_energy=.25
	spill.visible=false
	add_child(spill)
	shadow=MeshInstance3D.new()
	var contact:=PlaneMesh.new()
	contact.size=Vector2(spec.size.x*1.30,spec.size.z*1.186)
	shadow.mesh=contact
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://shaders/contact.gdshader")
	shadow.material_override=mat
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.position.y=.026
	add_child(shadow)
	if not OS.get_cmdline_user_args().has("--separate-panels"):
		batch=Batch.new()
		add_child(batch)
		batch.create(spec.model,nodes)
	customize(config)
	lights(false,false,false)
	_mount_dials()

func _mount_dials() -> void:
	var a:Vector3=nodes.Needle_RPM.position
	var b:Vector3=nodes.Needle_Speed.position
	var centers: Array[Vector3]=[a,b,a.lerp(b,.5)]
	var retro:=car.model in ["Lido","Ferro"]
	for i in 3:
		var item:=Label3D.new()
		item.visible=false
		item.name=["RevDigits","SpeedDigits","GearDigits"][i]
		item.font=preload("res://art/fonts/OpenSans-ExtraBold.ttf")
		item.font_size=37 if i<2 else 45
		item.pixel_size=.00064 if i<2 else .00076
		item.position=centers[i]+Vector3(0.,-.032 if i<2 else .009,.017 if i<2 else .026)
		item.modulate=Color("ffcf8f") if retro else (Color("ccefff") if i<2 else Color("deff47"))
		item.outline_size=7
		item.outline_modulate=Color("06131e")
		item.shaded=false
		item.double_sided=false
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(item)
		readouts.append(item)

func _counters(rpm:float,speed_mps:float,gear:int) -> void:
	var value:=0 if speed_mps<.48 else roundi(speed_mps*(2.236936 if imperial else 3.6))
	var rev:=roundi(rpm/100.)
	if last_speed!=value:
		readouts[1].text="%03d"%value
		last_speed=value
	if last_rpm!=rev:
		readouts[0].text="%.1f"%(rev*.1)
		readouts[0].modulate=Color("ff5024") if rpm>car.redline*.879 else Color("ffb280")
		last_rpm=rev
	if last_gear!=gear:
		readouts[2].text="R" if gear<0 else str(gear)
		last_gear=gear

func customize(config: Dictionary) -> void:
	variant = config
	original_color = Color(config.paint)
	var p: StandardMaterial3D = mats.Paint
	p.albedo_color = Color("302c2a") if damage>=1. else original_color.darkened(.356*damage)
	p.roughness = [.216,.761,.294][int(config.finish)]
	p.metallic = [.32,.115,.708][int(config.finish)]
	p.clearcoat_enabled = int(config.finish) != 1
	p.clearcoat = .625
	p.clearcoat_roughness = .18
	p.roughness=minf(.929,p.roughness+damage*.478)
	if batch:batch.varnish(p)
	wounded.set_shader_parameter("paint",p.albedo_color)
	wounded.set_shader_parameter("metal",p.metallic)
	wounded.set_shader_parameter("rough",p.roughness)
	wounded.set_shader_parameter("coat",p.clearcoat if p.clearcoat_enabled else 0.)
	mats.Rim.albedo_color = Color(Catalog.ALLOYS[int(config.rim)])
	nodes.Stripes.visible = config.stripe and not (lost.has("Hood") or lost.has("Hatch"))
	for tag: String in TAGS:
		nodes["Spokes_"+tag].visible = int(config.style) == 0
		nodes["Aero_"+tag].visible = int(config.style) == 1
	mats.Stripe.albedo_color = Color("1a2433") if original_color.get_luminance()>.47 else Color("f6eed9")

func lights(on: bool,braking: bool,reversing: bool) -> void:
	var flag := int(on)+int(braking)*2+int(reversing)*4
	if light_state == flag:
		return
	light_state = flag
	headlamps = on
	mats.LED.emission_energy_multiplier = 3.95 if on else .44
	mats.Tail.emission_energy_multiplier = 4.2 if braking else (1.74 if on else .66)
	mats.Reverse.emission_energy_multiplier = 2.92 if reversing else 0.0
	if batch:batch.lamps(mats.LED.emission_energy_multiplier,mats.Tail.emission_energy_multiplier,mats.Reverse.emission_energy_multiplier)
	spill.visible=(on or braking or reversing) and not lost.has("Lights_R")
	spill.light_color=Color("e5f6ff") if reversing else Color("ff2b13")
	spill.light_energy=1.84 if reversing else (1.236 if braking else .291)
	for light in lamps:
		light.visible = on and not lost.has("Lights_F")

func set_cockpit(enabled: bool) -> void:
	if cockpit == enabled:
		return
	cockpit = enabled
	for item in readouts:item.visible=cockpit and damage<1.
	for key: String in cracks:cracks[key].set_shader_parameter("inside",enabled)
	var g: StandardMaterial3D = mats.Glass
	g.albedo_color = Color(.13,.22,.28,.046) if enabled else Color(.068,.149,.227,.43)

func animate(steer: float,spin: PackedFloat32Array,bounce: PackedFloat32Array,camber: float,rpm:=0.,speed_mps:=0.,gear:=1) -> void:
	for k in 4:
		var hub := hubs[k]
		hub.position.y = axle[k].y + bounce[k]
		hub.rotation.y = -steer if k<2 else 0.0
		hub.rotation.z = deg_to_rad(camber * (1.0 if k%2==0 else -1.0))
		wheels[k].rotation.x = -spin[k]
	nodes.Steering.rotation.z = -steer*3.05
	if damage<1.:
		if cockpit:_counters(rpm,speed_mps,gear)
		nodes.Needle_RPM.rotation.z = PI*(1.25-1.5*clampf(rpm/car.redline,0.,1.))
		nodes.Needle_Speed.rotation.z = PI*(1.25-1.5*clampf(speed_mps*3.6/(ceilf(car.vmax/40.)*40.),0.,1.))

func _warp(v: Vector3,bend: Dictionary) -> Vector3:
	var p: Vector3 = bend.p
	var depth: float = bend.d
	var fade := clampf(1.0-v.distance_to(p)/float(bend.r),0,1)
	if fade <= 0:
		return v
	var crease := sin(v.dot(Vector3(12.41,7.93,10.73)))*.071+sin(v.z*18.6-v.x*7.92)*.112
	var dir: Vector3 = bend.dir
	var dv := dir*depth*fade*(1.0+crease)
	dv.y += (absf(dir.z)*.295+.127+crease*1.76)*depth*fade
	if v.y > car.size.y*.71:
		dv.y -= depth*fade*.535
	return v+dv

func _shrink(p: Vector3) -> Vector3:
	# Fold both subframes inward and collapse the upper cage at a total loss.
	var at:=absf(p.z)/car.size.z*2.
	var height:=smoothstep(car.size.y*.506,car.size.y,p.y)
	var end:=smoothstep(.45,.97,at)
	p.y+=end*(.099+.046*sin(9.*p.x+4.01*p.z))-height*car.size.y*(.213+.061*cos(6.*p.z+2.*p.x))
	p.x=p.x*(1.-end*.178)+height*.073*sin(p.z*8.42)
	p.z*=1.-.133*end
	return p

func _glass(id: String) -> void:
	var bb: AABB=originals[id].get_aabb()
	var local: Transform3D=origins[id].affine_inverse()
	var highest:=.0
	var hit:=Vector3.ZERO
	for b in bends:
		var p: Vector3=local*b.p
		var edge:=p.clamp(bb.position,bb.end)
		var strength: float=(.422+1.77*b.d)*(1.-smoothstep(.14,float(b.r)*1.061,edge.distance_to(p)))
		if strength>highest:
			highest=strength
			hit=edge.lerp(bb.get_center(),.312)
	if highest>.107:
		var crack: ShaderMaterial=cracks[id]
		crack.set_shader_parameter("spread",clampf(highest,.186,1.))
		crack.set_shader_parameter("origin",hit)
		nodes[id].set_surface_override_material(0,crack)

func _deform(id: String) -> void:
	var node: MeshInstance3D = nodes[id]
	var base: Mesh = originals[id]
	var xf: Transform3D = origins[id]
	var inv := xf.affine_inverse()
	var out := ArrayMesh.new()
	var treatment:=PackedByteArray()
	treatment.resize(base.get_surface_count())
	var remains:=damage>=1. and id in ["Engine","Body","Roof","Interior","Steering"]
	for k in base.get_surface_count():
		var data: Array = base.surface_get_arrays(k)
		var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var is_paint: bool = fresh[id][k] == mats.Paint
		var chips:=PackedColorArray()
		if is_paint:chips.resize(v.size())
		for j in v.size():
			var original := xf*v[j]
			var p:=original
			for bend in bends:
				p = _warp(p,bend)
			if remains:p=_shrink(p)
			v[j] = inv*p
			if is_paint:
				var wear:=smoothstep(.002,.156,p.distance_to(original))
				chips[j]=Color(wear,1,1,1)
				if wear>.018:treatment[k]=1
		if treatment[k]:data[Mesh.ARRAY_COLOR]=chips
		data[Mesh.ARRAY_VERTEX] = v
		# Rebuild the shading of crumpled faces, keeping UVs and each material group.
		var normals := PackedVector3Array()
		normals.resize(v.size())
		var ix: PackedInt32Array = data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		for j in range(0,v.size() if ix.is_empty() else ix.size(),3):
			var a := j if ix.is_empty() else ix[j]
			var b := j+1 if ix.is_empty() else ix[j+1]
			var c := j+2 if ix.is_empty() else ix[j+2]
			var n := (v[c]-v[a]).cross(v[b]-v[a])
			normals[a] += n
			normals[b] += n
			normals[c] += n
		var before: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		for j in normals.size():
			normals[j] = normals[j].normalized() if normals[j].length_squared()>.00000001 else before[j]
		data[Mesh.ARRAY_NORMAL] = normals
		data[Mesh.ARRAY_TANGENT] = null
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		out.surface_set_material(k,base.surface_get_material(k))
	node.mesh = out
	for k in treatment.size():
		node.set_surface_override_material(k,wounded if treatment[k] else fresh[id][k])
	if id.begins_with("Glass_"):_glass(id)

func _eject(id: String,vel: Vector3,power: float) -> void:
	if not nodes.has(id) or lost.has(id):
		return
	lost[id] = true
	var node: MeshInstance3D = nodes[id]
	if not node.is_visible_in_tree():
		return
	node.visible = false
	if id in ["Hood","Hatch"]:nodes.Stripes.visible=false
	if id.begins_with("Glass_"):
		var bounds:=node.get_aabb()
		shattered.emit(node.global_transform*bounds.get_center(),bounds.size,vel,power)
	else:
		WreckParts.fly(self,id,vel,power)

func strike(p: Vector3,power: float,vel: Vector3,total: float) -> void:
	if batch:batch.separate(true)
	damage = total
	var longitudinal := absf(p.z) / (car.size.z*.5)
	var lateral := absf(p.x) / (car.size.x*.5)
	var front := p.z<0
	var side := "L" if p.x<0 else "R"
	var end := "F" if front else "R"
	var hard := power>13.25
	var dz := -signf(p.z)
	var dx := clampf(-p.x*2.54,-1.,1.)
	var amount := clampf((power-2.45)*.028,.064,.88)
	var dir := Vector3(dx*(.32 if longitudinal>.73 else .91),-.04,dz*(.954 if longitudinal>.66 else .295)).normalized()
	if p.y>car.size.y*.78:
		dir = Vector3(0,-1,0)
	var point := p.clamp(Vector3(-car.size.x*.48,.25,-car.size.z*.496),Vector3(car.size.x*.48,car.size.y,car.size.z*.496))
	var b := {"p":point,"d":amount,"dir":dir,"r":1.13+amount*1.22}
	bends.append(b)
	if bends.size()>12:
		bends.remove_at(0)
	if damage>=1.:
		for part: String in ["Interior","Steering"]:_deform(part)
	for id: String in PANELS:
		if not nodes.has(id) or lost.has(id):
			continue
		var bb: AABB = origins[id] * originals[id].get_aabb()
		if (damage>=1. and id in ["Body","Engine","Roof"]) or bb.grow(b.r).has_point(point):
			_deform(id)
	for id: String in ["Glass_F","Glass_Back","Glass_L","Glass_R","Lights_F","Lights_R","Lights_Reverse","Mirror_L","Mirror_R","Stripes"]:
		if nodes.has(id) and not lost.has(id):
			_deform(id)
	var major := "Bumper_"+end if longitudinal>.59 else "Door_"+side
	strains[major] = float(strains.get(major,0))+power
	var strain: float = strains[major]
	if longitudinal>.59:
		if strain>10.75:
			_eject(major,vel,power)
			_eject("Lights_"+end,vel,power)
			if not front:
				_eject("Lights_Reverse",vel,power)
				_eject("Spoiler",vel,power)
		if strain>16.25:
			_eject("Hood" if front else "Hatch",vel,power)
			_eject("Scoop" if front else "Vents",vel,power)
		if strain>19.0 or (hard and lateral>.61):
			_eject("Panel_"+end+side,vel,power)
			if lateral<.343 and strain>21.8:_eject("Panel_"+end+("R" if side=="L" else "L"),vel,power)
		if strain>21.0:
			_eject("Glass_F" if front else "Glass_Back",vel,power)
	if longitudinal>.64 and lateral<.34 and power>25.:
		for k: String in ["Mirror_L","Mirror_R","Glass_L","Glass_R"]:_eject(k,vel,power)
	if lateral>.61:
		if power>6.3:
			_eject("Mirror_"+side,vel,power)
		if power>9.3:
			_eject("Glass_"+side,vel,power)
		if longitudinal<.63 and strain>13:
			_eject("Door_"+side,vel,power)
			_eject("Sill_"+side,vel,power)
	if damage>=1.0:
		for id: String in ["Bumper_R","Bumper_F","Hood","Hatch","Lights_R","Lights_F","Lights_Reverse","Door_R","Door_L","Mirror_L","Mirror_R","Spoiler","Panel_FL","Panel_RR","Panel_FR","Panel_RL","Rack","Glass_L","Glass_R","Glass_Back","Glass_F","Scoop","Vents","Step","Spare","Sill_L","Sill_R","Trim"]:
			_eject(id,vel,power)
		for k in 4:
			_eject("Wheel_"+TAGS[k],vel,power)
			hubs[k].visible = false
		nodes.Needle_RPM.visible=false
		nodes.Needle_Speed.visible=false
		mats.Graphite.albedo_color = Color("1f2023")
	customize(variant)
	light_state = -1

func restore() -> void:
	if batch:batch.separate(false)
	for n: String in nodes:
		nodes[n].mesh = originals[n]
		nodes[n].visible = true
		for k in fresh[n].size():nodes[n].set_surface_override_material(k,fresh[n][k])
	for hub in hubs:
		hub.visible = true
	WreckParts.dissolve(debris)
	lost.clear()
	bends.clear()
	strains.clear()
	damage = 0
	light_state = -1
	mats.Graphite.albedo_color = Color("17212c")
	customize(variant)

# Serializable, independent of body RIDs and import-time mesh references.
func snapshot() -> Dictionary:
	if damage<=.00001:return {}
	var folds: Array=[]
	for b: Dictionary in bends:
		folds.append([b.p.x,b.p.y,b.p.z,b.dir.x,b.dir.y,b.dir.z,b.r,b.d])
	return {"value":damage,"folds":folds,"lost":lost.keys(),"strains":strains.duplicate()}

func restore_state(data: Dictionary) -> void:
	restore()
	if data.is_empty():return
	if not (data.get("value") is float or data.get("value") is int):return
	damage=clampf(float(data.value),0.,1.)
	if batch:batch.separate(damage>0)
	if data.get("folds") is Array:
		for a: Variant in data.folds:
			if bends.size()>=12:break
			if not a is Array or a.size()!=8:continue
			var valid:=true
			for x: Variant in a:
				if not (x is float or x is int) or absf(float(x))>4.:
					valid=false
					break
			if valid:
				bends.append({"p":Vector3(a[0],a[1],a[2]),"dir":Vector3(a[3],a[4],a[5]).limit_length(),"r":clampf(a[6],.01,2.45),"d":clampf(a[7],0,.88)})
	if data.get("strains") is Dictionary:
		for k: String in ["Bumper_R","Bumper_F","Door_L","Door_R"]:
			var n: Variant=data.strains.get(k)
			if n is float or n is int:strains[k]=clampf(n,0.,150.)
	if data.get("lost") is Array:
		for id: Variant in data.lost:
			if id is String and nodes.has(id) and id not in ["Body","Roof","Interior","Steering","Needle_RPM","Needle_Speed"]:
				lost[id]=true
				nodes[id].visible=false
	for id: String in nodes:
		if lost.has(id):continue
		if (damage>=1. and id in ["Interior","Steering"]) or id in PANELS or id.begins_with("Glass_") or id.begins_with("Lights_") or id in ["Mirror_L","Mirror_R","Stripes"]:
			_deform(id)
	customize(variant)
	if damage>=1:
		for hub in hubs:hub.visible=false
		nodes.Needle_RPM.visible=false
		nodes.Needle_Speed.visible=false
		mats.Graphite.albedo_color=Color("1f2023")

	light_state=-1
