class_name Roadworks
extends Node3D

var atlas: RoadAtlas
var material: ShaderMaterial
var rock: StandardMaterial3D
var cement: StandardMaterial3D
var steel: StandardMaterial3D
var stripe: StandardMaterial3D
var active_lamps: Array[Vector3] = []
var bridge_ends: Array[Transform3D] = []
var portals: Array[Transform3D] = []
var guard_transforms: Array[Transform3D] = []
var structure_materials: Array[Material] = []
var dry_run := false
var driveways: Array=[]
var ramp_positions: Array[Transform3D] = []
var decks: Dictionary = {}
var protected_faces:=PackedVector3Array()
var structure_geo: Array = []
var chunk_count:=0

static func solid(rgb: String,roughness:=.83) -> StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(rgb)
	mat.roughness=roughness
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	return mat

func setup(data: RoadAtlas,physics_only:=false) -> void:
	atlas=data
	dry_run=physics_only
	if not dry_run:
		material=Landscape.shader_mat(preload("res://shaders/road.gdshader"))
		rock=solid("494f55")
		cement=solid("acada7")
		steel=solid("415462",.49)
		stripe=solid("ffd263")
		stripe.emission_enabled=true
		stripe.emission=Color("ffcf71")
		stripe.emission_energy_multiplier=1.75
		structure_materials=[rock,cement,steel,stripe,Landscape.shader_mat(preload("res://shaders/fields.gdshader"))]
	for i in 4:
		decks[i]=PackedVector3Array()
	for n in atlas.roads.size():
		var r:=atlas.roads[n]
		for start in range(0,r.num-1,64):
			draw_piece(n,start,mini(r.num-1,start+64))
	for i: int in decks:
		build_collider(decks[i],1,i)
	decks.clear()
	build_collider(protected_faces,2,-1)
	protected_faces.clear()
	print("Roadworks / ",chunk_count," batches / ",portals.size()," portals / ",guard_transforms.size()," guard segments")

func build_collider(faces: PackedVector3Array,layer: int,surf: int) -> void:
	if faces.is_empty():
		return
	var shape:=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(faces)
	var body:=StaticBody3D.new()
	body.name="Layer%d_surface%d"%[layer,surf]
	body.collision_layer=layer
	body.collision_mask=0
	body.set_meta(&"surface",surf)
	var c:=CollisionShape3D.new()
	c.shape=shape
	body.add_child(c)
	add_child(body)

static func add_quad(faces: PackedVector3Array,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	faces.append(a)
	faces.append(b)
	faces.append(d)
	faces.append(d)
	faces.append(b)
	faces.append(c)

func structure_quad(idx: int,a: Vector3,b: Vector3,c: Vector3,d: Vector3,collision:=false) -> void:
	if not dry_run:
		add_quad(structure_geo[idx],a,b,c,d)
	if collision:
		add_quad(protected_faces,a,b,c,d)

func add_structure() -> void:
	if dry_run:
		return
	var m:=ArrayMesh.new()
	for index in 5:
		var v: PackedVector3Array=structure_geo[index]
		if v.is_empty():
			continue
		var normals:=PackedVector3Array()
		normals.resize(v.size())
		for k in range(0,v.size(),3):
			var normal:=(v[k+2]-v[k]).cross(v[k+1]-v[k]).normalized()
			normals[k]=normal
			normals[k+1]=normal
			normals[k+2]=normal
		var arrays: Array=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=v
		arrays[Mesh.ARRAY_NORMAL]=normals
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		m.surface_set_material(m.get_surface_count()-1,structure_materials[index])
	if m.get_surface_count()>0:
		var item:=MeshInstance3D.new()
		item.mesh=m
		add_child(item)

func draw_piece(n: int,start: int,end: int) -> void:
	var r:=atlas.roads[n]
	var pos:=PackedVector3Array()
	var norm:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var attrs:=PackedVector2Array()
	var color:=PackedColorArray()
	var indices:=PackedInt32Array()
	var across: Array=[-1.062,-1.0,-.866,.866,1.0,1.062]
	var span:=across.size()
	structure_geo=[PackedVector3Array(),PackedVector3Array(),PackedVector3Array(),PackedVector3Array(),PackedVector3Array()]
	for i in range(start,end+1):
		var p:=r.points[i]
		var right:=r.side[i]
		var fwd:=(r.points[mini(i+1,r.num-1)]-r.points[maxi(0,i-1)]).normalized()
		var up:=right.cross(fwd).normalized()
		var half:=r.widths[i]
		var kind:=1 if r.structure[i]!=0 else r.kind
		var lift:=(.0028*(atlas.roads.size()-n))*maxf(0.,1.-r.crossing[i]*.0125)
		if not dry_run:
			for edge: float in across:
				var drop:=(1.57 if absf(edge)>1.01 else 0.0)
				pos.append(p+right*edge*half+Vector3.UP*(lift-drop))
				norm.append(up)
				uv.append(Vector2(edge*half,r.distances[i]))
				attrs.append(Vector2(half,kind))
				color.append(Color(clampf(r.crossing[i]/19,0,1),clampf(absf(r.curve[i])*206,0,1),float(r.structure[i]==2),1))
			if i<end:
				for j in span-1:
					var a:=(i-start)*span+j
					indices.append_array(PackedInt32Array([a,a+span,a+1,a+1,a+span,a+span+1]))
		if i>=end:
			continue
		var next:=r.points[i+1]
		var other:=r.side[i+1]
		var hw:=r.widths[i+1]
		add_quad(decks[kind],p-right*half,next-other*hw,next+other*hw,p+right*half)
		if r.structure[i]==1:
			if i==0 or r.structure[i-1]!=1:
				bridge_ends.append(r.at(r.distances[i]))
			bridge_geo(r,i,p,right,half,next,other,hw)
		elif r.structure[i]==2:
			tunnel_geo(r,i,p,right,half,next,other,hw)
		if r.crossing[i]>22 and r.structure[i]!=2:
			for s: int in [-1,1]:
				var guard:=r.structure[i]==1
				if not guard and r.kind==0:
					var edge_point:=p+right*s*(half+4.)
					guard = (p.y-atlas.height(edge_point.x,edge_point.z)>2.53 or (absf(r.curve[i])>.007 and s*signf(r.curve[i])<0)) and r.crossing[i]>30
				if guard and r.structure[i]==0:
					for cut: Array in driveways:
						if n==int(cut[0]) and s==int(cut[2]) and absf(r.distances[i]-float(cut[1]))<float(cut[3]):
							guard=false
							break
				if guard:
					var side: float=half-.277
					var a:=p+right*side*s
					var b:=next+other*(hw-.277)*s
					var ab:=b-a
					if ab.length()<.01:continue
					var frame:=Transform3D(Basis.looking_at(ab.normalized(),up),.5*(a+b))
					frame.basis = frame.basis.scaled_local(Vector3(1,1,ab.length()/4.0))
					guard_transforms.append(frame)
					add_quad(protected_faces,a-Vector3.UP*.48,a+Vector3.UP*.83,b+Vector3.UP*.83,b-Vector3.UP*.48)
	if not dry_run:
		var arrays: Array=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=pos
		arrays[Mesh.ARRAY_NORMAL]=norm
		arrays[Mesh.ARRAY_TEX_UV]=uv
		arrays[Mesh.ARRAY_TEX_UV2]=attrs
		arrays[Mesh.ARRAY_COLOR]=color
		arrays[Mesh.ARRAY_INDEX]=indices
		var m:=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var segment:=MeshInstance3D.new()
		segment.mesh=m
		segment.material_override=material
		segment.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		segment.visibility_range_end=1730
		add_child(segment)
		add_structure()
	chunk_count+=1

func bridge_geo(r: RoadAtlas.Road,i: int,p: Vector3,right: Vector3,w: float,q: Vector3,other: Vector3,h: float) -> void:
	for s: int in [-1,1]:
		var a:=p+right*w*s
		var b:=q+other*h*s
		structure_quad(1,a+Vector3.UP*.119,b+Vector3.UP*.119,b+Vector3.DOWN*1.639,a+Vector3.DOWN*1.639)
		structure_quad(2,a+Vector3.DOWN*.304,b+Vector3.DOWN*.304,b+Vector3.DOWN*.78,a+Vector3.DOWN*.78)
		structure_quad(1,a+Vector3.UP*.125-right*.28*s,b+Vector3.UP*.125-other*.28*s,b+Vector3.UP*.125,a+Vector3.UP*.125)
	structure_quad(0,p-right*w+Vector3.DOWN*1.639,p+right*w+Vector3.DOWN*1.639,q+other*h+Vector3.DOWN*1.639,q-other*h+Vector3.DOWN*1.639)
	if i%10==0:
		var dir:=(q-p).normalized()
		for s: int in [-1,1]:
			var base:=p+right*float(s)*w*.583
			var feet:=base+Vector3.DOWN*maxf(4.0,base.y-atlas.height(base.x,base.z)+3.0)
			var side:=right*1.17
			var forward:=dir*.971
			var corners: Array[Vector3]=[-side-forward,side-forward,side+forward,-side+forward]
			for j in 4:
				var a:=corners[j]
				var b:=corners[(j+1)%4]
				structure_quad(1,base+a+Vector3.DOWN*.6,base+b+Vector3.DOWN*.6,feet+b,feet+a,true)

func tunnel_geo(r: RoadAtlas.Road,i: int,p: Vector3,right: Vector3,w: float,q: Vector3,other: Vector3,h: float) -> void:
	if i==0 or r.structure[i-1]!=2:
		portals.append(r.at(r.distances[i]))
		var stop:=i+1
		while stop<r.num-1 and r.structure[stop]==2:stop+=1
		ridge(r,i,stop)
	if r.structure[i+1]!=2:
		portals.append(r.at(r.distances[i+1],-1))
	for s: int in [-1,1]:
		var a:=p+right*(w-.16)*s
		var b:=q+other*(h-.16)*s
		structure_quad(1,a-Vector3.UP,a+Vector3.UP*2.43,b+Vector3.UP*2.43,b-Vector3.UP,true)
		structure_quad(2,a-right*.04*s+Vector3.UP*.24,b-other*.04*s+Vector3.UP*.24,b-other*.04*s+Vector3.UP*.87,a-right*.04*s+Vector3.UP*.87)
		structure_quad(3,a-right*.05*s+Vector3.UP*.895,b-other*.05*s+Vector3.UP*.895,b-other*.05*s+Vector3.UP*.97,a-right*.05*s+Vector3.UP*.97)
	for j in 12:
		var a:=PI*j/12
		var b:=PI*(j+1)/12
		var a0:=p+right*(w-.16)*cos(a)+Vector3.UP*(2.43+sin(a)*4.22)
		var a1:=q+other*(h-.16)*cos(a)+Vector3.UP*(2.43+sin(a)*4.22)
		var b0:=p+right*(w-.16)*cos(b)+Vector3.UP*(2.43+sin(b)*4.22)
		var b1:=q+other*(h-.16)*cos(b)+Vector3.UP*(2.43+sin(b)*4.22)
		structure_quad(2 if i%4==0 else 0,a0,a1,b1,b0,true)
		if (j==2 or j==9) and i%3==0:
			structure_quad(3,a0+Vector3.DOWN*.044,a1+Vector3.DOWN*.044,a1.lerp(b1,.27)+Vector3.DOWN*.044,a0.lerp(b0,.27)+Vector3.DOWN*.044)
	if i%6==0:
		active_lamps.append(p+Vector3.UP*4.97)

# One roof per bore, drawn and collidable on both sides. The ends meet the
# precise section of the concrete shell, the margins overlap the heightfield.
func ridge(r: RoadAtlas.Road,begin: int,stop: int) -> void:
	var last:=PackedVector3Array()
	for i in range(begin,stop+1):
		var origin:=r.points[i]
		var along:=minf(r.distances[stop]-r.distances[i],r.distances[i]-r.distances[begin])
		var t:=smoothstep(-8.,66.,along)
		var lateral:=r.side[i].normalized()
		var lt:=origin-lateral*31.
		var rt:=origin+lateral*31.
		var l:=maxf(atlas.height(lt.x,lt.z)-origin.y,14.)
		var u:=maxf(atlas.height(rt.x,rt.z)-origin.y,14.)
		var outer:=PackedVector3Array()
		var inner:=PackedVector3Array()
		var ends:=i==begin or i==stop
		for j in range(-4,17):
			var a:=PI*clampf(float(j),0.,12.)/12.
			var x:=-float(j-6)*3.
			var m:=clampf(1.-absf(x)/30.,0.,1.)
			var along_rock:=sin(origin.x*.118+origin.z*.153+x*.044)
			var rough:=sin(float(i)*.671+j*1.4108)+.666*cos(float(i)*.341-j*.67)
			var section:=lerpf(l,u,.5+x/60.)
			var crest:=lerpf(9.47+m*2.85,section+6.36*m,t)
			var height:=crest+along_rock*(1.12+2.*t)+rough*(.809+t)
			if absf(x)>18.0:
				var v:=origin+lateral*x
				height=lerpf(height,atlas.height(v.x,v.z)-origin.y-3.67,smoothstep(19.,30.,absf(x)))
			var c:=origin+lateral*x+Vector3.UP*height
			outer.push_back(c)
			if ends:
				var e:=origin+lateral*(r.widths[i]-.16)*cos(a)+Vector3.UP*(2.43+sin(a)*4.22)
				if j<0 or j>12:
					var wing:=float(maxi(-j,j-12))
					e=origin+lateral*(r.widths[i]-.16+maxf(0.,wing-1.)*8.4)*signf(x)-Vector3.UP*2.93
				inner.push_back(e)
		for j in outer.size()-1:
			if i>begin:
				structure_quad(4,last[j],outer[j],outer[j+1],last[j+1])
				add_quad(decks[3],last[j],outer[j],outer[j+1],last[j+1])
			if ends:
				if i==begin:
					structure_quad(4,inner[j],outer[j],outer[j+1],inner[j+1],true)
				else:
					structure_quad(4,inner[j+1],outer[j+1],outer[j],inner[j],true)
		last=outer
