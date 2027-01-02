extends "../tests/iles.gd"
# Tour de la maison à la treille, passage sous la vigne et chemins voisins.
func run():
	ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s=ville.get_node("Socle")
	s.set_physics_process(false)
	h=s.heros
	await physics_frame
	await physics_frame
	var m=ville.get_node("MaisonTreille")
	var tour=[]
	for p in [Vector3(-.58,0,2.75),Vector3(-1.2,0,2.55),Vector3(-1.2,0,3.6),Vector3(-3.0,0,3.5),Vector3(-3.8,0,2.85),Vector3(-3.95,0,2.1),Vector3(-4.9,0,1.9),Vector3(-4.9,0,-.4),Vector3(-3.4,0,-2.2),Vector3(0,0,-2.3),Vector3(3.1,0,-2.1),Vector3(3.1,0,2.6),Vector3(.8,0,3.1)]:
		tour.append(m.to_global(p))
	marche("tour",tour)
	tour.reverse()
	marche("tour inverse",tour)
	verifie(h.position.y<.2,"retour au sol")
	var quai=[Vector3(-3,0,-15.3),Vector3(6,0,-15.6),Vector3(11,0,-17.)]
	marche("pontons",quai)
	var academie=[Vector3(8.5,0,-3.5),Vector3(13,0,-7.5),Vector3(18.5,0,-10.2)]
	marche("académie",academie)
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
