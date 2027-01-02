extends SceneTree
const F="user://histoire.cfg"
const Livre=preload("res://duel/livre/collection.gd")
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func run():
	var apres=false
	for id in ["fort_sud","accueil_fort","duel_fort","defaite_fort","victoire_fort","gain_fort","nuit_fort","matin_fort","retour_foret","retour_fourche","fourche","hameau","gain_esprit","retour_ville","rapport","rapport_1","promenade","libre_sud"]:
		var cfg=ConfigFile.new()
		cfg.set_value("ouverture","etape",id)
		cfg.set_value("ouverture","pluie_apprise",true)
		cfg.set_value("ouverture","elementaire_gagne",true)
		cfg.set_value("ouverture","binome","Lina")
		if id=="matin_fort":apres=true
		if apres:cfg.set_value("ouverture","eaux_claires",true)
		if id in ["libre_sud","promenade"]:cfg.set_value("ouverture","rapport_fort",true)
		cfg.save(F)
		change_scene_to_file("res://duel/entree.tscn")
		await scene_changed
		while not current_scene or current_scene.scene_file_path.ends_with("entree.tscn"):await process_frame
		for i in 4:await process_frame
		var h=current_scene
		if id in ["rapport","rapport_1","promenade"]:
			assert(h.etape==id and h.second_rapport==(id!="promenade"))
			if id=="rapport_1":assert(h.texte_scene.boite.mots.text=="Le fort n'a rien remarqué.")
		else:
			var s=h.sud
			assert(s.mode==id)
			assert(h.permis(h.distance_sol(h.amie.position)))
			assert(s.cour.teinte==float(not apres))
			match id:
				"duel_fort":assert(s.duel and not h.replique.visible)
				"defaite_fort":assert(s.boutons==["Recommencer"])
				"nuit_fort":
					await create_timer(2.).timeout
					assert(s.mode=="matin_fort" and s.cour.teinte==0.)
				"fourche":assert(s.boutons==["Rentrer faire le rapport","Visiter le hameau"])
				"gain_esprit":
					s.recompense.appris.emit()
					assert(s.mode=="retour_ville" and s.gagne())
				"libre_sud":
					s.continuer(-135.,297.,0.)
					s.suivre()
					assert(not h.arrive)
					s.continuer(h.axe(130.),130.,0.)
					s.suivre()
					assert(s.boutons.has("Visiter le hameau"))
		cfg.load(F)
		for n in 2:
			var livre=Livre.new()
			livre.reprendre(cfg)
			assert(livre.cartes.get("sve",0)==(2 if apres or id=="nuit_fort" else 0))
		print("Reprise OK ",id)
	quit()
