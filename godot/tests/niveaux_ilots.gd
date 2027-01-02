extends SceneTree
var erreurs := 0
func verifier(ok:bool, info:String):
	if not ok:
		erreurs += 1
		push_error(info)

func _initialize(): run.call_deferred()

func run():
	var ville = load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var m = ville.get_node("Masquage")
	var s = ville.get_node("Socle")
	m.activer(true)
	var l = m.ilots
	var nombre := get_node_count()
	var p := Vector3(-3,0,6)
	l.actualiser(p,p+Vector3.UP*3,p,.016)
	print(l.niveaux," lots ",l.formes.size()," maisons ",l.maisons.size())
	verifier(l.niveaux.Place==l.PROCHE and l.niveaux.Taverne==l.VOISIN and l.niveaux.Caserne==l.LOIN,"place")
	verifier(l.formes.size()==11 and l.maisons.size()==7,"sélection des lots")
	var t:float = l.taverne.t
	for i in 5: l.actualiser(p,p+Vector3.UP*3,p,.016)
	verifier(t==l.taverne.t,"cadence")
	l.actualiser(p,p+Vector3.UP*3,p,.016)
	verifier(t<l.taverne.t,"enseigne voisine")
	t = l.taverne.t
	for nom in l.phares:
		p = l.phares[nom]
		l.actualiser(p,p+Vector3.UP*3,p,.5)
		verifier(l.niveaux[nom]==l.PROCHE and l.taverne.t==t,"phare")
	for i in l.Plan.PONTS.size():
		var a = l.Plan.PONTS[i]
		p = Vector3(a[0]+a[2],0,a[1]+a[3])*.5
		l.actualiser(p,p+Vector3.UP*3,p,.016)
		for rive in l.LIENS[i]: verifier(l.niveaux[rive]==l.PROCHE,"pont "+str(i))
		for f in l.formes: verifier(f[0].mesh==f[2][l.niveaux[f[1]]],"variante")
	# Comparer les contrôles d'occlusion en marche à leur résultat sans suspension.
	var controles := 0
	var suspensions := 0
	s.cam.make_current()
	for a in l.Plan.PONTS:
		for pas in 61:
			p = Vector3(a[0],0,a[1]).lerp(Vector3(a[2],0,a[3]),pas/60.)
			s.heros.position = p
			s.heros.reset_physics_interpolation()
			s.cible = p + Vector3.UP*1.28
			s.cam.position = p + Vector3.UP*3 + Vector3.BACK.rotated(Vector3.UP,pas*.4)*6.
			for e in l.maisons:
				if e[0].is_processing(): e[0]._process(0.)
			l.actualiser(p,s.cam.position,s.cible,.016)
			for e in l.maisons:
				var avant:bool = e[0].visible
				if not e[0].is_processing(): suspensions += 1
				e[0]._process(0.)
				verifier(avant==e[0].visible,"occultation "+str(e[0].name))
				controles += 1
	print(controles," contrôles des maisons, dont ",suspensions," suspendus")
	verifier(suspensions>0,"aucune suspension")
	for mode in ["mur","cinematique","option"]:
		p = Vector3(-43,0,-26)
		l.actualiser(p,p+Vector3.UP*3,p,.016)
		verifier(not l.taverne.is_processing(),"pause")
		if mode=="mur": l.actualiser(Vector3.UP*7.6,Vector3.UP*10,p,.016)
		elif mode=="cinematique":
			s.cmd.visible=false
			m._process(.016)
		else: m.activer(false)
		verifier(l.niveaux.is_empty() and l.taverne.is_processing(),mode)
		for f in l.formes: verifier(f[0].mesh==f[2][0],mode)
		for e in l.maisons: verifier(e[0].is_processing(),mode)
	verifier(nombre==get_node_count(),"nœuds résidents")
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
