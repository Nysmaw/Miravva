extends SceneTree
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func run():
	var cfg=ConfigFile.new()
	cfg.set_value("ouverture","etape","promenade")
	cfg.set_value("ouverture","pluie_apprise",true)
	cfg.save("user://histoire.cfg")
	change_scene_to_file("res://histoire/ouverture.tscn")
	await scene_changed
	for porte in ["est","ouest","sud"]:
		var ville=current_scene
		var est=porte=="est"
		var depart=Vector3(72.,.1,14.5) if est else Vector3(-75.,.1,16.)
		if porte=="sud":depart=Vector3(-2,.1,81.)
		ville.placer(depart,PI if porte=="sud" else (-PI/2 if est else PI/2))
		for i in 350:
			if current_scene!=ville:break
			ville.commandes.dir=Vector2.UP
			await process_frame
		if current_scene==ville:
			push_error("Ville "+porte+" bloquée "+str(ville.heros.position))
			quit(1)
			return
		if not current_scene:await scene_changed
		var h=current_scene
		var cible=h.terre.local(h.terre.plan.portes[porte])
		assert(h.distance_sol(h.amie.position).distance_to(cible)<3.5)
		for i in 150:
			if current_scene!=h:break
			h.cmd.yaw=PI if porte=="sud" else (-PI/2 if est else PI/2)
			h.cmd.dir=Vector2.UP
			await process_frame
		if current_scene==h:
			push_error("Pays "+porte+" bloqué "+str(h.amie.position))
			quit(1)
			return
		if not current_scene:await scene_changed
		await process_frame
		assert(current_scene.etape=="promenade")
		print(porte," aller-retour OK ",current_scene.heros.position)
	quit()
