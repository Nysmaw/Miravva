extends "../tests/iles.gd"

func run():
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	h=ville.heros
	ville.set_process(false)
	var socle=ville.get_node("Socle")
	socle.set_physics_process(false)
	await physics_frame
	await physics_frame
	var marche_ville=ville.get_node("Marche")
	var triangles:int=marche_ville.get_node("Halle").mesh.get_faces().size()/3
	print("Halle seule ",triangles)
	verifie(triangles<=12000,"budget")
	var ajout=marche_ville.get_node("Etals").get_meta("triangles_ajoutes")
	print("Marchandises et deux étals ",ajout)
	verifie(ajout<=6000,"marchandises")
	# Les poteaux restent à 4,80 m de l'axe, les comptoirs à 2,90 et 3,06.
	for points in [[Vector3(46,0,24.2),Vector3(49.5,0,24.2),Vector3(49.5,0,26.2),Vector3(54,0,26.2),Vector3(56,0,24.2),Vector3(69,0,24.2)],[Vector3(60,0,15.2),Vector3(60,0,33.2)]]:
		marche("traversée",points)
		points.reverse()
		marche("retour",points)
	for s in [-1,1]:
		for x in [52.85,57.5,63.5]:
			var tour=[]
			for v in [[-2.,2.],[2.,2.],[2.,3.91],[-2.,3.91],[-2.,2.]]:
				tour.append(Vector3(x+v[0],0,24.2+s*v[1]))
			marche("tour étal "+str(x),tour)
	marche("tour marchande",[Vector3(50,0,22.2),Vector3(53.5,0,22.2),Vector3(53.5,0,26.2),Vector3(50,0,26.2),Vector3(50,0,22.2)])
	for d in [Vector2(7.56,3.96),Vector2(9.4,6.12)]:
		var tour=[]
		for signe in [[-1,-1],[1,-1],[1,1],[-1,1],[-1,-1]]:
			tour.append(Vector3(58.4+d.x*signe[0],0,24.2+d.y*signe[1]))
		marche("halle "+str(d),tour)
		tour.reverse()
		marche("halle retour "+str(d),tour)
	# Deux inclinaisons, en frôlant les socles et au milieu des quatre accès.
	for position in [Vector3(58.4,0,24.2),Vector3(51.16,0,19.4),Vector3(55.7,0,28.2),Vector3(60,0,18.3),Vector3(60,0,30.1),Vector3(49,0,24.2),Vector3(68,0,24.2)]:
		h.position=position
		h.reset_physics_interpolation()
		socle.cible=position+Vector3.UP*1.9
		for pitch in [.12,.95]:
			for i in 180:
				socle.cam.position=socle.cible+Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,TAU*i/180.)*9.5
				marche_ville._process(1./60.)
				var c:Vector3=socle.cam.global_position
				verifie(c.y<3.1,"sous la charpente "+str(c))
				for x in [50.4,55.7,61.1,66.4]:
					for z in [19.4,29.]:
						var p:=Vector2(x,z)
						var contact:=Geometry2D.get_closest_point_to_segment(p,Vector2(c.x,c.z),Vector2(position.x,position.z))
						verifie(contact.distance_to(p)>.36,"poteau "+str(c))
	# Entrées et sorties à 5,3 m/s avec le décalage habituel du suivi.
	for direction in [Vector3.RIGHT, Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
		var depart:=Vector3(59.3,0,26.05)-Vector3(direction)*16.
		var precedent:Vector3
		var saut:=0.
		marche_ville.recul=1.
		socle.cible=depart+Vector3.UP*1.9
		for i in 364:
			h.position=depart+direction*(5.3*i/60.)
			h.reset_physics_interpolation()
			socle.cible=socle.cible.lerp(h.position+Vector3.UP*1.9,1.-exp(-7./60.))
			socle.cam.position=socle.cible-direction*9.08+Vector3.UP*2.81
			marche_ville._process(1./60.)
			var c:Vector3=socle.cam.position
			if i>0: saut=maxf(saut,c.distance_to(precedent))
			precedent=c
			if absf(c.x-58.4)<9.4 and absf(c.z-24.2)<6.:
				verifie(c.y<3.6,"toiture")
		print("Pas caméra maximal à 60 Hz ",direction," ",saut)
	var m=ville.marchande
	verifie(m.global_position.is_equal_approx(Vector3(52.76,0,24.2)) and m.rayon==2.55,"place")
	ville.passer("marche")
	h.position=Vector3(50.7,0,24.2)
	m._process(.016)
	var d=m.fenetre
	verifie(d.lieu==m,"Parler")
	d.ouvre(m.texte.debut)
	verifie(d.passage.lignes[0][0]=="La marchande","dialogue")
	d.ferme()
	verifie(ville.etape=="maison","suite")
	print("Échecs ",erreurs)
	quit(1 if erreurs else 0)
