extends SceneTree
const Plan=preload("res://ville/plan.gd")
var ville
var h:CharacterBody3D
var erreurs:=0

func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

func verifie(ok:bool,msg:String):
	if not ok:
		erreurs+=1
		if erreurs<20: print("ÉCHEC ",msg)

func marche(nom:String,points:Array,guide:=false,ecart:=false):
	h.position=points.front()+Vector3(0,.1,0)
	h.velocity=Vector3.ZERO
	for i in 20:
		h.velocity=Vector3.DOWN*4
		h.move_and_slide()
	var cible:Vector3=points.back()
	var chemin:Array[Vector3]=[]
	chemin.assign(points)
	if ecart: chemin.pop_front()
	var n:=1
	var immobile:=0
	for i in 3300:
		var p:=h.position
		var but:Vector3=ville.prochain_point(p,chemin) if guide else points[n]
		var delta:Vector3=but-p
		delta.y=0
		if not guide and delta.length()<.22:
			if n==points.size()-1: return
			n+=1
			continue
		if guide and Vector2(p.x-cible.x,p.z-cible.z).length()<1.45: return
		h.velocity=delta.normalized()*5.3+Vector3.DOWN*.5
		h.move_and_slide()
		immobile=immobile+1 if h.position.distance_to(p)<.005 else 0
		if h.position.y<-.3 or immobile>12: break
	verifie(false,nom+" bloqué à "+str(h.position)+" vers "+str(cible))

func run():
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	h=ville.heros
	ville.set_process(false)
	ville.get_node("Socle").set_physics_process(false)
	await physics_frame
	await physics_frame
	for d in Plan.PONTS_PAYS+[Plan.SORTIE]:
		var a=Vector3(d[0],0,d[1])
		var b=Vector3(d[2],0,d[3])
		var u=(b-a).normalized()
		var nom="sud" if d==Plan.SORTIE else ("est" if a.x>0 else "ouest")
		var seuil=ville.get_node("Muraille").seuil(nom)
		marche("pont pays aller",[a-u,seuil.origin-u*.68])
		for i in 45:
			h.velocity=u*3.+Vector3.DOWN
			h.move_and_slide()
		var local=seuil.affine_inverse()*h.position
		verifie(local.z< -.28 and local.z> -.85,"collision "+nom+" "+str(local))
		marche("pont pays retour",[h.position,a-u])
	for i in Plan.PONTS.size():
		var d=Plan.PONTS[i]
		var a:=Vector3(d[0],0,d[1])
		var b:=Vector3(d[2],0,d[3])
		var u:=(b-a).normalized()
		marche("pont %d aller"%(i+1),[a-u,b+u])
		marche("pont %d retour"%(i+1),[b+u,a-u])
	var digue=[Vector3(-42,0,-38),Vector3(-44,0,-48),Vector3(-43.5,0,-55),Vector3(-40.6,0,-58.5),Vector3(-20.2,0,-58.5)]
	marche("digue",digue)
	var porte=ville.get_node("QuartierDuPhare/Porte")
	porte._process(0.)
	verifie(ville.dialogue.lieu==porte and ville.dialogue.bouton.text=="Frapper à la porte","gardien")
	if ville.dialogue.lieu==porte:
		ville.dialogue.ouvre(porte.texte.debut)
		verifie(ville.dialogue.ligne==0,"ouverture gardien")
		ville.dialogue.ferme()
	digue.reverse()
	marche("digue retour",digue)
	ville.installer_conseil()
	for dest in ["objectif","marche","maison","prospecteur","binome","rapport","retrouvailles"]:
		marche(dest,ville.trajet(dest),true)
	var ecart=ville.trajet("objectif")
	ecart.insert(0,Vector3(-52,0,13))
	marche("hors parcours",ecart,true,true)
	var boucle=[]
	for p in [[-6,1],[-17,3],[-25,8.2],[-33.2,9.6],[-46,10.8],[-46,20],[-39.6,31],[-34.3,35.3],[-20,42],[-4.7,47.7],[1,48.2],[7,47.5],[20,42.8],[27.8,33],[33.2,29.6],[43,23],[47,15],[45.8,9],[44,-1.5],[34,.4],[29,-9],[27,-13],[20.3,-9.85],[5,-2.5]]:
		boucle.append(Vector3(p[0],0,p[1]))
	marche("boucle",boucle)
	var hotel=ville.get_node("HotelDeVille")
	for circuit in [[[6.7,2.15],[-6.65,2.15]],[[6.7,4.3],[6.7,-4.2],[-10.15,-4.2],[-10.15,4.3],[6.7,4.3]]]:
		var points=[]
		for p in circuit: points.append(hotel.to_global(Vector3(p[0],0,p[1])))
		marche("palais",points)
		points.reverse()
		marche("palais retour",points)
	var place=ville.get_node("Place")
	var monde=h.get_world_3d().direct_space_state
	var nb:=0
	for nom in place.rives:
		var trace=place.rives[nom]
		for i in trace.size():
			var a:Vector3=place.point(trace[i-1])
			var b:Vector3=place.point(trace[i])
			var dir:=(b-a).normalized().cross(Vector3.UP)
			var n:=ceili(a.distance_to(b)/.15)
			for j in n:
				var p:=a.lerp(b,(j+.5)/n)+Vector3.UP*1.65
				nb+=1
				var ok:=not monde.intersect_ray(PhysicsRayQueryParameters3D.create(p-dir*.6,p+dir*.6,1,[h.get_rid()])).is_empty()
				if not ok:
					for zone in place.passages:
						if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),zone): ok=true
				verifie(ok,nom+" "+str(p))
	var rue := [Vector3(-34.3,0,35.3),Vector3(-20,0,42),Vector3(-4.7,0,47.7)]
	marche("rue du Héros",rue)
	rue.reverse()
	marche("rue du Héros retour",rue)
	# Les anciens interstices sont fermés. Vérifier les deux autres rues.
	for chemin in [[Vector3(-46,0,10.8),Vector3(-60,0,12),Vector3(-74,0,15.5)],
			[Vector3(7,0,47.5),Vector3(20,0,42.8),Vector3(27.8,0,33)]]:
		marche("aller "+str(chemin[0]),chemin)
		chemin.reverse()
		marche("retour "+str(chemin[0]),chemin)
	var socle = ville.get_node("Socle")
	for i in 360:
		var v := Vector3.BACK.rotated(Vector3.UP,deg_to_rad(i))*10.
		for rayon in [2.69,3.,5.,8.,12.]:
			var p := Vector3(rayon,0,0)
			var fin = p+v*socle._limite_bassin(p,v)
			verifie(Geometry3D.get_closest_point_to_segment(Vector3.ZERO,p,fin).length()>2.519,"bassin")
	ville.devant_maison()
	var matin := h.position
	ville.passer("maison")
	for scene in ["enveloppe","lettre","lettre_suite","prospecteur"]:
		ville.suite_conseil()
		verifie(ville.etape==scene,"lettre "+scene)
	marche("matin",[matin]+ville.trajet("retrouvailles").slice(1),true)
	print("10 ponts A/R, gardien, boucle, guides, ",nb," points du rivage. Échecs ",erreurs)
	quit(int(erreurs>0))
