extends "res://duel/duel.gd"

signal terminee
var guide: Dictionary
var pluie := false
var consigne_longue := false
var variations := {}
var en_vol: Regles.Carte
var phase := ""
var cible: Regles.Carte
var rappel := 0.
var bulle: Rect2

func nouvelle_partie() -> void:
	retrait_main = 74
	hud.portrait = preload("images/professeur.png")
	hud.moi = preload("images/heros.png")
	hud.adversaire = guide.professeur
	hud.element = "eau"
	R = Regles.new("eau", "eau")
	for i in 2:
		var j := R.j[i]
		j.pioche.clear()
		j.main.clear()
		var cartes := ["energie_eau","energie_eau","mur_eau"] if i == 0 else ["energie_eau","pel_eau"]
		if pluie:
			cartes = ["energie_eau","energie_eau","pluie"] if i == 0 else []
			var creature := Regles.Carte.new("mur_eau" if i == 0 else "pel_eau")
			creature.h = 3
			j.plateau.append(creature)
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

	if pluie or consigne_longue:
		bulle.size.y = 144
		if couche:
			bulle.position.y = H/2 - 88
			bulle.size.x = 316
		else:
			# Libérer le haut du plateau pour la consigne.
			bulle.position.y = 64
			var h := minf(160, (H - 460)/2)
			for i in 2:
				place[i].h_creature = h
				place[i].creatures.y = 216+h/2 if i else H-230-h/2
			pos_message.y = (place[0].creatures.y + place[1].creatures.y)/2
		if R: placer(0)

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
	# En tournant le téléphone pendant l’animation, ne pas recréer le sort
	# que jeter() a retiré du plateau avant de le défausser.
	var retire := en_vol != null and not noeuds.has(en_vol)
	super(duree)
	if retire and noeuds.has(en_vol):
		noeuds[en_vol].queue_free()
		noeuds.erase(en_vol)
	for c in noeuds:
		var n: Carte = noeuds[c]
		n.z_index = 65 if c == cible else mini(n.z_index, 45)

func boutons() -> Array:
	var b: Dictionary = super()[0]
	b.t = guide.bloquer if phase in ["bloc","confirmer"] else guide.passer
	b.actif = phase in ["fin1","fin2","confirmer"]
	return [b]

func _dessine_voile() -> void:
	if not variations.is_empty():
		for i in 2:
			var valeur: int = variations[i]
			var col := Style.VERT if valeur>0 else Style.ROUGE
			var ligne: Dictionary = place[i]
			var centre: Vector2 = ligne.creatures+Vector2(ligne.h_creature*.352+51,0)
			voile.draw_style_box(Style.boite(Color("102437"),18,col,3,7),Rect2(centre-Vector2(39,33),Vector2(78,66)))
			Style.texte(voile,"%+d" % valeur,centre.x,centre.y,40,col)
		return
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
	Style.texte(voile,t[0],centre.x,centre.y-(48 if pluie or consigne_longue else 33),22,Color("155478"))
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
	if pluie and phase=="pluie":
		glisse = glisse and Rect2(0,60,W,H-60-(140 if couche else 175)).has_point(p)
		if couche and p.x<230: glisse=false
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
	if avant=="pluie": en_vol=carte
	await jouer(carte)
	en_vol=null
	match avant:
		"energie": guider("fin1")
		"deuxieme": guider("pluie" if pluie else "mur", R.j[0].main[0])
		"mur": guider("fin2")
		"pluie": terminee.emit()

# jeter() a déjà appliqué Regles.lancer. Lire le journal du même sort
# pour afficher les deux variations ensemble, même après une rotation.
func montrer() -> void:
	if not pluie:
		await super()
		return
	for note in R.journal:
		if note.t != "vie": continue
		var i := 0 if note.c in R.j[0].plateau else 1
		var n: Carte = noeuds[note.c]
		n.rafraichir()
		n.eclair(.55)
		variations[i] = note.n
	R.journal.clear()
	placer()
	voile.queue_redraw()
	await effets.pluie(Rect2(0,0,W,H),"eau",1.65)

func professeur():
	var premier := phase == "fin1"
	guider("")
	tour = 1
	R.debut_tour(1, true)
	var prof := R.j[1]
	if pluie:
		tour = 0
		R.debut_tour(0, true)
		guider("deuxieme", R.j[0].main[0])
	elif premier:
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
	apres_bloc()

func apres_bloc():
	terminee.emit()
