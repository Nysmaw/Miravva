extends SceneTree
func _initialize():run.call_deferred()
func run():
	var ancien=OS.get_environment("BASE")=="1"
	for lieu in ["Pont","Hameau","Carrière","Bois","Fort"]:
		var scene="res://route3d/essai/"+("fort" if lieu=="Fort" else "sud")+".tscn" if ancien else "res://route3d/voyage.tscn"
		if not current_scene or current_scene.scene_file_path!=scene:
			change_scene_to_file(scene)
			await scene_changed
		var h=current_scene
		h.set_process(false)
		h.cmd.yaw=0.
		if ancien:h.accueil.hide()
		var p=Vector2(0,81)
		match lieu:
			"Hameau":
				p=Vector2(-60 if ancien else -125,124)
				h.cmd.yaw=PI/2
			"Carrière":
				p=Vector2(57,h.rails(57.))
				h.cmd.yaw=-PI/2
			"Bois":
				p=Vector2(h.axe(229.),229.) if ancien else Vector2(-60,238)
				h.cmd.yaw=.38 if ancien else 1.4
			"Fort":p=Vector2(-46.5,391) if ancien else Vector2(-134,285)
		h.amie.position=h.pos(p.x,p.y)
		h.corps3d.position=h.pos(p.x+1,p.y)
		h.cadrer()
		for i in 8:await RenderingServer.frame_post_draw
		var t=Time.get_ticks_usec()
		var pic=0
		for i in 100:
			h.amie.position+=Vector3.FORWARD.rotated(Vector3.UP,h.cmd.yaw)*(.088 if i<50 else -.088)
			h.cadrer()
			await RenderingServer.frame_post_draw
			var fin=Time.get_ticks_usec()
			pic=maxi(pic,fin-t)
			t=fin
		print(lieu," ",pic)
	quit()
