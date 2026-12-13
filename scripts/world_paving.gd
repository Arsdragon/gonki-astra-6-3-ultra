extends RefCounted

const BATCH := 120
var mat := ShaderMaterial.new()
var stone := StandardMaterial3D.new()
var walls := PackedVector3Array()
var shell := PackedVector3Array()
var ground := PackedVector3Array()
var tunnel_light := PackedVector3Array()

func build(world:Node3D,grit:Texture2D) -> void:
	mat.shader = preload("res://scripts/world_asphalt.gdshader")
	mat.set_shader_parameter("grit",grit)
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	stone.albedo_color = Color("81766d")
	var parent := Node3D.new()
	parent.name = "Highways"
	world.add_child(parent)
	for r in world.roads.size():
		var road: Dictionary = world.roads[r]
		var p: PackedVector3Array = road.points
		for start in range(0,p.size()-1,BATCH):
			_strip(parent,road,r,start,mini(p.size()-1,start+BATCH))
	_physics(parent,ground)
	_physics(parent,walls)
	_geometry(parent,shell,stone)
	var light := StandardMaterial3D.new()
	light.cull_mode = BaseMaterial3D.CULL_DISABLED
	light.albedo_color = Color("ffe2a6")
	light.emission_enabled = true
	light.emission = light.albedo_color
	light.emission_energy_multiplier = 4.0
	_geometry(parent,tunnel_light,light)
	ground.clear()
	walls.clear()
	shell.clear()
	tunnel_light.clear()

func _strip(parent:Node3D,road:Dictionary,r:int,start:int,stop:int) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var indices := PackedInt32Array()
	var p: PackedVector3Array = road.points
	var side: PackedVector3Array = road.side
	var half: float = road.width*0.5
	for i in range(start,stop+1):
		var pos := p[i]
		var apron:float = road.apron[i]
		var flag:int = road.flags[i]
		var toward := (p[mini(i+1,p.size()-1)]-p[maxi(0,i-1)]).normalized()
		var normal := side[i].cross(toward).normalized()
		var road_type := 0
		if flag==1:
			road_type = 1
		elif road.surface=="dirt":
			road_type = 2
		elif road.surface=="gravel":
			road_type = 3
		var lighting := 0.36 if flag==2 else 1.0
		# Depth order at paved intersections, independent of mesh submission order.
		var offset := Vector3.DOWN*0.004*float(r)*(1.0-smoothstep(10,18,apron))
		var j := verts.size()
		for signum in [-1,1]:
			verts.append(pos+side[i]*half*signum+offset)
			normals.append(normal)
			colors.append(Color(apron*0.01,lighting,1,1))
			uv.append(Vector2(half*signum,road.km[i]))
			uv2.append(Vector2(half,road_type))
		if i==stop:
			continue
		indices.append_array(PackedInt32Array([j,j+2,j+1,j+1,j+2,j+3]))
		var next := p[i+1]
		var a := side[i]*half
		var b := side[i+1]*half
		_quad(ground,pos-a,next-b,next+b,pos+a)
		for signum:int in [-1,1]:
			var v := pos+a*signum
			var w := next+b*signum
			var drop := Vector3.DOWN*(1.25 if flag==1 else 0.28)
			_quad(shell,v,w,w+drop,v+drop)
			if flag==1 or (pos.z< -740 and apron>30 and absf(side[i].y)>0.016):
				_quad(walls,v,w,w+Vector3.UP*0.92,v+Vector3.UP*0.92)
			if flag==2:
				var high := Vector3.UP*7.9
				var s:Vector3 = pos+side[i]*signum*7.96
				var t:Vector3 = next+side[i+1]*signum*7.96
				_quad(shell,s+Vector3.DOWN,t+Vector3.DOWN,t+high,s+high)
				_quad(walls,s,t,t+high,s+high)
				_quad(shell,s+high,t+high,next+high,pos+high)
				_quad(walls,s+high,t+high,next+high,pos+high)
				_quad(shell,s+high,t+high,next+Vector3.UP*13,pos+Vector3.UP*13)
				for band in [1.0,6.85]:
					var d:Vector3 = Vector3.UP*band-side[i]*0.055*signum
					var e:Vector3 = Vector3.UP*band-side[i+1]*0.055*signum
					if band<2 or i%3!=0:
						_quad(tunnel_light,s+d,t+e,t+e+Vector3.UP*0.11,s+d+Vector3.UP*0.11)
		if flag==1:
			var drop := Vector3.DOWN*1.25
			_quad(shell,pos-a+drop,pos+a+drop,next+b+drop,next-b+drop)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 1450
	parent.add_child(node)

static func _quad(arr:PackedVector3Array,a:Vector3,b:Vector3,c:Vector3,d:Vector3) -> void:
	arr.append(a)
	arr.append(b)
	arr.append(c)
	arr.append(a)
	arr.append(c)
	arr.append(d)

static func _physics(parent:Node3D,vertices:PackedVector3Array) -> void:
	if vertices.is_empty():
		return
	var body := StaticBody3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(vertices)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

static func _geometry(parent:Node3D,vertices:PackedVector3Array,material:Material) -> void:
	if vertices.is_empty():
		return
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	builder.set_smooth_group(-1)
	for v in vertices:
		builder.add_vertex(v)
	builder.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = builder.commit()
	node.material_override = material
	parent.add_child(node)
