extends "res://duel/duel.gd"

signal terminee
var guide: Dictionary
var phase := ""
var cible: Regles.Carte
var rappel := 0.
var bulle: Rect2

func nouvelle_partie() -> void:
	retrait_main = 74
	hud.portrait = preload("images/professeur.png")
	hud.adversaire = guide.professeur
	hud.element = "eau"
	R = Regles.new("eau", "eau")
	for i in 2:
		var j := R.j[i]
		j.pioche.clear()
		j.main.clear()
		var cartes := ["energie_eau","energie_eau","mur_eau"] if i == 0 else ["energie_eau","pel_eau"]
		for cle in cartes: j.main.append(Regles.Carte.new(cle))
		j.taille_main = j.main.size()
	R.debut_tour(0, true)
	guider("energie", R.j[0].main[0])
	placer(0)

func _taille() -> void:
	# La rotation annule le geste, jamais le tour en cours.
	relacher()
	super()
	if couche:
		place[1].info.x = 168
		for p in place: p.h_creature = minf(188, p.h_creature)
	var largeur := minf(W - 32, 346)
	bulle = Rect2(14, H / 2 - 65, largeur, 114) if couche else Rect2((W - largeur)/2, 68, largeur, 114)

func relacher():
	doigt = -1
	sous = null
	tenue = null

func guider(id: String, carte: Regles.Carte = null):
	relacher()
	rappel = 0
	phase = id
	cible = carte
	passer("bloc" if id in ["bloc","confirmer"] else ("attente" if id.is_empty() else "moi"))
	voile.queue_redraw()

func halo_de(c, _i: int) -> Color:
	return Style.OR if c == cible else Color.TRANSPARENT

func placer(duree := .32) -> void:
	super(duree)
	for c in noeuds:
		var n: Carte = noeuds[c]
		n.z_index = 65 if c == cible else mini(n.z_index, 45)

func boutons() -> Array:
	var b: Dictionary = super()[0]
	b.t = guide.bloquer if phase in ["bloc","confirmer"] else guide.passer
	b.actif = phase in ["fin1","fin2","confirmer"]
	return [b]

func _dessine_voile() -> void:
	if phase == "": return
	voile.draw_rect(Rect2(0,0,W,H), Color("100d2277"))
	var b: Dictionary = boutons()[0]
	if b.actif:
		voile.draw_style_box(Style.boite(Style.OR,16,Style.CREME,2,12,Color(Style.OR,.6)), b.r.grow(4))
		Hud.bouton(voile,b)
	if tenue: return
	var t: Array = guide["bloc" if phase == "confirmer" else phase]
	var centre := bulle.get_center()
	voile.draw_style_box(Style.boite(Style.CREME,18,Style.OR,2,8), bulle)
	Style.texte(voile,t[0],centre.x,centre.y-33,22,Color("155478"))
	var lignes := Carte.couper(guide.rappel if rappel > 0 else t[1],18,bulle.size.x-28)
	for k in lignes.size():
		Style.texte(voile,lignes[k],centre.x,centre.y+14+(k-(lignes.size()-1)*.5)*21,18,Style.BOIS)

func _process(dt: float) -> void:
	# Aucun zoom par appui long pendant une consigne.
	if rappel > 0:
		rappel -= dt
		if rappel <= 0: voile.queue_redraw()

func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	get_viewport().set_input_as_handled()
	if phase == "": return
	if e is InputEventScreenTouch and e.pressed and e.index == doigt:
		relacher()
		placer(0)
	super(e)

func _appui(p: Vector2) -> void:
	debut = p
	sous = cible if cible and noeuds[cible].contient(p) else null

func _glisse(p: Vector2) -> void:
	super(p)
	if tenue:
		tenue.z_index = 65
		voile.queue_redraw()

func _lache(p: Vector2, annule: bool) -> void:
	var glisse := tenue != null and p.y <= H - (140 if couche else 175)
	var touche: bool = sous != null and noeuds[sous].contient(p)
	var bouton := bouton_en(debut) != "" and bouton_en(p) != ""
	relacher()
	if not annule:
		if glisse:
			poser()
			return
		if phase == "bloc" and touche:
			blocs[cible] = assaillants[0]
			guider("confirmer")
			return
		if bouton:
			if phase == "confirmer": frapper_mur()
			else: professeur()
			return
		rappel = 1.15
	placer(.15)
	voile.queue_redraw()

func poser():
	var avant := phase
	var carte := cible
	guider("")
	passer("moi")
	await jouer(carte)
	match avant:
		"energie": guider("fin1")
		"deuxieme": guider("mur", R.j[0].main[0])
		"mur": guider("fin2")

func professeur():
	var premier := phase == "fin1"
	guider("")
	tour = 1
	R.debut_tour(1, true)
	var prof := R.j[1]
	if premier:
		var energie := prof.main[0]
		noeud(energie, place[1].portrait)
		R.poser_energie(1, energie)
		placer()
		await attendre(.75)
		var petit := prof.main[0]
		await reveler(petit, "")
		await arriver(1, petit)
		await attendre(.45)
		tour = 0
		R.debut_tour(0, true)
		guider("deuxieme", R.j[0].main[0])
	else:
		assaillants = [prof.plateau[0]]
		placer()
		await attendre(.65)
		guider("bloc", R.j[0].plateau[0])

func frapper_mur():
	var petit = assaillants.pop_back()
	var mur := R.j[0].plateau[0]
	blocs.clear()
	guider("")
	await attendre(.25)
	# Une rotation interrompt les tweens de placement. La règle se résout
	# sur une durée fixe pour ne jamais attendre un tween annulé.
	var n: Carte = noeuds[petit]
	n.z_index = 45
	n.aller(noeuds[mur].position - Vector2(0, place[0].h_creature*.45), n.scale.x, 0, .24, Tween.TRANS_QUAD)
	await attendre(.24)
	effets.impact(noeuds[mur].position, "eau", 1.2)
	R.frapper(1, petit, [mur])
	await montrer()
	await attendre(1.05)
	terminee.emit()
