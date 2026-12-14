extends Node
# -- --benchmark. Real frame pacing from a monotonic clock at the render loop.
# Never uses save data. Engine FPS is reported separately from real time.
const Pilot=preload("res://scripts/systems/road_pilot.gd")
const ROUTES: Array=[
	["Парк и трафик",1,1718.,16.24,0,25.],
	["Серпантин",0,4848.,7.24,1,19.],
	["Виадук в дождь",0,16131.,20.5,2,21.],
	["Магистраль",1,3110.,13.4,0,55.]
]
var host:Linefall
var robot:Pilot
var results:Array[Dictionary]=[]
var file:FileAccess
var title:String=""
var short:=false
var quality:=1
var aborted:=false
var limit:=0.
var ok:=true
var info:Dictionary={}

func start(game: Linefall) -> void:
	host=game
	var args:=OS.get_cmdline_user_args()
	short=args.has("--brief")
	if args.has("--low"):quality=0
	elif args.has("--ultra"):quality=2
	host.weather.cycle=false
	host.weather.weather_auto=false
	host.weather.set_quality(quality)
	host.profile.prefs.show_fps=true
	host.hud.hint_time=0.
	process_mode=Node.PROCESS_MODE_ALWAYS
	probe.call_deferred()

func _physics_process(_delta:float)->void:
	if robot!=null and not robot.pilot(limit):
		host.driver.accelerator=0.
		host.driver.brake_key=1.
		ok=false
		robot=null

func report(line:String)->void:
	print(line)
	if file:
		file.store_line(line)
		file.flush()

func probe()->void:
	var graphic:=DisplayServer.get_name()!="headless"
	var size:=get_tree().root.size
	var path:="user://Linefall_benchmark"
	file=FileAccess.open(path+".txt",FileAccess.WRITE)
	info={"version":Engine.get_version_info().string,"cpu":OS.get_processor_name(),"gpu":RenderingServer.get_video_adapter_name() if graphic else "headless","driver":RenderingServer.get_current_rendering_driver_name() if graphic else "headless","method":RenderingServer.get_current_rendering_method(),"os":OS.get_name(),"resolution":[size.x,size.y],"quality":quality,"traffic":host.traffic.density,"brief":short,"startup_ms":host.startup_ms,"date":Time.get_datetime_string_from_system()}
	report("LINEFALL   /   "+info.date+"   /   "+info.os+"   /   Godot "+info.version)
	report("%s   /   %s"%[info.cpu,info.gpu])
	report("%d x %d   %s   %s   %s   /   %d ms"%[size.x,size.y,info.method,info.driver,["Лёгкая","Высокая","Ультра"][quality],host.startup_ms])
	report("Замер кадра в миллисекундах. Меньше — лучше. Бюджет 60 FPS = 16,67 мс, 30 FPS = 33,33 мс.")
	if short:report("Сокращённая выборка. Используйте полный заезд для оценки производительности.")
	if not graphic:report("Нет графики. Результат не характеризует частоту кадров в игре.")
	for row: Array in ROUTES:
		if host.quit_handled or aborted:break
		await run_stage(row)
	info.samples=results
	var data:=FileAccess.open(path+".json",FileAccess.WRITE)
	if data:
		data.store_string(JSON.stringify(info,"  "))
		data.close()
	report("Отчёт сохранён в "+ProjectSettings.globalize_path(path+".json"))
	if file:file.close()
	host.finish()

func run_stage(row:Array)->void:
	robot=null
	title=row[0]
	var road:RoadAtlas.Road=host.atlas.roads[row[1]]
	var start:float=row[2]
	limit=row[5]
	var lateral:=road.lane(start)
	var xf:=road.at(start,1,lateral,.073)
	host.weather.set_hour(row[3])
	host.weather.change_weather(row[4])
	host.traffic.current_hour=row[3]
	host.traffic.night=host.weather.dark
	host.driver.repair()
	host.relocate(xf)
	host.driver.teleport(xf,-xf.basis.z*limit)
	host.camera.recenter()
	host.say("ТЕСТ   /   %d ИЗ %d"%[1+results.size(),ROUTES.size()],title)
	robot=Pilot.new(host.driver,road,start)
	robot.grip=5.31
	robot.lane_offset=lateral
	ok=true
	var vals:=PackedFloat64Array()
	var draws:=0.
	var tris:=0.
	var memory:=.0
	var physics_ms:=.0
	var cpu_ms:=.0
	var traffic:=0
	var start_t:=Time.get_ticks_usec()
	for i in (5 if short else 190):
		await get_tree().process_frame
		if not short and i>=8 and (Time.get_ticks_usec()-start_t)>1250000:break
	var last:=Time.get_ticks_usec()
	start_t=last
	var n:=0
	var max_ms:=.0
	var sum:=.0
	var worst_speed:=INF
	var fastest:=0.
	while n<4800:
		await get_tree().process_frame
		var now:=Time.get_ticks_usec()
		var dt:=(now-last)*.001
		last=now
		vals.append(dt)
		max_ms=maxf(max_ms,dt)
		sum+=dt
		memory=maxf(memory,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
		physics_ms+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.
		cpu_ms+=Performance.get_monitor(Performance.TIME_PROCESS)*1000.
		draws+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		tris+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		traffic=maxi(traffic,host.traffic.active)
		worst_speed=minf(worst_speed,host.driver.speed*3.6)
		fastest=maxf(fastest,host.driver.speed*3.6)
		n+=1
		if short and n>=16:break
		if not short and now-start_t>7000000 and n>=30:break
		if host.quit_handled:return
	robot=null
	vals.sort()
	var line:={"title":title,"valid":ok and host.driver.damage<.01,"frames":n,"seconds":snappedf(sum*.001,.001),"fps":snappedf(n*1000./maxf(.001,sum),.01),"engine_fps":Engine.get_frames_per_second(),"p50_ms":snappedf(vals[floori(.5*n)],.001),"p95_ms":snappedf(vals[ceili(.95*n)-1],.001),"p99_ms":snappedf(vals[ceili(.99*n)-1],.001),"max_ms":snappedf(max_ms,.001),"physics_ms":snappedf(physics_ms/n,.001),"process_ms":snappedf(cpu_ms/n,.001),"draws":roundi(draws/n),"primitives":roundi(tris/n),"ram_static_mib":snappedf(memory,.01),"traffic_peak":traffic,"min_kmh":roundi(worst_speed),"max_kmh":roundi(fastest)}
	results.append(line)
	report("")
	report("STAGE   %s   /   %d кадров   /   %.2f с   /   %d–%d км/ч   /   трафик %d"%[title,n,sum*.001,line.min_kmh,line.max_kmh,traffic])
	report("FPS %.2f (Godot %d)    p50 %.2f    p95 %.2f    p99 %.2f    max %.2f ms"%[line.fps,line.engine_fps,line.p50_ms,line.p95_ms,line.p99_ms,max_ms])
	report("Рисование %d   /   примитивы %d   /   физика %.3f мс   /   статическая память %.1f МиБ"%[line.draws,line.primitives,line.physics_ms,line.ram_static_mib])
	if not line.valid:report("Есть отклонение от маршрута или повреждение. Заезд может быть несопоставим с остальными.")
