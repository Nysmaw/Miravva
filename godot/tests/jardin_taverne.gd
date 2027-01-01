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
	verifie(not ville.has_node("Riche/Maison9") and not ville.has_node("Place/Port/MaisonSimple"),"maisons déposées")
	verifie(ville.get_node("Masquage").actif,"table de masquage")
	var attendus=[
		["Rues/Volets9",-54.41,34.62,209.8],
		["Rues/Terrasse10",-58.5,36.97,209.8],
		["Rues/Volets11",-62.6,39.31,209.8],
		["Rues/Terrasse15",-65.9,8.17,13.75],
		["Rues/Terrasse16",-61.3,7.03,13.75],
		["Artisans/Tonnelier",-49.86,32.01,209.8]]
	for attendu in attendus:
		var b=ville.get_node(attendu[0])
		verifie(b.global_position.distance_to(Vector3(attendu[1],0,attendu[2]))<.001,attendu[0]+" position")
		verifie(absf(angle_difference(b.global_rotation.y,deg_to_rad(attendu[3])))<.0001,attendu[0]+" rotation")
		verifie(not b.find_children("*","CollisionShape3D",true,false).is_empty(),attendu[0]+" collision")
	var parcours={
		"rue et porte ouest":[[-42,10],[-52,11.8],[-62,13],[-73.9,15.9]],
		"passage":[[-44,19],[-43.8,24.3],[-46.55,24.55],[-50.825,24.825],[-56,25]],
		"jardin":[[-56,25],[-64,25],[-69,26],[-69,34],[-65,35],[-55,30],[-53,27],[-56,25]],
		"muraille et quai sud":[[-73.9,15.9],[-71,16],[-71,23],[-72.5,32],[-71,37],[-68,41],[-65.3,44.5],[-58,41],[-50,36.8]],
		"terrasse et taverne":[[-55.5,12],[-57,8],[-57.5,5],[-57.8,2],[-58,1]]
	}
	for nom in parcours:
		var trajet=[]
		for p in parcours[nom]:trajet.append(Vector3(p[0],0,p[1]))
		marche(nom,trajet)
		trajet.reverse()
		marche(nom+" retour",trajet)
	print("Jardin de la Taverne, ",parcours.size()," allers-retours, erreurs ",erreurs)
	quit(int(erreurs>0))
