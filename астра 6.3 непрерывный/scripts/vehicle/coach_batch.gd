extends MeshInstance3D
# Keep the originals in their local coordinate system, ready for the first
# strike. Only the undamaged, rigid, opaque panels share a single draw.
static var library:Dictionary={}
var paint:=ShaderMaterial.new()
var panels:=Node3D.new()

func create(key:String,parts:Dictionary) -> void:
	name="Intact"
	panels.name="IndividualPanels"
	get_parent().add_child(panels)
	var selected:Array[MeshInstance3D]=[]
	for id: String in parts:
		if id in ["Steering","Stripes"] or id.get_slice("_",0) in ["Glass","Wheel","Spokes","Aero","Disc","Needle"]:continue
		var node:MeshInstance3D=parts[id]
		selected.append(node)
		node.reparent(panels,false)
	if not library.has(key):library[key]=merge(selected)
	mesh=library[key]
	paint.shader=preload("res://shaders/coach.gdshader")
	material_override=paint
	separate(false)

func separate(broken:bool)->void:
	panels.visible=broken
	visible=not broken

func merge(parts:Array[MeshInstance3D])->ArrayMesh:
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var c:=PackedColorArray()
	var ix:=PackedInt32Array()
	var uv:=PackedVector2Array()
	var uv2:=PackedVector2Array()
	for item in parts:
		var xf:=item.transform
		for k in item.mesh.get_surface_count():
			var a:=item.mesh.surface_get_arrays(k)
			var mat:=item.get_active_material(k) as StandardMaterial3D
			var slot:=mat.resource_name
			var p:=Vector2(mat.roughness,mat.metallic)
			var code:=Vector2(float(slot=="Paint" or slot=="Fleet"),mat.emission_energy_multiplier if mat.emission_enabled else .0)
			if slot=="LED":code.y=-1
			elif slot=="Tail":code.y=-2
			elif slot=="Reverse":code.y=-3
			var col:=mat.albedo_color
			var start:=v.size()
			var positions:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
			for t in positions.size():
				v.append(xf*positions[t])
				n.append((xf.basis*normals[t]).normalized())
				c.append(col)
				uv.append(p)
				uv2.append(code)
			if a[Mesh.ARRAY_INDEX]!=null:
				for t in a[Mesh.ARRAY_INDEX]:ix.append(t+start)
			else:
				for t in positions.size():ix.append(t+start)
	var data:Array=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v
	data[Mesh.ARRAY_NORMAL]=n
	data[Mesh.ARRAY_COLOR]=c
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_TEX_UV2]=uv2
	data[Mesh.ARRAY_INDEX]=ix
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return result

func varnish(m:StandardMaterial3D)->void:
	paint.set_shader_parameter("paint",m.albedo_color)
	paint.set_shader_parameter("finish",Vector3(m.roughness,m.metallic,m.clearcoat if m.clearcoat_enabled else 0.))

func lamps(front:float,back:float,reverse:float)->void:
	paint.set_shader_parameter("lamps",Vector3(front,back,reverse))
