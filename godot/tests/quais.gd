extends "../tests/iles.gd"

func run():
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	h=ville.heros
	ville.set_process(false)
	ville.get_node("Socle").set_physics_process(false)
	await physics_frame
	await physics_frame
	var place=ville.get_node("Place")
	for x in [-7.5,0.,7.5]:
		var z:float=-17.+place.coupe(Vector2(x,-17),Vector2.DOWN,place.rives.Place)+.68
		marche("ponton "+str(x),[Vector3(x,0,z+1),Vector3(x,0,z-7.3),Vector3(x,0,z+1)])
	for nom in ["Place","Chantier"]:
		var t:Transform3D=place.get_node("Ouvrages/Emmarchement"+nom).global_transform
		for x in [-.63,0.,.63]:
			h.position=t*Vector3(x,.08,-1.2)
			for signe:int in [1,-1]:
				for i in 65:
					h.velocity=t.basis.z*5.3*signe+Vector3.DOWN*3
					h.move_and_slide()
					verifie(h.position.y>-.8,nom+" chute")
				var p:Vector3=t.affine_inverse()*h.position
				print(nom," ",p)
				verifie((p.z>2.1 and p.z<2.6 and p.y<-.6) if signe==1 else p.z<-.6,nom+" palier ou remontée")
		for z in [.25,1.35,2.25]:
			for signe:int in [1,-1]:
				h.position=t*Vector3(0,.02,z)
				for i in 45:
					h.velocity=t.basis.x*5.3*signe+Vector3.DOWN*4
					h.move_and_slide()
				var p:Vector3=t.affine_inverse()*h.position
				verifie(absf(p.x)<1.07 and p.y>-.8,nom+" bord latéral")
	marche("pêcheurs",[Vector3(-61,0,-11.72),Vector3(-58,0,-11),Vector3(-55,0,-11.95),Vector3(-53,0,-12.7),Vector3(-45,0,-13.1)])
	# Promenades continues le long des nouveaux fronts de quai.
	for contour in [
		[[-40.5,30.28],[-33.58,35.59],[-28.8,37.58],[-20,42],[-13.03,44.485],[-5.99,47.33],[1.6,48.26]],
		[[-74,15],[-71,16],[-71,23],[-71,32],[-71,37],[-68,41],[-65.3,44.5],[-58,41],[-49.5,37.7],[-42,31.2],[-40.4,28.55],[-38.55,28.17],[-35.2,24.65],[-33.8,22.3],[-32.7,17.8],[-33.25,12.9],[-34.35,12.05],[-34.4,9.85],[-34.8,6.75],[-33.3,6.65]],

		[[32,13],[27.4,18.5],[28.7,22.6],[31.7,27.4],[33.6,28.0],[40,35.6],[47,43.2],[56,48],[62,50.2],[64.2,49],[65.4,47.5],[65.95,44.9],[66.62,44.0],[67.5,42.4],[69,38]],
		[[8,54.9],[16.4,59.9],[27.6,65.6],[36.2,70.3],[45.9,64.7],[54,59.5],[56.4,56.2],[48.7,52.1],[39.7,45.8],[30.7,38.2],[24.9,32.2]]]:
		var points=[]
		for p in contour: points.append(Vector3(p[0],0,p[1]))
		marche("promenade",points)
		points.reverse()
		marche("promenade retour",points)
	print("Échecs ",erreurs)
	quit(1 if erreurs else 0)
