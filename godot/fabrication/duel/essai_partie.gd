extends Node
# Joue des parties entières en touchant l'écran, comme un doigt. Échoue si le duel se bloque.
var d; var fautes := 0; var glisses := 0; var blocages := 0; var sorts := 0
func _ready() -> void:
	seed(int(OS.get_environment("GRAINE"))); Engine.time_scale = 12
	d = load("res://duel/duel.tscn").instantiate(); add_child(d)
	for g in 3: await partie(g)
	print("parties : ", "TOUT EST BON" if fautes == 0 else "RATÉ", " ; glissés %d, sorts ciblés %d, blocages %d" % [glisses, sorts, blocages]); get_tree().quit(1 if fautes else 0)

func attendre(s: float) -> void: await get_tree().create_timer(s).timeout
func doigt(p: Vector2, vers = null) -> void:
	var m: Transform2D = get_viewport().get_final_transform()
	var e := InputEventScreenTouch.new(); e.pressed = true; e.position = m * p; Input.parse_input_event(e); await get_tree().process_frame
	if vers != null:
		for k in 4:
			var g := InputEventScreenDrag.new(); g.position = m * p.lerp(vers, (k + 1) / 4.0); Input.parse_input_event(g); await get_tree().process_frame
		p = vers
	e = InputEventScreenTouch.new(); e.pressed = false; e.position = m * p; Input.parse_input_event(e); await get_tree().process_frame
func bouton(id: String) -> void:
	for b in d.boutons():
		if b.id == id: await doigt(b.r.get_center()); return
	fautes += 1; print("bouton absent : ", id, " en ", d.etat)
# Un point de la carte qui n'est pas caché par une autre.
func point(c) -> Vector2:
	var n = d.noeuds[c]
	for x in [-85, -60, 0, 60]:
		for y in [-120, -80, 0]:
			var p: Vector2 = n.to_global(Vector2(x, y))
			if d.carte_en(p) == c and not d.barre_en(p) and d.bouton_en(p) == "": return p
	return n.position

func partie(g: int) -> void:
	var debut := Time.get_ticks_msec(); var essais := 0
	await attendre(0.6)
	if g == 1: await bouton("changer"); await attendre(0.6)
	await bouton("garder"); await attendre(1.5)
	while d.etat != "fin":
		if Time.get_ticks_msec() - debut > 40000: fautes += 1; print("BLOQUÉ en ", d.etat, " tour ", d.tour); return
		match d.etat:
			"moi":
				var r = d.R; var jouables: Array = r.j[0].main.filter(func(c): return r.empechement(0, c) == "")
				jouables.sort_custom(func(a, b): return (100 if a.m.type == "energie" else a.m.cout) > (100 if b.m.type == "energie" else b.m.cout))
				var prets: Array = r.j[0].plateau.filter(r.peut_attaquer); essais += 1
				if jouables.size() and essais < 400:
					var c = jouables[0]
					if randf() < 0.5: glisses += 1; await doigt(point(c), Vector2(d.W * 0.6, d.H * 0.45))
					else:
						await doigt(point(c)); await attendre(0.3)
						if d.zoom == null: fautes += 1; print("pas de grande carte"); return
						await bouton("jouer")
					if d.etat == "moi" and c in r.j[0].main: fautes += 1; print("carte non jouée ", c.cle)
				elif prets.size() and randf() < 0.85:
					for c in prets:
						if randf() < 0.8: await doigt(point(c)); await attendre(0.2)
					await bouton("principal")
				else: await bouton("principal")
			"cible":
				sorts += 1
				if d.R.j[1].plateau.size() and randf() < 0.7: await doigt(point(d.R.j[1].plateau[0]))
				else: await doigt(d.place[1].portrait)
			"bloc":
				for c in d.R.j[0].plateau:
					if d.R.peut_bloquer(c) and randf() < 0.6:
						await doigt(point(c)); await attendre(0.2)
						if d.assaillants.size() > 1: await doigt(point(d.assaillants[randi() % d.assaillants.size()])); await attendre(0.2)
						blocages += 1
						if not d.blocs.has(c): fautes += 1; print("blocage non pris")
				await bouton("principal")
		await attendre(0.4)
	await attendre(2.0)
	for c in d.noeuds:
		if not (c in d.R.j[0].main or c in d.R.j[0].plateau or c in d.R.j[1].plateau or c in d.R.j[0].energies or c in d.R.j[1].energies): fautes += 1; print("carte fantôme ", c.cle)
	print("partie %d : %s, %d à %d" % [g, "gagnée" if d.R.gagnant == 0 else "perdue", d.R.j[0].pv, d.R.j[1].pv])
	await bouton("rejouer")
