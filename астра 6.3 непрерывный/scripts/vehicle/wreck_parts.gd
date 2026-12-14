extends RefCounted
# Dynamic bodies for dislodged panels. Body origin is the centre of the
# deformed AABB, independent of the original pivot of the Blender object.
const LIMIT:=32

static func copy_part(source: MeshInstance3D, anchor: Node3D, center: Vector3, basis:=Basis.IDENTITY) -> void:
	var child:=MeshInstance3D.new()
	child.mesh=source.mesh
	child.transform=Transform3D(basis,-center)
	for k in child.mesh.get_surface_count():
		var surf:=source.get_active_material(k)
		if not surf:continue
		# Material copies insulate a loose panel from painting, brake lights,
		# cosmetic changes and the progressive darkening of the wreck.
		var mat:=surf.duplicate() as Material
		if mat is StandardMaterial3D:
			mat.emission_enabled=false
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		child.set_surface_override_material(k,mat)
	anchor.add_child(child)

static func fly(shell: Node3D,id: String,velocity: Vector3,power: float) -> void:
	var source: MeshInstance3D=shell.nodes[id]
	var xf:=source.global_transform
	var bb:=source.get_aabb()
	var center:=bb.get_center()
	var wheel:=id.begins_with("Wheel_")
	var rng: RandomNumberGenerator=shell.rng
	var wreck:=RigidBody3D.new()
	wreck.name="Loose_"+id
	wreck.mass=22.3 if wheel else (4.2 if id.begins_with("Lights") else 12.0)
	wreck.collision_layer=16
	wreck.collision_mask=3
	wreck.continuous_cd=true
	wreck.physics_material_override=PhysicsMaterial.new()
	wreck.physics_material_override.bounce=.29 if wheel else .19
	wreck.physics_material_override.friction=.78 if wheel else .53
	var shape:=CollisionShape3D.new()
	var anchor:=Node3D.new()
	wreck.add_child(anchor)
	copy_part(source,anchor,center)
	if wheel:
		var tire:=CylinderShape3D.new()
		tire.radius=shell.car.radius
		tire.height=bb.size.x
		shape.shape=tire
		shape.rotation.z=PI*.5
		var tag:=id.right(2)
		for type: String in ["Spokes_","Aero_","Disc_"]:
			var piece: MeshInstance3D=shell.nodes[type+tag]
			if piece.visible:copy_part(piece,anchor,center,xf.basis.inverse()*piece.global_basis)
	else:
		var collider:=BoxShape3D.new()
		collider.size=bb.size.max(Vector3.ONE*.052)
		shape.shape=collider
	wreck.add_child(shape)
	shell.get_parent().get_parent().add_child(wreck)
	wreck.global_transform=Transform3D(xf.basis,xf*center+Vector3.UP*.107)
	var outward: Vector3=((xf*center)-shell.global_position).normalized()
	var heaviness:=.71 if wheel else (1.151 if id.begins_with("Lights") else 1.)
	var spread:=Vector3(rng.randf_range(-.43,.43),rng.randf_range(.41,1.069),rng.randf_range(-.46,.46))
	# Free panels keep some momentum from the initial impact and scatter.
	wreck.linear_velocity=velocity*.565+(outward+spread)*clampf(power*.254,2.4,9.2)*heaviness
	wreck.angular_velocity=Vector3(rng.randf_range(-11,11),rng.randf_range(-7,7),rng.randf_range(-9,9))
	var debris: Array[RigidBody3D]=shell.debris
	for x in range(debris.size()-1,-1,-1):
		if not is_instance_valid(debris[x]):debris.remove_at(x)
	debris.append(wreck)
	while debris.size()>LIMIT:
		var first: RigidBody3D=debris.pop_front()
		if is_instance_valid(first):first.queue_free()
	var tween:=wreck.create_tween()
	tween.tween_interval(13.6+rng.randf_range(-.51,.65))
	tween.tween_property(anchor,"scale",Vector3.ONE*.002,.66)
	tween.tween_callback(wreck.queue_free)

static func dissolve(debris: Array[RigidBody3D]) -> void:
	for chunk in debris:
		if is_instance_valid(chunk):chunk.queue_free()
	debris.clear()

