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
	var galerie=ville.get_node("Place/GaleriePort")
	var passages=[[Vector3(-24,0,8),Vector3(-39,0,10.5)],[Vector3(-40,0,-58.5),Vector3(-41.7,0,-57.8),Vector3(-43.5,0,-55)],[Vector3(1,0,71),Vector3(4,0,70)]]
	for s in [-1,1]:
		var z=(galerie.A+galerie.fin(s*1.96))*.5
		passages.append([galerie.to_global(Vector3(0,0,z)),galerie.to_global(Vector3(2.85*s,0,z))])
	for trajet in passages:
		marche(str(trajet),trajet)
		trajet.reverse()
		marche(str(trajet),trajet)
	var monde=h.get_world_3d().direct_space_state
	var lieux=[Vector3(-10,0,71),Vector3(-4,0,76),Vector3(-20,0,77),Vector3(-33,0,9.5),Vector3(5,0,55),Vector3(3,0,70),Vector3(-42,0,-58)]
	for base in [Vector3(-4,0,76),Vector3(5,0,55),Vector3(-10,0,71),Vector3(-20,0,77)]:
		for i in 12:lieux.append(base+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12.)*.85)
	for x in range(25,30):
		for z in range(-32,-20):
			lieux.append(Vector3(x,0,z))
	var comptes=0
	for p in lieux:
		var pivot=p+Vector3.UP*1.28
		# Ne pas placer le héros dans un mur ou sous la terrasse.
		h.position=p+Vector3.UP*.06
		if h.test_move(h.global_transform,Vector3.ZERO,null,.001,true):continue
		print("site ",p)
		socle.cmd.pitch=.30
		for zoom in [4.1,9.5]:
			for i in 36:
				socle.cmd.yaw=TAU*i/36.
				var vue=socle.passage.cadre_quartier(p,pivot,pivot,.016,zoom)
				var hit=monde.intersect_ray(PhysicsRayQueryParameters3D.create(vue[1],vue[0],2))
				verifie(hit.is_empty(),"caméra "+str(p)+" "+str(hit.get("position")))
				comptes+=1
	print(comptes," angles contrôlés, erreurs ",erreurs)
	quit(int(erreurs>0))
