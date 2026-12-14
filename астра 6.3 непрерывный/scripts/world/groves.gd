class_name Groves
extends Node3D
# A coarse spatial index points into the already packed MultiMesh buffers.
# The render lists and collision sets are independent. Each group owns a shared
# render mesh. Only nearby groups can hold collision shapes or detailed leaves.
const BLOCK:=208.
const MAX_NEAR:=166.
class Item:
	var n: int
	var key: String
	var data: PackedFloat32Array
	var pos: Vector2
	var extent: float
	var near_m: float
	var far_m: float
	var rad: float
	var high: float
	var offset: int
	var id: int
	var detail: bool
	var target:=0
	var stage:=0
	var geometry: MultiMeshInstance3D
	var canopy: MultiMeshInstance3D
	var last_quality:=-1
	var body: StaticBody3D
	var weight:=0.
var models: Array[ArrayMesh]=[]
var proxies: Array[ArrayMesh]=[]
var paint:=ShaderMaterial.new()
var atlas: RoadAtlas
var art: ArtBank
var items: Array[Item]=[]
var blocks: Dictionary={}
var visible_set: Dictionary={}
var solids: Dictionary={}
var packed:=PackedByteArray()
var pending: Array[Item]=[]
var active_count:=0
var radius:=.0
var last:=Vector2(9999,9999)
var prev_collision:=Vector2(9999,9999)
var total:=0
var quality:=1
var tick:=0.
var max_active:=0
var max_solids:=0
var max_creates:=0
var packed_size:=0
var shadow_quality:=true
var last_stream_ms:=0.
var shape_bank: Dictionary={}

func setup(network: RoadAtlas,bank: ArtBank,where: Vector3,level: int) -> void:
	atlas=network
	art=bank
	paint.shader=preload("res://shaders/groves.gdshader")
	var index: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/world/groves.json"))
	packed=FileAccess.get_file_as_bytes("res://data/world/groves.lfb")
	total=index.total
	for key: Array in index.catalog:
		art.fades[key[0]]=maxf(key[2],key[3])
		var model:=art.packed(key[0],"nature","Detail")
		model.surface_set_material(0,paint)
		models.append(model)
		if key[3]>0:
			var far:=art.packed(key[0],"nature","Distance")
			far.surface_set_material(0,paint)
			proxies.append(far)
		else:proxies.append(model)
	for line: Array in index.clusters:
		var g:=Item.new()
		g.pos=Vector2(line[1],line[2])
		g.id=line[0]
		g.offset=line[4]
		g.n=line[3]
		var info: Array=index.catalog[g.id]
		g.key=info[0]
		g.extent=info[1]*.643
		g.near_m=info[2]
		g.far_m=info[3]
		g.rad=info[4]
		g.high=info[5]
		items.append(g)
		var block:=Vector2i((g.pos/BLOCK).floor())
		if not blocks.has(block):blocks[block]=[]
		blocks[block].append(g)
	set_quality(level)
	refresh(where,true)
	print("Habitat / ",total," placements, ",items.size()," clusters, ",visible_set.size()," resident / ",solids.size()," near solids")

func set_quality(level: int) -> void:
	quality=level
	shadow_quality=level>0
	radius=[.64,1.,1.34][quality]
	paint.set_shader_parameter("reach",radius)
	last=Vector2(9999,9999)

func update(dt: float,where: Vector3,wet: float,wind: float,level: int) -> void:
	paint.set_shader_parameter("wet",wet)
	paint.set_shader_parameter("breeze",wind)
	if level!=quality:set_quality(level)
	tick-=dt
	if tick<=0:
		tick=.096
		refresh(where)
	pump(7 if quality>0 else 5)

func refresh(where: Vector3,instant:=false) -> void:
	var p:=Vector2(where.x,where.z)
	if not instant and last.distance_squared_to(p)<11.*11.:return
	var start:=Time.get_ticks_usec()
	last=p
	for g in pending:g.target=0
	pending.clear()
	var wanted: Dictionary={}
	var close: Dictionary={}
	var cell:=Vector2i((p/BLOCK).floor())
	var search:=ceili((1390.*radius+232.)/BLOCK)
	for ix in range(cell.x-search,cell.x+search+1):
		for iz in range(cell.y-search,cell.y+search+1):
			var key:=Vector2i(ix,iz)
			if not blocks.has(key):continue
			for g: Item in blocks[key]:
				var sq:=g.pos.distance_squared_to(p)
				var far:=maxf(g.near_m,g.far_m)*radius+g.extent
				if g.rad>0 and sq<pow(95.+g.extent*1.14,2):
					close[g]=true
					if not solids.has(g):collision(g)
				if sq>(far+36.)*(far+36.):continue
				var dist:=sqrt(sq)-g.extent
				var lod:float=([.48,.627,.89][quality] if g.id<=11 else 1.)
				var threshold:=g.near_m*radius*lod+(15. if g.stage==2 else 0.)
				g.target=2 if g.far_m<=0 or dist<threshold else 1
				wanted[g]=true
				if g.target!=g.stage or g.last_quality!=quality:
					g.weight=dist
					pending.append(g)
	for g: Item in solids:
		if close.has(g):continue
		if is_instance_valid(g.body):g.body.queue_free()
		g.body=null
	solids=close
	for g: Item in visible_set.keys():
		if not wanted.has(g):
			g.geometry.queue_free()
			g.geometry=null
			g.canopy=null
			g.stage=0
			visible_set.erase(g)
			if not close.has(g):g.data.clear()
	pending.sort_custom(func(a: Item,b: Item):return a.weight>b.weight)
	if instant:pump(pending.size())
	last_stream_ms=(Time.get_ticks_usec()-start)/1000.
	max_solids=maxi(max_solids,solids.size())

func ensure(g: Item) -> void:
	if g.data.is_empty():
		g.data=packed.slice(g.offset,g.offset+g.n*48).to_float32_array()

func collision(g: Item) -> void:
	ensure(g)
	var body:=StaticBody3D.new()
	body.name=g.key+"Collisions"
	body.position=Vector3(g.pos.x,0,g.pos.y)
	body.collision_layer=2
	body.collision_mask=0
	for n in g.n:
		var i:=n*12
		var scale_x:=Vector2(g.data[i],g.data[i+2]).length()
		if g.id>=9 and g.id<=11 and scale_x<.546:continue
		var radius_m:=maxf(.14,snappedf(g.rad*scale_x,.06))
		var height:=maxf(.6,snappedf(g.data[i+5]*g.high,.2))
		var key:=Vector2i(roundi(radius_m*100),roundi(height*10))
		if not shape_bank.has(key):
			var shape:=CylinderShape3D.new()
			shape.radius=radius_m
			shape.height=height+.74
			shape_bank[key]=shape
		var origin:=Vector3(g.data[i+3],g.data[i+7]+height*.5-.37,g.data[i+11])
		var owner_id:=body.create_shape_owner(body)
		body.shape_owner_set_transform(owner_id,Transform3D(Basis.IDENTITY,origin))
		body.shape_owner_add_shape(owner_id,shape_bank[key])
	g.body=body
	add_child(body)

func pump(maximum: int) -> void:
	var amount:=mini(maximum,pending.size())
	for j in amount:
		var g: Item=pending.pop_back()
		var m: MultiMesh
		if g.stage==0:
			ensure(g)
			var node:=MultiMeshInstance3D.new()
			node.name=g.key+"Plot"
			node.position=Vector3(g.pos.x,0,g.pos.y)
			m=MultiMesh.new()
			m.transform_format=MultiMesh.TRANSFORM_3D
			m.use_custom_data=false
			m.instance_count=g.n
			m.buffer=g.data
			node.multimesh=m
			g.geometry=node
			add_child(node)
			visible_set[g]=true
		else:m=g.geometry.multimesh
		m.mesh=proxies[g.id] if g.target==1 else models[g.id]
		g.last_quality=quality
		var cast:=shadow_quality and g.target==2 and (g.id<=12 or g.id>=19)
		# On the middle setting, draw the Blender distance silhouettes
		# into shadow cascades instead of repeating all leaves and branches.
		var simple:=cast and quality==1 and g.id<=11
		if simple and not g.canopy:
			var shadows:=MultiMesh.new()
			shadows.transform_format=MultiMesh.TRANSFORM_3D
			shadows.mesh=proxies[g.id]
			shadows.instance_count=g.n
			shadows.buffer=g.data
			g.canopy=MultiMeshInstance3D.new()
			g.canopy.multimesh=shadows
			g.canopy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			g.geometry.add_child(g.canopy)
		if g.canopy:g.canopy.visible=simple
		g.geometry.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast and not simple else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.geometry.visibility_range_end=maxf(g.near_m,g.far_m)*radius+g.extent+48.
		g.geometry.visibility_range_end_margin=17.
		g.stage=g.target
	active_count=visible_set.size()
	max_active=maxi(max_active,active_count)
	max_creates=maxi(max_creates,amount)

