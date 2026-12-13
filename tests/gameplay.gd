extends RefCounted
func start(g) -> void:
	var self_hold=self
	var tree:SceneTree=g.get_tree()
	var args:=OS.get_cmdline_user_args()
	for i in 10:await tree.process_frame
	var captures:=args.slice(args.find("--qa")+1)
	for view in captures:
		if view=="drive":
			Input.action_press("accelerate")
			for i in 160:await tree.physics_frame
			Input.action_release("accelerate")
		elif view=="day":
			g.sky.hour=15.
			g.sky.state="clear"
		elif view=="night":
			g.sky.hour=23.
			g.sky.state="rain"
		elif view=="sunset":
			g.sky.hour=17.5
		elif view=="free":
			g.menu("")
		elif view=="style":
			g.ui.change_tab(1)
		elif view in ["garage","pause","map","debug_panel","photo","console"]:
			g.menu(view)
		elif view in g.world.pois:
			g.teleport(view)
		elif view.is_valid_int():
			g.cam.mode=int(view)
			g.cam.snap()
		g.sky.refresh()
		for k in 5:await tree.process_frame
		await RenderingServer.frame_post_draw
		var snap=tree.root.get_texture().get_image()
		var name="user://qa-"+view+".png"
		snap.save_png(name)
		print("VIEW ",view," ",g.v.position," km/h=",g.v.speed," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," prim=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," fps=",Engine.get_frames_per_second()," path=",ProjectSettings.globalize_path(name))
	tree.quit()
