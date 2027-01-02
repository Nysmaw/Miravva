extends "iles.gd"

func run():
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	h=ville.heros
	ville.set_process(false)
	var socle=ville.get_node("Socle")
	socle.set_physics_process(false)
	await physics_frame
	await physics_frame
	var quartier=ville.get_node("Riche")
	print("Triangles proches, lointains : ",quartier.triangles)
	verifie(quartier.triangles[1]>0 and quartier.triangles[1]<=40000,"budget")
	var rue=[Vector3(-2,0,84),Vector3(-1,0,74),Vector3(1.8,0,63),Vector3(4.9,0,55),Vector3(7,0,47.5)]
	marche("fontaine",rue+[Vector3(8,0,36),Vector3(6,0,24.4),Vector3(4,0,15.8),Vector3(1,0,4)])
	marche("marché",rue+[Vector3(20,0,42.8),Vector3(27.8,0,33),Vector3(33.2,0,29.6),Vector3(43,0,23),Vector3(49.5,0,23),Vector3(49.5,0,24.2),Vector3(50.4,0,24.2)])
	verifie(h.position.distance_to(ville.marchande.global_position)<ville.marchande.rayon,"marchande hors de portée")
	marche("héros",rue+ville.trajet("maison").slice(-8))
	var axe=[]
	for p in quartier.plan.ruelle.axe:axe.append(Vector3(p[0],0,p[1]))
	marche("ruelle",axe)
	axe.reverse()
	marche("retour ruelle",axe)
	# La pelouse face à la caserne est libre depuis le retrait de la villa.
	var pelouse=[Vector3(1.4,0,74),Vector3(8,0,66),Vector3(14,0,69),Vector3(20,0,73),Vector3(12,0,79),Vector3(6,0,80),Vector3(1,0,76)]
	marche("pelouse",pelouse)
	pelouse.reverse()
	marche("pelouse retour",pelouse)
	var caserne=[Vector3(-1,0,74),Vector3(-2,0,84.5),Vector3(-5.65,0,85.04),Vector3(-7.3,0,85.04),Vector3(-10,0,84),Vector3(-15,0,83.5),Vector3(-24,0,81),Vector3(-30,0,76),Vector3(-26,0,69),Vector3(-14,0,64),Vector3(-5,0,59),Vector3(1,0,63),Vector3(-1,0,74)]
	marche("caserne",caserne)
	caserne.reverse()
	marche("caserne retour",caserne)
	for i in 17:
		var z=49.+i*.45
		for dx in [-1.6,0.,1.6]:
			var p=Vector3(quartier.axe(z)+dx,0,z)
			for k in 16:
				var pivot=p+Vector3.UP*1.36
				var visee=Vector3(0,3,5).rotated(Vector3.UP,k*PI/8.)
				var oeil=socle.passage.cadre(p,pivot+visee,pivot,.016)[0]
				var rayon=PhysicsRayQueryParameters3D.create(pivot,oeil,4)
				verifie(h.get_world_3d().direct_space_state.intersect_ray(rayon).is_empty(),"caméra sous la voûte")
	for chemin in [
		[[-7,47.5],[1,48.2],[4.15,48.4],[6,48.3],[4.9,55],[1.8,63]],
		[[6,24.4],[8,36],[7,47.5],[20,42.8],[27.8,33],[33.2,29.6],[43,23],[47,15.4],[70,14.55],[73,14.5]],
		[[43,23],[47,15.4],[45.8,9],[44,-1.5]],
		[[51.45,35.27],[68,35.27],[67.15,41.7],[67.08,43.18],[62,44],[51.4,43.8],[51.45,35.27]]
	]:
		var points=[]
		for q in chemin:points.append(Vector3(q[0],0,q[1]))
		marche("quartier "+str(chemin[0]),points)
		points.reverse()
		marche("retour "+str(chemin[0]),points)
	for x in [-4.,-2.,0.,2.,3.8,4.3,5.5,7.]:
		var p=Vector3(x,0,48.2+x*.07)
		var pivot=p+Vector3.UP*1.36
		for k in 36:
			socle.cmd.yaw=k*TAU/36.
			var bras=Vector3(0,3,5).rotated(Vector3.UP,socle.cmd.yaw)
			var oeil=socle.passage.cadre(p,pivot+bras,pivot,.016)[0]
			var rayon=PhysicsRayQueryParameters3D.create(pivot,oeil,6)
			verifie(h.get_world_3d().direct_space_state.intersect_ray(rayon).is_empty(),"caméra pont "+str([x,k]))
	ville.devant_maison()
	ville.passer("maison")
	for scene in ["enveloppe","lettre","lettre_suite","prospecteur"]:
		ville.suite_conseil()
		verifie(ville.etape==scene,scene)
	marche("Prospecteur",ville.trajet("prospecteur"),true)
	ville.guider_sud()
	verifie(ville.etape=="accueil","réponse du Prospecteur")
	if ville.etape=="accueil":
		for taille in [Vector2i(844,390),Vector2i(390,844)]:
			root.content_scale_size=taille
			root.size=taille
			print("Conversation ",root.get_visible_rect().size)
			verifie((root.get_visible_rect().size.aspect()<1.)==(taille.x<taille.y),"orientation")
			ville.cadrer()
			var cam=ville.conversation
			var visage=ville.prospecteur.global_position+Vector3.UP*1.55
			verifie(cam.is_position_in_frustum(visage),"portrait du Prospecteur")
			var rayon=PhysicsRayQueryParameters3D.create(cam.global_position,visage,1)
			var obstacle=h.get_world_3d().direct_space_state.intersect_ray(rayon)
			verifie(obstacle.is_empty() or ville.prospecteur.is_ancestor_of(obstacle.collider),"visage masqué")
		for scene in ["explication","remise","cristal"]:
			ville.apres_dialogue(ville.prospecteur)
			verifie(ville.etape==scene,scene)
		ville.recompense.appris.emit()
		verifie(ville.etape=="binome","départ du marché")
		var retour=ville.trajet("binome").duplicate()
		retour[0]=h.position
		marche("marché vers porte sud",retour,true)
		ville.guider_porte()
		verifie(ville.etape=="rencontre","rencontre à la porte")
	print("Erreurs : ",erreurs)
	quit(1 if erreurs else 0)
