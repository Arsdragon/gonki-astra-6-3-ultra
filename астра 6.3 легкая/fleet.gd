extends RefCounted
const DATA=[
["Vela GT","A","RWD",284,9.4,1.02,"ff5426",4.65,1.95,1.29,-1.25,.96,.48],
["Pico","C","FWD",191,6.2,.98,"ffd534",3.72,1.71,1.53,-1.16,1.63,.81],
["Solano","B","FWD",219,7.3,.96,"b6d5e1",4.85,1.86,1.51,-1.45,1.66,.63],
["Tormenta","A","RWD",267,10.2,.78,"773898",4.96,2.02,1.38,-.94,1.45,.65],
["Brisa","B","RWD",241,8.4,1.1,"10b5aa",4.16,1.82,1.26,-1.32,.98,.62],
["Ion R","S","AWD",338,13.4,1.18,"ff2051",4.55,2.09,1.12,-1.72,.88,.39],
["Lince RS","A","AWD",230,10.8,1.19,"3978ff",4.12,1.84,1.49,-1.16,1.59,.74],
["Mesa","C","AWD",184,5.6,.85,"85954b",4.82,2.03,1.95,-1.43,2.14,.89],
["Cobre","C","AWD",199,6.1,.81,"be612a",5.48,2.1,1.88,-1.38,.47,.83],
["Flor","D","RWD",172,5.3,.92,"ffefc2",3.91,1.65,1.22,-.65,1.01,.71]]
static func mat(c,shine=false):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.roughness=.24 if shine else .78
 m.metallic=.32 if shine else 0
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m
static func put(p,m,pos,material):
 var n=MeshInstance3D.new()
 n.mesh=m
 n.position=pos
 n.material_override=material
 p.add_child(n)
 return n
static func box(p,pos,size,m):
 var b=BoxMesh.new()
 b.size=size
 return put(p,b,pos,m)
static var models={}
static func build(i,paint="",finish=0):
 if not models.has(i):models[i]=load("res://assets/imported/car%02d.glb"%i)
 var p=models[i].instantiate()
 for part in p.get_children():
  if part.name.begins_with("Wheel"):part.add_to_group("wheel")
  if not part is MeshInstance3D:continue
  if DisplayServer.get_name()=="headless":continue
  for j in part.mesh.get_surface_count():
   var src=part.mesh.surface_get_material(j)
   if src.resource_name.begins_with("Paint"):
    var m=ShaderMaterial.new()
    m.shader=preload("res://paint.gdshader")
    m.set_shader_parameter("paint_color",Color(paint) if paint!="" else src.albedo_color)
    m.set_shader_parameter("metalness",[.37,.02,.8][finish])
    m.set_shader_parameter("finish",[.2,.84,.26][finish])
    m.set_shader_parameter("end_z",DATA[i][7]*.5)
    part.set_surface_override_material(j,m)
    p.set_meta("paint_shader",m)
   if src.resource_name=="Glazing":
    var tinted=src.duplicate()
    tinted.cull_mode=BaseMaterial3D.CULL_BACK
    part.set_surface_override_material(j,tinted)
   if src.resource_name=="Stop":
    var lamp=src.duplicate()
    part.set_surface_override_material(j,lamp)
    p.set_meta("lamp",lamp)
 return p
# Single draw call per distant traffic vehicle. Preserve the original mesh nearby.
static var proxies={}
static func proxy(node,kind):
 if not proxies.has(kind):
  var data=SurfaceTool.new()
  data.begin(Mesh.PRIMITIVE_TRIANGLES)
  for part in node.get_children():
   if not part is MeshInstance3D:continue
   for j in part.mesh.get_surface_count():
    var src=part.mesh.surface_get_material(j)
    var arrays=part.mesh.surface_get_arrays(j)
    var verts=arrays[Mesh.ARRAY_VERTEX]
    var indices=arrays[Mesh.ARRAY_INDEX]
    var normals=arrays[Mesh.ARRAY_NORMAL]
    var c=src.albedo_color.srgb_to_linear()
    data.set_color(c)
    for k in indices if indices!=null else range(verts.size()):
     data.set_normal(part.basis*normals[k])
     data.add_vertex(part.transform*verts[k])
  data.index()
  var m=data.commit()
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  m.surface_set_material(0,mat)
  proxies[kind]=m
 for child in node.get_children():
  if child is MeshInstance3D:child.visibility_range_end=42.
 var far=MeshInstance3D.new()
 far.mesh=proxies[kind]
 far.visibility_range_begin=42.
 far.visibility_range_end=320.
 far.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.add_child(far)
