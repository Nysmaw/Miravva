extends SceneTree
# Lancer sans --fixed-fps. Même fenêtre et même moteur pour les cinq points.
func _initialize():run.call_deferred()

func run():
	for lieu in ["route","hameau","foret","fort","vapeur"]:
		var scene="res://route3d/essai/"+("fort" if lieu in ["fort","vapeur"] else "sud")+".tscn"
		if lieu=="route":scene="res://route3d/voyage.tscn"
		if current_scene==null or current_scene.scene_file_path!=scene:
			change_scene_to_file(scene)
			await scene_changed
		var h=current_scene
		h.set_process(false)
		h.vitesse=h.COURSE
		h.trace.clear()
		h.cmd.yaw=0.
		var dir=Vector3.FORWARD
		if lieu!="route":h.accueil.hide()
		match lieu:
			"route":h.placer(40.)
			"hameau":
				h.amie.position=h.pos(-60.,h.sentier(-60.))
				h.corps3d.position=h.pos(-59.7,h.sentier(-60.)+1.1)
				h.cmd.yaw=PI/2
				dir=Vector3.LEFT
			"foret":h.placer(229.)
			"fort":h.placer(391.)
			"vapeur":
				h.amie.position=h.pos(h.rive(344.)-4.,344.)
				h.corps3d.position=h.pos(h.rive(344.)-4.,345.)
				h.cmd.yaw=-PI/2
				dir=Vector3.RIGHT
		h.cadrer()
		if lieu!="route":h.sources.actualiser(h.amie.position,3.46)
		for j in 6:await RenderingServer.frame_post_draw
		var debut=Time.get_ticks_usec()
		var tris=0.
		var appels=0.
		for i in 24:
			h.avance(1./60.,dir,true)
			if lieu!="route":h.sources.actualiser(h.amie.position,1./60.)
			await RenderingServer.frame_post_draw
			tris+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			appels+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		print("MESURE ",lieu," ",24000000./(Time.get_ticks_usec()-debut)," ",tris/24.," ",appels/24.)
	quit()
