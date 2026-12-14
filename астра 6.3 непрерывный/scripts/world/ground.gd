class_name Landscape
extends Node3D

const N := 20
const CELL := 200.0
const SIDE := 80
const WIDTH := 1601
const UNIT := 2.5
var atlas: RoadAtlas
var material: ShaderMaterial
var sea_material: ShaderMaterial
var full_mesh: Dictionary = {}
var far_mesh: Dictionary = {}
var waiting: Dictionary = {}
var ready_tiles: Dictionary = {}
var active: Dictionary = {}
var pending: Array[Vector2i] = []
var sync := Mutex.new()
var last_cell := Vector2i(800,800)
var last_position := Vector3.ZERO
var active_radius := 2
var max_tiles := 0
var built := 0
var stitched := 0
var relief: PackedFloat32Array
var server_only := false

class TerrainBody:
	extends StaticBody3D
	var lots: PackedByteArray
	func surface_at(position: Vector3) -> int:
		var val:=lots[clampi(roundi((position.x+2000.)*.4),0,1600)+clampi(roundi((position.z+2000.)*.4),0,1600)*1601]
		if val>0:return 1 if val==255 else (2 if val>175 else 3)
		if position.y<5 or (position.x<-420 and position.z>352):
			return 5
		if position.y>180 or (position.x<0 and position.z<-420):
			return 3
		return 4

static func shader_mat(shader: Shader) -> ShaderMaterial:
	var paint:=ShaderMaterial.new()
	paint.shader=shader
	paint.set_shader_parameter("mineral",preload("res://art/mineral.png"))
	return paint

func setup(data: RoadAtlas,pos: Vector3,physics_only:=false) -> void:
	atlas=data
	relief=data.detail
	server_only=physics_only
	# One permanent, immutable Jolt height field keeps even teleports collision-safe.
	var heightfield:=HeightMapShape3D.new()
	heightfield.map_width=WIDTH
	heightfield.map_depth=WIDTH
	var values:=relief.duplicate()
	for j in values.size():
		values[j]/=UNIT
	heightfield.map_data=values
	var body:=TerrainBody.new()
	body.lots=FileAccess.get_file_as_bytes("res://data/world/lots.lfb")
	body.set_meta("surface",-1)
	body.collision_layer=1
	var collider:=CollisionShape3D.new()
	collider.shape=heightfield
	collider.scale=Vector3.ONE*UNIT
	body.add_child(collider)
	add_child(body)
	if server_only:
		return
	material=shader_mat(preload("res://shaders/fields.gdshader"))
	material.set_shader_parameter("lots",preload("res://art/lots.png"))
	sea_material=shader_mat(preload("res://shaders/sea.gdshader"))
	var ocean:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(14600,14600)
	ocean.mesh=plane
	ocean.material_override=sea_material
	ocean.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)
	for x in N:
		for z in N:
			var key:=Vector2i(x,z)
			far_mesh[key]=mount(key,make_tile(key,8),false)
	build_horizon()
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().has("--no-ridges"):add_relief_proxy(ocean)
	request(pos,true)
	pump()

func _exit_tree() -> void:
	for key: Vector2i in waiting:
		WorkerThreadPool.wait_for_task_completion(waiting[key])
	waiting.clear()

func point(ix: int,iz: int) -> float:
	return relief[clampi(ix,0,WIDTH-1)+clampi(iz,0,WIDTH-1)*WIDTH]

func make_tile(key: Vector2i,stride: int) -> Array:
	var count:=SIDE/stride+1
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var ix:=PackedInt32Array()
	v.resize(count*count)
	n.resize(count*count)
	ix.resize((count-1)*(count-1)*6)
	var k:=0
	for j in count:
		var z:=key.y*SIDE+j*stride
		for i in count:
			var x:=key.x*SIDE+i*stride
			var t:=i+j*count
			v[t]=Vector3((i*stride)*UNIT,point(x,z),j*stride*UNIT)
			n[t]=Vector3(point(x-1,z)-point(x+1,z),UNIT*2,point(x,z-1)-point(x,z+1)).normalized()
			if i+1<count and j+1<count:
				ix[k]=t
				ix[k+1]=t+1
				ix[k+2]=t+count
				ix[k+3]=t+count
				ix[k+4]=t+1
				ix[k+5]=t+count+1
				k+=6
	# Skirts hide changes in resolution at tile boundaries.
	var edge:=PackedInt32Array()
	for i in range(0,count-1):edge.append(i)
	for i in range(0,count-1):edge.append((i+1)*count-1)
	for i in range(0,count-1):edge.append(count*count-1-i)
	for i in range(0,count-1):edge.append((count-1-i)*count)
	for i in edge.size():
		var a:=edge[i]
		var b:=edge[(i+1)%edge.size()]
		var start:=v.size()
		v.append(v[a]-Vector3.UP*22)
		v.append(v[b]-Vector3.UP*22)
		n.append(n[a])
		n.append(n[b])
		ix.append_array(PackedInt32Array([a,start,b,b,start,start+1]))
	var arrays: Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=v
	arrays[Mesh.ARRAY_NORMAL]=n
	arrays[Mesh.ARRAY_INDEX]=ix
	return arrays

func mount(key: Vector2i,arrays: Array,high: bool) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	node.mesh=m
	node.name=("Near" if high else "Range")+"_%s_%s"%[key.x,key.y]
	node.material_override=material
	node.position=Vector3(-2000+key.x*CELL,0,-2000+key.y*CELL)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func add_relief_proxy(parent:Node3D) -> void:
	# Baked minimum heights account for coarse mesh interpolation.
	# Keep this independent of streamed detail and of all collision shapes.
	var h:=FileAccess.get_file_as_bytes("res://data/world/ridge.lfb").to_float32_array()
	var pts:=PackedVector3Array()
	var ix:=PackedInt32Array()
	pts.resize(h.size())
	for i in h.size():
		var x:=i%81
		var y:=i/81
		pts[i]=Vector3(50*x-2000,h[i],50*y-2000)
		if x<80 and y<80:ix.append_array(PackedInt32Array([i,i+1,i+81,i+81,i+1,i+82]))
	var occluder:=ArrayOccluder3D.new()
	occluder.set_arrays(pts,ix)
	var node:=OccluderInstance3D.new()
	node.name="Ridges"
	node.occluder=occluder
	parent.add_child(node)
	get_viewport().use_occlusion_culling=true

func build_horizon() -> void:
	var vs:=PackedVector3Array()
	var ns:=PackedVector3Array()
	var tris:=PackedInt32Array()
	var sides:=384
	for layer in 13:
		for i in sides:
			var t:=TAU*i/sides
			var a:=Vector2(cos(t),sin(t))
			var ledge:=a*(2000.0/maxf(absf(a.x),absf(a.y)))
			var ground:=atlas.height(ledge.x,ledge.y)
			var ridge:=absf(.49*sin(t*11+.37)+.64*sin(t*4+layer*.188)+.283*sin(t*39+layer*.75)+.117*cos(t*74)+.084*sin(t*129+.123*layer))
			var q:=ledge+a*(.12+pow(float(layer),1.31)*84.0)
			var weight:=smoothstep(0.,6.,float(layer))
			var h:=lerpf(ground,87.+ridge*(162.+238.*maxf(-a.y,0))+layer*8.,weight)
			var rim:=smoothstep(.54,.789,a.x)
			h=lerpf(h,lerpf(ground,-34.,smoothstep(0.,1.,float(layer)))+maxf(0,ridge-.891)*212*weight,rim)
			if layer==0:
				h-=16
			var k:=vs.size()
			vs.append(Vector3(q.x,h,q.y))
			ns.append(Vector3(-a.x,.78,-a.y).normalized())
			if layer<12:
				var next:=k-i+(i+1)%sides
				tris.append_array(PackedInt32Array([k,next,k+sides,k+sides,next,next+sides]))
	var arr: Array=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=vs
	arr[Mesh.ARRAY_NORMAL]=ns
	arr[Mesh.ARRAY_INDEX]=tris
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var node:=MeshInstance3D.new()
	node.mesh=m
	node.material_override=material
	node.cast_shadow=0
	add_child(node)

func _job(key: Vector2i) -> void:
	var result:=make_tile(key,1)
	sync.lock()
	ready_tiles[key]=result
	sync.unlock()

func request(pos: Vector3,immediate:=false) -> void:
	if server_only:
		return
	var center:=Vector2i(floori((pos.x+2000)/CELL),floori((pos.z+2000)/CELL))
	if center==last_cell and not immediate:
		return
	last_position=pos
	last_cell=center
	active.clear()
	pending.clear()
	for j in range(-active_radius,active_radius+1):
		for i in range(-active_radius,active_radius+1):
			var k:=center+Vector2i(i,j)
			if k.x<0 or k.y<0 or k.x>=N or k.y>=N:
				continue
			active[k]=true
			if full_mesh.has(k) or waiting.has(k):
				continue
			if immediate and abs(i)+abs(j)<2:
				full_mesh[k]=mount(k,make_tile(k,1),true)
				far_mesh[k].visible=false
			else:
				pending.append(k)
	pending.sort_custom(func(a: Vector2i,b: Vector2i):return a.distance_squared_to(center)<b.distance_squared_to(center))
	for k: Vector2i in full_mesh.keys():
		if not active.has(k):
			full_mesh[k].queue_free()
			full_mesh.erase(k)
			far_mesh[k].visible=true

func pump(quota:=2) -> void:
	if server_only:
		return
	var count:=0
	for k: Vector2i in waiting.keys():
		var id: int=waiting[k]
		if not WorkerThreadPool.is_task_completed(id):
			continue
		WorkerThreadPool.wait_for_task_completion(id)
		sync.lock()
		var complete: Array=ready_tiles[k]
		ready_tiles.erase(k)
		sync.unlock()
		waiting.erase(k)
		if active.has(k) and not full_mesh.has(k):
			full_mesh[k]=mount(k,complete,true)
			far_mesh[k].visible=false
			built+=1
			count+=1
		if count>=quota:
			break
	while not pending.is_empty() and waiting.size()<4:
		var k: Vector2i=pending.pop_front()
		if active.has(k) and not full_mesh.has(k) and not waiting.has(k):
			waiting[k]=WorkerThreadPool.add_task(_job.bind(k),false,"Terrain tile")
	max_tiles=maxi(max_tiles,full_mesh.size())
