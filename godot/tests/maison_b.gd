extends "../tests/iles.gd"
func run():
	ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s=ville.get_node("Socle")
	s.set_physics_process(false)
	h=s.heros
	await physics_frame
	await physics_frame
	var b=ville.get_node("MaisonCyclades")
	var chemin=[b.to_global(b.centre(0.)+Vector3.BACK*.55)]
	for i in 11:
		chemin.append(b.to_global(b.centre(i*.1)+Vector3.UP*3.12*i*.1))
	chemin.append(b.to_global(Vector3(-3.15,3.12,1.08)))
	chemin.append(b.to_global(Vector3(-2.26,3.12,1.18)))
	chemin.append(b.to_global(Vector3(-.72,3.12,1.38)))
	marche("montée",chemin)
	print("terrasse ",h.position)
	verifie(absf(h.position.y-3.12)<.15,"terrasse")
	chemin.reverse()
	marche("descente",chemin)
	verifie(h.position.y<.15,"retour sur la place")
	var route=[Vector3(-5,0,2.7),Vector3(-6,0,-1.7),Vector3(-10,0,-3.6),ville.get_node("HotelDeVille").to_global(Vector3(0,0,5)),ville.get_node("HotelDeVille/Entree").global_position]
	marche("mairie",route)
	route.reverse()
	marche("place",route)
	var quai=[Vector3(-12.9,0,-14.53),Vector3(-7.5,0,-14.7),Vector3(-4.,0,-14.8)]
	marche("quai nord",quai)
	quai.reverse()
	marche("quai retour",quai)
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
