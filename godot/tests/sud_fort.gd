extends SceneTree
# Test de la route d'essai, également utilisable avec les maillages précalculés.
func _initialize():run.call_deferred()

func verifier(condition,texte):
	if not condition:
		push_error(texte)
		quit(1)

func course(h,s0,s1):
	var p=h.pos(h.axe(s0),s0)
	var long=0.
	for i in roundi(absf(s1-s0)*10):
		var s=s0+signf(s1-s0)*.1*(i+1)
		var q=h.pos(h.axe(s),s)
		var arrivee=h.borne(q,p)
		if h.distance_sol(arrivee).distance_to(h.distance_sol(q))>.01:
			verifier(false,"Obstacle à "+str(q))
			return
		long+=h.distance_sol(q).distance_to(h.distance_sol(p))
		p=q
	print("Course ",s0," à ",s1," = ",long," m")

func run():
	change_scene_to_file("res://route3d/essai/sud.tscn")
	await scene_changed
	var h=current_scene
	for taille in [Vector2i(844,390),Vector2i(390,844)]:
		root.size=taille
		await process_frame
		await process_frame
		for b in h.accueil.get_child(0).get_child(0).get_child(0).get_children():
			if b is Button:verifier(b.size.y>=44. and root.get_visible_rect().encloses(b.get_global_rect()),"Bouton hors champ")
	h.depart(0)
	course(h,0.,252.)
	course(h,252.,0.)
	var p=h.pos(-4.,h.sentier(-4.))
	for k in 700:
		var x=-4.-(k+1)*.1
		var q=h.pos(x,h.sentier(x))
		verifier(h.borne(q,p).distance_to(q)<.01,"Obstacle dans le sentier "+str(x))
		p=q
	for sens in [1,-1]:
		# Simuler l’approche et vérifier le cache avant la bascule avec les packs exportés.
		if ResourceLoader.exists("res://route3d/essai/camp.scn"):
			h.placer(235. if sens==1 else 274.)
			var attendu=1 if sens==1 else 2
			var debut=Time.get_ticks_msec()
			while h.reserves.size()<attendu and Time.get_ticks_msec()-debut<4000:
				await process_frame
			verifier(h.reserves.size()==attendu,"Préparation incomplète")
			print("Préparation ",attendu," ressources en ",Time.get_ticks_msec()-debut," ms")
		var depart=251.96 if sens==1 else 248.04
		h.placer(depart)
		h.vitesse=5.3
		h.direction=Vector3.FORWARD*sens
		h.cmd.dir=Vector2.UP
		h.cmd.yaw=0. if sens==1 else PI
		h.demande=5.3
		h.v0=5.3
		h.temps=.2
		h.trace.clear()
		var objet=weakref(h)
		await scene_changed
		h=current_scene
		verifier(not objet.get_ref() and h.fort==(sens==1),"Transition")
		await create_timer(.95).timeout
		if h.fort:
			course(h,248.,423.)
			course(h,423.,248.)
			verifier(not h.libre(Vector2(h.CENTRE,423.3),Vector2(h.CENTRE,425.)),"Porte sud")
			for s in range(260,426):
				var limite=h.rive(s)
				var bord=h.pos(limite-.34,s)
				verifier(h.borne(bord+Vector3.RIGHT*.5,bord).x<limite,"Rive "+str(s))
			for s in [281.,307.,362.,383.,386.,391.,406.,422.]:
				h.placer(s)
				for k in 24:
					h.cmd.yaw=k*TAU/24
					h.cadrer()
					for boite in h.volumes:
						verifier(not boite[2].has_point(boite[1]*h.cam.position),"Caméra "+str(s))
	print("Fin du contrôle")
	quit()
