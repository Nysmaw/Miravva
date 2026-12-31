extends SceneTree
func _initialize():run.call_deferred()
func run():
	var s=load("res://route.tscn").instantiate()
	root.add_child(s)
	s.set_process(false)
	print("Taille ",root.size)
	for repere in [0.,45.,75.]:
		s.placer(repere)
		s.cmd.yaw=0.
		s.cmd.pitch=.155
		s.cadrer()
		for i in 4:await RenderingServer.frame_post_draw
		var debut=Time.get_ticks_usec()
		var tris=0.
		var appels=0.
		for i in 12:
			s.avance(1./60.,Vector3.FORWARD,true)
			await RenderingServer.frame_post_draw
			tris+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			appels+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		print("TEST ",repere," ",12000000./(Time.get_ticks_usec()-debut)," ",tris/12.," ",appels/12.)
		root.get_texture().get_image().save_jpg(OS.get_environment("R")+"/"+OS.get_environment("VERSION")+str(int(repere))+".jpg",.96)
	quit()
