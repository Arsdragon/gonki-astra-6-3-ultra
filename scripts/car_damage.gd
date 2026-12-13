extends Node3D

# State is shared by the rewind samples until the next impact. Never mutate
# arrays/dictionaries in an existing sample, even when repairing the vehicle.
const METAL := preload("res://scripts/crush.gdshader")
const GLASS := preload("res://scripts/cracked_glass.gdshader")
const FX := preload("res://scripts/crash_fx.gd")
const AXES := [Vector3.BACK,Vector3.FORWARD,Vector3.RIGHT,Vector3.LEFT,Vector3.DOWN]
var car: RigidBody3D
var view: Node3D
var fx := FX.new()
var state := {}
var parts := {}
var skins := {}
var detached := {}
var sources := {}
var debris: Array[RigidBody3D] = []
static var _requested_pipelines := false
var _dirty := false
var _pending: Array = []
var _rng := RandomNumberGenerator.new()

func setup(model: Node3D, vehicle: RigidBody3D) -> void:
	view = model
	car = vehicle
	_rng.seed = 147 + car.index
	for piece: MeshInstance3D in view.body.find_children("*","MeshInstance3D",true,false):
		var key := String(piece.name).rsplit("_",true,1)[0].trim_prefix("Break_")
		if key.begins_with("Wheel_") or key.begins_with("Disc_") or key.begins_with("Needle") or key=="Steering":
			continue
		parts[key] = piece
		piece.extra_cull_margin = 1.0
	add_child(fx)
	fx.setup(car)
	car.crashed.connect(_hit)
	car.repaired.connect(_repair)
	_repair()
	if not _requested_pipelines and RenderingServer.get_current_rendering_method()=="forward_plus" and DisplayServer.get_name()!="headless":
		_requested_pipelines=true
		_prepare_pipelines()

func _prepare_pipelines() -> void:
	# Forward+ queues pipeline preparation when a mesh enters the scenario.
	# Submit the two body shaders while the world loads. Layer zero is invisible
	# to all cameras. Reuse the actual vertex layouts and release after startup.
	for key in ["Body","Glass"]:
		var mesh := MeshInstance3D.new()
		mesh.layers = 0
		mesh.mesh = parts[key].mesh
		var mat := ShaderMaterial.new()
		mat.shader = METAL if key=="Body" else GLASS
		mat.set_shader_parameter("dimensions",car.spec.dimensions)
		mesh.material_override = mat
		add_child(mesh)
		get_tree().create_timer(3.,false).timeout.connect(mesh.queue_free)

func clear_effects() -> void:
	for body in debris:
		if is_instance_valid(body):
			body.queue_free()
	debris.clear()
	_pending.clear()
	fx.clear()

func _repair() -> void:
	clear_effects()
	var dents := PackedVector4Array()
	dents.resize(5)
	state = {"damage":0.0, "wheels":0, "zones":car.zones.duplicate(), "dents":dents, "lost":{}}
	_sync(false)

func restore(sample: Dictionary) -> void:
	if is_same(sample,state):
		return
	state = sample
	car.damage = state.damage
	car.zones = state.zones.duplicate()
	car.lost_wheels = state.wheels
	_sync(false)

func _hit(point: Vector3, normal: Vector3, severity: float, zone: int) -> void:
	var dents: PackedVector4Array = state.dents.duplicate()
	var last := dents[zone]
	var center := Vector3(last.x,last.y,last.z).lerp(point,severity*1.55/(last.w+severity*1.55))
	# Project onto the contact face. Jolt points can be slightly behind the skin.
	var s: Vector3 = car.spec.dimensions
	if zone < 2:
		center.z = (-1.0 if zone==0 else 1.0)*s.z*.48
	elif zone < 4:
		center.x = (-1.0 if zone==2 else 1.0)*s.x*.48
	else:
		center.y = s.y*.97
	dents[zone] = Vector4(center.x,center.y,center.z,car.zones[zone])
	var lost: Dictionary = state.lost.duplicate()
	# Near-side fittings fail first. Lost parts never reattach on a later hit.
	var f: float = car.zones[0]
	var r: float = car.zones[1]
	var top: float = car.zones[4]
	if f>.36: lost.BumperF=true
	if r>.36: lost.BumperR=true
	if f>.64: lost.Hood=true
	if r>.68: lost.Deck=true
	if r>.48 or top>.58: lost.Wing=true
	if car.damage>=.61 or top>.37: lost.Glass=true
	for i in 2:
		var side := "L" if i==0 else "R"
		var sign_x := -1.0 if i==0 else 1.0
		var side_hit: float = car.zones[i+2]
		var df := f*(1.0 if sign_x*dents[0].x>=-.025 else .38)
		var dr := r*(1.0 if sign_x*dents[1].x>=-.025 else .38)
		var dz := dents[i+2].z
		if side_hit>.14 or df>.69 or top>.52: lost["Mirror"+side]=true
		if side_hit>.42: lost["Skirt"+side]=true
		if df>.22 or f>.49 or (side_hit>.3 and dz<-.66) or (f>.36 and car.index in [2,6,7,8,9]):
			lost["LampF"+side]=true
		if dr>.22 or r>.49 or (side_hit>.3 and dz>.66) or (r>.36 and car.index in [7,8]):
			lost["LampR"+side]=true
		if dr>.51 or r>.79: lost["Exhaust"+side]=true
	if car.wrecked:
		for key in parts:
			if String(parts[key].name).begins_with("Break_") or key=="Glass":
				lost[key] = true
	state = {"damage":car.damage, "wheels":car.lost_wheels, "zones":car.zones.duplicate(), "dents":dents, "lost":lost}
	_pending.append([point,normal,severity,zone])
	# Rigid bodies can only be created after the physics server has finished.
	if _pending.size()==1:
		_flush.call_deferred()

func _flush() -> void:
	if _pending.is_empty(): return
	_sync(true)
	for h in _pending:
		fx.hit(h[0],h[1],h[2],h[3])
	_pending.clear()

func missing(key: String) -> bool:
	return state.lost.has(key) and parts.has(key)

func stripes() -> void:
	for key in ["Stripes","StripesRear","StripesRoof"]:
		if parts.has(key):
			var off: bool = (key=="Stripes" and missing("Hood")) or (key=="StripesRear" and missing("Deck"))
			parts[key].visible = car.custom.stripes and not off and not car.wrecked

func _sync(eject: bool) -> void:
	for i in 4:
		var keep: bool = (car.lost_wheels & (1<<i)) == 0
		if eject and not keep and view.wheels[i].visible:
			_throw(view.wheels[i],true)
		view.wheels[i].visible = keep
		view.discs[i].visible = keep
	for key in parts:
		if key.begins_with("Stripes"): continue
		var panel: MeshInstance3D = parts[key]
		if eject and state.lost.has(key) and panel.visible and key!="Glass":
			_throw(panel,false)
		panel.visible = not state.lost.has(key)
	stripes()
	_apply_skins()
	view._state = -1
	view.refresh()

func _apply_skins() -> void:
	var bent: bool = state.damage>0
	if bent!=_dirty:
		_dirty = bent
		for key in parts:
			var panel: MeshInstance3D = parts[key]
			if not sources.has(panel):
				var materials: Array = []
				for j in panel.mesh.get_surface_count():
					materials.append(panel.get_active_material(j))
				sources[panel] = materials
			for j in panel.mesh.get_surface_count():
				var src: StandardMaterial3D = sources[panel][j]
				if not src: continue
				if bent and not skins.has(src):
					var mat := ShaderMaterial.new()
					mat.shader = GLASS if src.resource_name.begins_with("Glass") else METAL
					mat.set_shader_parameter("dimensions",car.spec.dimensions)
					skins[src] = mat
				panel.set_surface_override_material(j,skins[src] if bent else src)
	if bent:
		var dents := PackedVector4Array()
		var inward := PackedVector4Array()
		dents.resize(5)
		inward.resize(5)
		var count := 0
		for zone in 5:
			var q: float = state.dents[zone].w
			if q<.001: continue
			var n: Vector3 = AXES[zone]
			dents[count] = state.dents[zone]
			inward[count] = Vector4(n.x,n.y,n.z,pow(q,.74))
			count += 1
		for mat: ShaderMaterial in skins.values():
			mat.set_shader_parameter("dents",dents)
			mat.set_shader_parameter("inward",inward)
			mat.set_shader_parameter("hit_count",count)
			mat.set_shader_parameter("damage",state.damage)
			mat.set_shader_parameter("wreck",float(car.wrecked))
		sync_paint()

func sync_paint() -> void:
	if not _dirty: return
	for src: StandardMaterial3D in skins:
		var mat: ShaderMaterial = skins[src]
		mat.set_shader_parameter("tint",src.albedo_color)
		if mat.shader == GLASS: continue
		mat.set_shader_parameter("rough",src.roughness)
		mat.set_shader_parameter("metal",src.metallic)
		mat.set_shader_parameter("coat",src.clearcoat if src.clearcoat_enabled else 0.0)
		if src.emission_enabled:
			var c := src.emission.srgb_to_linear()
			mat.set_shader_parameter("glow",Vector3(c.r,c.g,c.b)*src.emission_energy_multiplier)

func _copy_mesh(body: RigidBody3D, original: MeshInstance3D, offset: Vector3) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = original.mesh
	piece.position = -offset
	piece.scale = original.scale
	for j in piece.mesh.get_surface_count():
		var mat: StandardMaterial3D = sources[original][j] if sources.has(original) else original.get_active_material(j)
		if mat:
			var key := [mat,mat.albedo_color,mat.metallic,mat.roughness]
			if not detached.has(key):
				var loose: StandardMaterial3D = mat.duplicate()
				loose.emission_enabled = false
				loose.cull_mode = BaseMaterial3D.CULL_DISABLED
				detached[key] = loose
			piece.set_surface_override_material(j,detached[key])
	body.add_child(piece)

func _throw(panel: MeshInstance3D, wheel: bool) -> void:
	var box := panel.mesh.get_aabb()
	var center := box.get_center()*panel.scale
	var body := RigidBody3D.new()
	body.top_level = true
	body.collision_layer = 8
	body.collision_mask = 1
	body.mass = 19.0 if wheel else clampf(box.get_volume()*40.0,1.0,14.0)
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.bounce = .53 if wheel else .28
	body.physics_material_override.friction = .62
	body.continuous_cd = true
	var collision := CollisionShape3D.new()
	if wheel:
		var tire := CylinderShape3D.new()
		tire.radius = car.spec.radius
		tire.height = box.size.x
		collision.shape = tire
		collision.rotation.z = PI*.5
	else:
		var hull := BoxShape3D.new()
		hull.size = (box.size*.87).max(Vector3.ONE*.06)
		collision.shape = hull
	body.add_child(collision)
	_copy_mesh(body,panel,center)
	if car.custom.stripes:
		if panel==parts.get("Hood"): _copy_mesh(body,parts.Stripes,center)
		if panel==parts.get("Deck") and parts.has("StripesRear"): _copy_mesh(body,parts.StripesRear,center)
	add_child(body)
	var basis_world := panel.global_basis.orthonormalized()
	var pos := panel.global_position+basis_world*center
	var here := car.to_local(pos)
	var away := Vector3(here.x*2.4,0,here.z*.56).normalized()
	var hit: Array = _pending[-1]
	var normal: Vector3 = hit[1]
	var power: float = maxf(hit[2],.57 if car.wrecked else .14)
	# A wall redirects panels away from the contact, with a slight lateral bias.
	if away.dot(normal)<-.45:
		away = away.slide(normal) + normal*.34 + Vector3(signf(here.x+.01),0,0)*.66
	away = (car.global_basis*away).normalized()
	body.global_transform = Transform3D(basis_world,pos+Vector3.UP*.075)
	body.linear_velocity = car.linear_velocity.limit_length(30.0)*.73 + away*(_rng.randf_range(2.,5.)+3.*power) + Vector3.UP*(_rng.randf_range(1.7,3.6)+3.2*power)
	body.angular_velocity = Vector3(_rng.randf_range(-7.,7.),_rng.randf_range(-5.,5.),_rng.randf_range(-7.,7.))
	if wheel:
		body.angular_velocity += basis_world.x*-12.0
	debris.append(body)
	# At most one rigid body per lost part, released together on repair or rewind.
	get_tree().create_timer(12.0,false).timeout.connect(_expire.bind(weakref(body)))

func _expire(ref: WeakRef) -> void:
	var body = ref.get_ref()
	if is_instance_valid(body):
		debris.erase(body)
		body.queue_free()
