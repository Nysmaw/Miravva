extends SceneTree
# Cette histoire de test doit rester dans un répertoire utilisateur jetable.
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("MIRAVVA_TEST_PLUIE")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func attendre(etape):
	for i in 600:
		await process_frame
		if current_scene.etape==etape:return
	assert(false,"Étape inaccessible "+etape)

func ouvrir():
	change_scene_to_file("res://histoire/ouverture.tscn")
	await scene_changed
	await process_frame

func run():
	Engine.time_scale=4
	var cfg=ConfigFile.new()
	for k in ["mur_appris","parchemin_eaux","cristal_appel","elementaire_gagne","rapport_fait"]:
		cfg.set_value("ouverture",k,true)
	cfg.set_value("ouverture","etape","termine")
	cfg.set_value("ouverture","prenom","Pierre")
	cfg.set_value("ouverture","binome","Lina")
	cfg.save("user://histoire.cfg")
	await ouvrir()
	assert(current_scene.etape=="matin")
	await attendre("retrouvailles")
	var s=current_scene
	assert(s.prenom=="Pierre" and s.binome=="Lina" and s.rapport_fait)
	assert(s.heros.position.distance_to(s.lettre.global_position)<2.)
	s.placer(Vector3(-1.3,0,82.6),PI)
	await attendre("porte_pluie")
	for i in 2:
		while not s.texte_scene.visible:await process_frame
		for f in 4:await process_frame
		s.texte_scene.suite.emit()
	await attendre("exercice")
	for cas in ["libre","reprise"]:
		while not s.lecon:await process_frame
		var d=s.lecon
		var j=d.R.j[0]
		var adv=d.R.j[1]
		assert(j.energies.size()==3 and j.main.size()==4 and j.plateau.size()==2)
		assert(adv.plateau.size()==3 and adv.plateau.all(func(c):return c.h==1 and c.a==1))
		assert(d.R.Cartes.CARTES.pel_eau.h==3)
		if cas=="libre":
			d.attaquants.append(j.plateau[1])
			await d.attaquer()
			assert(adv.pv==19 and adv.plateau.size()==3)
			for c in j.main.duplicate():await d.jouer(c)
			assert(j.libres()==0)
		await d.finir_tour()
		assert(j.main.has(d.pluie_en_main) and d.R.empechement(0,d.pluie_en_main)=="")
		if cas=="libre":
			await ouvrir()
			s=current_scene
			assert(s.etape=="exercice")
			continue
		await create_timer(.55).timeout
		for b in [true,false]:
			var e=InputEventScreenTouch.new()
			e.position=d.noeuds[d.pluie_en_main].position
			e.pressed=b
			root.push_input(e,true)
			await process_frame
		await attendre("bilan_pluie")
		assert(adv.plateau.is_empty() and j.plateau[0].h==5 and j.plateau[1].h==3)
	for f in 4:await process_frame
	s.texte_scene.suite.emit()
	await attendre("gain_pluie")
	for c in s.get_node("Socle/Ecran").get_children():
		if c.has_signal("appris"):c.appris.emit()
	await attendre("depart_fort")
	assert(current_scene.pluie_apprise)
	await scene_changed
	await process_frame
	assert(current_scene.detour and current_scene.sud.mode=="route_fort")
	var livre=root.get_node("AccesLivre").registre
	for k in ["mur","parchemin","prospecteur","cristal","pel","pluie"]:assert(livre.cartes[k]==2)
	cfg.load("user://histoire.cfg")
	cfg.set_value("ouverture","etape","termine")
	cfg.save("user://histoire.cfg")
	await ouvrir()
	assert(current_scene.etape=="depart_fort")
	await scene_changed
	await process_frame
	assert(current_scene.detour and current_scene.sud.mode=="route_fort")
	print("Pluie OK · v27, tour libre, interruption, soin, trois cibles, Livre et reprise v28")
	quit()
