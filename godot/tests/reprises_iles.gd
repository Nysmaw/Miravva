extends SceneTree
# Rejouer les points de reprise avec un profil jetable.
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func run():
	var source=preload("res://histoire/ouverture.tscn")
	for id in ["objectif","question","marche","maison","enveloppe","lettre","lettre_suite","prospecteur","accueil","explication","remise","cristal","binome","rencontre","course_pont","presentation","rapport","rapport_1","matin","retrouvailles","porte_pluie","bilan_pluie","gain_pluie","exercice"]:
		var cfg=ConfigFile.new()
		cfg.set_value("ouverture","etape",id)
		cfg.set_value("ouverture","prenom","Pierre")
		cfg.set_value("ouverture","binome","Lina")
		cfg.save("user://histoire.cfg")
		change_scene_to_packed(source)
		await scene_changed
		for i in 4:await physics_frame
		var s=current_scene
		var h=s.heros
		var p=h.position
		if id in ["maison","enveloppe","lettre","lettre_suite","prospecteur","matin","retrouvailles"] and (s.etape!=id or p.distance_to(s.lettre.global_position)>1.6):
			print("Mauvais point de reprise ",id," ",s.etape," ",p)
			quit(1)
			return
		var sol=h.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.15,p-Vector3.UP*.25,1,[h.get_rid()]))
		if sol.is_empty() or h.test_move(h.global_transform.translated(Vector3.UP*.05),Vector3.UP*.01,null,.001,true):
			print("Échec ",id," ",p)
			quit(1)
			return
		print(id," -> ",s.etape," ",p)
		if s.chargement:
			while ResourceLoader.load_threaded_get_status(s.PAYSAGE)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:await process_frame
			ResourceLoader.load_threaded_get(s.PAYSAGE)
	quit()
