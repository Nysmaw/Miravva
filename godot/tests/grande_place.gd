extends "iles.gd"

func run():
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	h=ville.heros
	ville.set_process(false)
	var s=ville.get_node("Socle")
	s.set_physics_process(false)
	s.set_process(false)
	await physics_frame
	await physics_frame
	var monde=h.get_world_3d().direct_space_state
	var tour=[]
	for p in [[-31,39],[-28,34],[-24,29.3],[-13,30],[-10,33],[-11,41],[-13,46],[-21,51],[-33,56.9],[-44,60],[-46,65],[-51,60],[-58,52],[-52,53],[-46,50],[-38,44],[-34,41],[-31,39]]:
		tour.append(Vector3(p[0],0,p[1]))
	var porte=ville.get_node("Sud/Lettre").global_position
	var vers_porte=[Vector3(-22,0,40),Vector3(-13.03,0,44.485),Vector3(-5.99,0,47.33),Vector3(1,0,48.2),Vector3(7,0,47.5)]+ville.trajet("maison").slice(-8)
	verifie(vers_porte.back().distance_to(porte)<.01,"porte")
	var m=ville.get_node("Sud/ChezToi")
	verifie(m.global_position.distance_to(Vector3(50,0,55.95))<.01 and porte.distance_to(Vector3(48.52,0,58.79))<.01,"maison et lettre")
	for etape in ["maison","prospecteur"]:
		verifie(not ville.trajet(etape).has(Vector3(7,0,47.5)),"détour "+etape)
	var jardin=[]
	for p in [[0,3.2],[0,3.7],[3.92,3.7],[3.92,0],[3.6,-2.36],[0,-2.65],[-3.35,-2.65],[-3.35,.61]]:
		jardin.append(m.to_global(Vector3(p[0],0,p[1])))
	for trajet in [tour,jardin,vers_porte,[Vector3(-30,0,43.81),Vector3(-25,0,43.81)],[Vector3(-27,0,40),Vector3(-24,0,42),Vector3(-26,0,48),Vector3(-32,0,45),Vector3(-30,0,40),Vector3(-27,0,40)]]:
		marche("place",trajet)
		trajet.reverse()
		marche("retour",trajet)
	for p in tour+jardin+[m.to_global(Vector3(5.96,0,0))]:
		var pivot=p+Vector3.UP*1.28
		for i in 48:
			s.cmd.yaw=TAU*i/48.
			var cadrage=s.passage.cadre_quartier(p,pivot,pivot,.016,9.5)
			var rayon=PhysicsRayQueryParameters3D.create(cadrage[1],cadrage[0],2)
			verifie(monde.intersect_ray(rayon).is_empty(),"caméra près de "+str(p))
	print("Tour, pied de la muraille, lettre, maison et caméra, erreurs ",erreurs)
	quit(int(erreurs>0))
