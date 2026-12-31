extends SceneTree
var h
var m

# Cette histoire de test doit rester dans un répertoire utilisateur jetable.
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("MIRAVVA_TEST_PLUIE")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func frames(n=3):
	for f in n:await process_frame
func clic(p):
	for b in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=b
		e.position=p
		root.push_input(e,true)
		await process_frame
func run():
	var cfg=ConfigFile.new()
	cfg.set_value("ouverture","etape","route_fort")
	cfg.set_value("ouverture","binome","Lina")
	cfg.set_value("ouverture","prenom","Pierre")
	cfg.set_value("ouverture","pluie_apprise",true)
	cfg.save("user://histoire.cfg")
	change_scene_to_file("res://route3d/voyage.tscn")
	await scene_changed
	h=current_scene
	m=h.sud
	await frames()
	print("Départ ",h.amie.position)
	h.placer(125.1)
	await frames(4)
	h.replique.suite.emit()
	await frames()
	await clic(m.rect(0).get_center())
	await frames(5)
	h=current_scene
	assert(h.actif and not h.fort and h.etape=="suite_fort")
	h.placer(252.2)
	await scene_changed
	await create_timer(1.1).timeout
	h=current_scene
	assert(h.fort and h.actif and h.etape=="clairiere")
	h.placer(389.)
	await frames()
	assert(h.etape=="fort_sud")
	change_scene_to_file("res://duel/entree.tscn")
	await scene_changed
	await scene_changed
	await frames()
	h=current_scene
	assert(h.fort and absf(h.amie.position.z+389.)<1.)
	h.placer(247.)
	await scene_changed
	await create_timer(1.1).timeout
	h=current_scene
	assert(not h.fort and h.actif)
	h.placer(130.)
	await scene_changed
	await frames()
	h=current_scene
	m=h.sud
	assert(m.mode=="fourche" and m.boutons.size()==2)
	print("OK mission, fort, reprise et retour à la fourche")
	await clic(m.rect(1).get_center())
	assert(m.mode=="hameau")
	h.vitesse=h.COURSE
	for i in 1450:
		if h.arrive:break
		var p=h.amie.position
		var cible=h.pos(p.x-.7,h.sentier(p.x-.7))
		h.avance(.01,(cible-p).normalized(),true)
		m.suivre()
		assert(h.corps3d.position.distance_to(h.amie.position)<3.)
	print("Arrivée ",h.amie.position," ",m.mode)
	assert(m.mode=="duel_esprit")
	await create_timer(1.3).timeout
	h.replique.suite.emit()
	await frames(4)
	var d=m.duel
	await d.garder()
	var energies=d.IA.energie(d.R,0)
	if energies:await d.jouer(energies[0])
	await d.finir_tour()
	await create_timer(.48).timeout
	print("état ",d.etat)
	d.R.j[0].pv=0
	d.R.verifier()
	await d.finir()
	await frames(6)
	assert(h.cfg.get_value("ouverture","hameau_visite") and not m.gagne())
	await clic(m.rect(0).get_center())
	d=m.duel
	assert(d.R.j[0].pv==20 and d.R.j[1].pv==10)
	d.R.j[0].pv=0
	d.R.verifier()
	await d.finir()
	await frames(6)
	await clic(m.rect(1).get_center())
	assert(m.mode=="fourche" and not m.gagne())
	await clic(m.rect(1).get_center())
	m.rencontre(true)
	await create_timer(1.4).timeout
	d=m.duel
	d.R.j[1].pv=0
	d.R.verifier()
	await d.finir()
	await create_timer(1.7).timeout
	m.recompense.appris.emit()
	await frames()
	assert(m.gagne() and m.mode=="fourche" and root.get_node("AccesLivre").registre.cartes.pes==2)
	change_scene_to_file("res://duel/entree.tscn")
	await scene_changed
	await scene_changed
	await frames()
	assert(current_scene.sud.gagne() and current_scene.sud.boutons==["Continuer la mission"])
	assert(root.get_node("AccesLivre").registre.cartes.pes==2)
	print("OK RETOUR et reprise après victoire")
	quit()
