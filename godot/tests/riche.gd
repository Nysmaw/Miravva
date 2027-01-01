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
	marche("marché",rue+[Vector3(20,0,42.8),Vector3(27.8,0,33),Vector3(33.2,0,29.6),Vector3(43,0,23),Vector3(49.5,0,23),Vector3(49.5,0,28),Vector3(50.4,0,28)])
	verifie(h.position.distance_to(ville.marchande.global_position)<ville.marchande.rayon,"marchande hors de portée")
	marche("héros",rue+ville.trajet("maison").slice(-7))
	var axe=[]
	for p in quartier.plan.ruelle.axe:axe.append(Vector3(p[0],0,p[1]))
	marche("ruelle",axe)
	axe.reverse()
	marche("retour ruelle",axe)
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
	ville.passer("prospecteur")
	marche("Prospecteur",rue+[Vector3(8,0,36),ville.prospecteur.global_position-Vector3.RIGHT*1.25])
	ville.guider_sud()
	verifie(ville.etape=="accueil","réponse du Prospecteur")
	print("Erreurs : ",erreurs)
	quit(1 if erreurs else 0)
