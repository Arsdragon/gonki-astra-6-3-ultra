class_name RoadAtlas
extends RefCounted

const REGIONS := ["Янтарная долина","Белые вершины","Медный каньон","Лазурный берег"]
const POI := {
	"valley":["Янтарная долина",1,1826.0,1],
	"mountain":["Белые вершины",0,7264.0,1],
	"canyon":["Медный каньон",0,1856.0,1],
	"coast":["Лазурный берег",0,15704.0,1],
	"crash":["Полигон удара",0,18800.0,1],
	"highway":["Меридиан",1,32.0,1],
	"loop":["Кольцо ветров",0,20980.0,1],
	"pass":["Серпантин",0,4946.0,1],
	"tunnel":["Северная галерея",0,8734.0,1],
	"bridge":["Виадук Чаек",0,16136.0,1],
	"lighthouse":["Маяк Соль",1,5063.0,1],
	"harbor":["Порт Лира",0,14702.0,1],
	"village":["Село Лён",3,1148.0,1],
	"ruins":["Старый форт",0,10139.0,1],
	"windfarm":["Ветряки",1,2042.0,1],
	"festival":["Парк LINEFALL",1,1875.0,1],
	"gravel":["Карьер",7,80.0,1],
	"dirt":["Красный ручей",6,119.0,1],
	"jump":["Трамплин Карст",12,430.0,1],
	"fuel":["АЗС Рубин",0,1850.0,1],
	"cafe":["Кафе Аква",9,802.0,1],
	"pier":["Причалы Лиры",0,14814.0,1],
	"farm":["Ферма Ива",3,493.0,1],
	"vista":["Смотровая Зенит",0,10588.0,1],
}
const EXTENT := 2000.0
const RES := 2.5
const COUNT := 1601
const HEX := 40.0

class Road:
	var id: String
	var title: String
	var closed: bool
	var kind: int
	var speed: int
	var width: float
	var points := PackedVector3Array()
	var side := PackedVector3Array()
	var distances := PackedFloat32Array()
	var curve := PackedFloat32Array()
	var widths := PackedFloat32Array()
	var crossing := PackedFloat32Array()
	var structure := PackedByteArray()
	var node := PackedInt32Array()
	var gids := PackedInt32Array()
	var junction_indices := PackedInt32Array()
	var num := 0
	var length := 0.0
	var ramp_s:=-1.

	func setup(raw: Dictionary) -> void:
		id=raw.id
		title=raw.title
		closed=raw.closed
		kind=int(raw.kind)
		width=raw.width
		speed=int(raw.speed)
		for s: Array in raw.samples:
			points.push_back(Vector3(s[0],s[1],s[2]))
			side.push_back(Vector3(-s[4],s[5],s[3]))
			widths.push_back(s[6])
			curve.push_back(s[7])
			crossing.push_back(s[8])
			structure.push_back(int(s[9]))
			node.push_back(int(s[10]))
			if s[10]>=0:
				junction_indices.push_back(num)
			distances.push_back(s[11])
			num+=1
		length=distances[num-1]

	func distance_on_road(s: float) -> float:
		return fposmod(s,length) if closed else clampf(s,0,length)

	func progress(delta: float) -> float:
		return wrapf(delta,-length*.5,length*.5) if closed else delta

	func sample_index(s: float) -> int:
		return clampi(distances.bsearch(distance_on_road(s))-1,0,num-2)

	func at(distance: float,dir: int=1,lateral: float=0.0,lift: float=0.0) -> Transform3D:
		var d := distance_on_road(distance)
		var k := clampi(distances.bsearch(d)-1,0,num-2)
		var t := clampf((d-distances[k])/(distances[k+1]-distances[k]),0,1)
		var p := points[k].lerp(points[k+1],t)
		var right := side[k].lerp(side[k+1],t)*dir
		var segment := points[k+1]-points[k]
		var f := Vector3(right.z,dir*segment.y/maxf(.05,Vector2(segment.x,segment.z).length()),-right.x).normalized()
		var up := right.cross(f).normalized()
		return Transform3D(Basis(f.cross(up).normalized(),up,-f),p+right*lateral+up*lift)

	func lane(distance: float,outer: bool=false) -> float:
		var n:=sample_index(distance)
		if width>8.5:
			return 6.27 if outer else 2.21
		return minf(widths[n]*.435,2.4)

	func traffic_lane(s: float,signum: int,outer:=false) -> float:
		var standard:=lane(s,outer)
		if ramp_s<0:return standard
		var gap:=s-ramp_s
		var merge:=smoothstep(-54.,-24.,gap)*(1.-smoothstep(6.,36.,gap))
		return lerpf(standard,-2.165*signum,merge)

	func nearest_junction(s: float,signum: int) -> int:
		var want:=INF
		var result:=-1
		for i in junction_indices:
			var delta: float=(distances[i]-s)*signum
			if closed:
				delta=fposmod(delta,length)
			if delta<-.15:
				continue
			if delta<want:
				want=delta
				result=i
		return result

var roads: Array[Road] = []
var addresses: Dictionary = {}
var junctions: Array = []
var detail := PackedFloat32Array()
var buckets: Dictionary = {}
var graph := AStar3D.new()
var mid_by_grid: Dictionary = {}
var total := 0.0
var road_by_point: Dictionary = {}
var scenic: Dictionary={}
var node_count := 0

func read() -> void:
	var file:=FileAccess.open("res://data/world/relief.lfb",FileAccess.READ)
	detail=file.get_buffer(file.get_length()).to_float32_array()
	assert(detail.size()==COUNT*COUNT)
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/world/network.json"))
	node_count=data.nodes.size()
	for i in node_count:
		junctions.append([])
	graph.reserve_space(16000)
	var cursor:=node_count
	for rec: Dictionary in data.roads:
		var r:=Road.new()
		r.setup(rec)
		var n:=roads.size()
		roads.append(r)
		addresses[r.id]=n
		total+=r.length
		for k in r.num:
			var point:=r.points[k]
			var id:=r.node[k]
			if id>=0 and (not r.closed or k!=r.num-1):
				junctions[id].append(Vector2i(n,k))
			if id<0:
				id=cursor
				cursor+=1
			if r.closed and k==r.num-1:
				id=r.gids[0]
			if not graph.has_point(id):
				graph.add_point(id,point)
				road_by_point[id] = Vector2i(n,k)
			r.gids.append(id)
			if k>0 and r.gids[k-1]!=id:
				graph.connect_points(r.gids[k-1],id)
			var cell:=Vector2i(floori(point.x/HEX),floori(point.z/HEX))
			if not buckets.has(cell):
				buckets[cell]=[]
			buckets[cell].append(Vector2i(n,k))
	print("Atlas / ",roads.size()," roads / ",snappedf(total,.1)," m / ",node_count," junctions")

func height(x: float,z: float) -> float:
	var ix:=clampf((x+EXTENT)/RES,0,COUNT-1.001)
	var iz:=clampf((z+EXTENT)/RES,0,COUNT-1.001)
	var k:=int(ix)+int(iz)*COUNT
	var u:=ix-int(ix)
	return lerpf(lerpf(detail[k],detail[k+1],u),lerpf(detail[k+COUNT],detail[k+COUNT+1],u),iz-int(iz))

static func region(pos: Vector3) -> int:
	if pos.x>1090:
		return 3
	if pos.z<-301 and pos.x<176:
		return 1
	if pos.x<-342 and pos.z>272:
		return 2
	return 0

func near(p: Vector3) -> Vector2i:
	var c:=Vector2i(floori(p.x/HEX),floori(p.z/HEX))
	var best:=INF
	var pair:=Vector2i(-1,-1)
	for x in range(c.x-1,c.x+2):
		for z in range(c.y-1,c.y+2):
			var cell:=Vector2i(x,z)
			if not buckets.has(cell):
				continue
			for address: Vector2i in buckets[cell]:
				var t:=roads[address.x].points[address.y]
				var diff:=p-t
				var sq:=diff.x*diff.x+diff.z*diff.z+minf(25,diff.y*diff.y*.04)
				if sq<best:
					best=sq
					pair=address
	if pair.x<0 or best>HEX*HEX:
		return road_by_point[graph.get_closest_point(Vector3(p.x,height(p.x,p.z),p.z))]
	return pair

func closest_pose(p: Vector3,forward:=Vector3.ZERO) -> Transform3D:
	var addr:=near(p)
	var road:=roads[addr.x]
	var d:=road.distances[addr.y]
	var t:=road.at(d)
	var signum:=1 if forward.dot(-t.basis.z)>=0 else -1
	return road.at(d,signum,road.traffic_lane(d,signum),.12)

func poi_pose(key: String) -> Transform3D:
	if scenic.has(key):return scenic[key]
	var record: Array=POI.get(key,POI.valley)
	var r:=roads[int(record[1])]
	var d: float=record[2]
	return r.at(d,record[3],r.lane(d),.119)

func route(a: Vector3,b: Vector3) -> PackedVector3Array:
	var first:=near(a)
	var last:=near(b)
	return graph.get_point_path(roads[first.x].gids[first.y],roads[last.x].gids[last.y])

func candidates(position: Vector3,radius: float) -> Array[Vector2i]:
	var results: Array[Vector2i]=[]
	var cell:=Vector2i(floori(position.x/HEX),floori(position.z/HEX))
	var size:=ceili(radius/HEX)
	for i in range(cell.x-size,cell.x+size+1):
		for j in range(cell.y-size,cell.y+size+1):
			var key:=Vector2i(i,j)
			if buckets.has(key):
				var a: Array=buckets[key]
				for index in range(0,a.size(),7):
					var loc: Vector2i=a[index]
					if roads[loc.x].points[loc.y].distance_squared_to(position)<radius*radius:
						results.append(loc)
	return results
