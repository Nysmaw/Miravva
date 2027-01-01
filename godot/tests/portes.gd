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
		await physics_frame
		await physics_frame
		var plan=ville.get_node("Muraille").seuil(porte)
		var pointe=plan*Vector3(0,0,-1.7)
		var cadre=ville.get_node("Socle").passage.cadre(pointe,plan*Vector3(0,2,4),pointe+Vector3.UP,.016)
		assert((plan.affine_inverse()*cadre[0]).z<0.)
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
		var cible=h.seuils[porte][0]
		for i in 12:await process_frame
		assert(current_scene==h)
		for acteur in [h.amie,h.corps3d]:
			var ecart=h.distance_sol(acteur.position)-cible
			assert(ecart.dot(h.seuils[porte][1])>.48 and ecart.length()<3.5)
			assert(h.permis(h.distance_sol(acteur.position)))
		assert(not h.permis(cible))
		var mur=h.get_node("Muraille").global_transform*plan
		var dos=-mur.basis.z
		h.cmd.yaw=atan2(dos.x,dos.z)
		h.cadrer()
		assert((mur.affine_inverse()*h.cam.position).z>0.)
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
		var retour=current_scene
		var seuil=retour.get_node("Muraille").seuil(porte)
		assert((seuil.affine_inverse()*retour.heros.position).z< -1.55)
		for i in 12:await process_frame
		assert(current_scene==retour)
		print(porte," aller-retour OK ",current_scene.heros.position)
	quit()
