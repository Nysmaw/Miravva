extends Control
signal termine(interlocuteur: Node)
var prenom := "":
	set(valeur):
		prenom = valeur
		Boite.heros = valeur
# Bouton d'action et fenêtre de dialogue. Les textes viennent d'un fichier .json, le même pour le jeu web.
var commandes: Control
var lieu: Node = null
var passage: Dictionary
var ligne := -1
var lettres := 0.0
var zones: Array = []     # [rectangle, action] touchables en ce moment
var bouton := Label.new()
var cadre := Boite.new()
var mots := cadre.mots
var suite := Label.new()    # bouton de fin, seulement si `reponse` est donnée
var reponse := ""
var choix: Array[Label] = []

func style(fond: Color, bord: Color, rayon := 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond; s.border_color = bord; s.set_border_width_all(2); s.set_corner_radius_all(rayon)
	s.content_margin_left = 18; s.content_margin_right = 18; s.content_margin_top = 9; s.content_margin_bottom = 9
	return s

func etiquette(l: Label, taille: int, couleur: Color) -> void:
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = MOUSE_FILTER_IGNORE

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	etiquette(bouton, 18, Color("fff4d8"))
	bouton.add_theme_stylebox_override("normal", style(Color(.06, .30, .46, .94), Color("ffd27a"), 24))
	add_child(bouton)
	cadre.add_child(suite)
	add_child(cadre)
	bouton.hide(); cadre.hide()

func propose(l: Node, action: String) -> void:
	if ligne >= 0 or lieu == l: return
	lieu = l
	bouton.text = action
	bouton.reset_size()
	bouton.show()

func retire(l: Node) -> void:
	if lieu == l and ligne < 0:
		lieu = null
		bouton.hide()

func ouvre(id: String) -> void:
	passage = lieu.texte.passages[id]
	ligne = 0
	lettres = 0
	bouton.hide(); cadre.show()
	commandes.libre(false)
	_affiche()

func ferme() -> void:
	ligne = -1
	cadre.hide()
	commandes.libre(true)
	lieu.vu = true
	var ancien := lieu
	lieu = null
	termine.emit(ancien)

func _affiche() -> void:
	for c in choix: c.queue_free()
	choix.clear()
	var l: Array = passage.lignes[ligne]
	cadre.dit(l[0], str(l[1]).replace("{nom}", prenom))
	mots.visible_characters = 0

func _fini() -> bool:
	return lettres >= mots.text.length()

func _process(dt: float) -> void:
	var bas := 18.0
	if ligne < 0:
		bouton.position = Vector2((size.x - bouton.size.x) / 2 + (60 if size.x > size.y else 0), size.y - bouton.size.y - bas - (0 if size.x > size.y else 270))
		return
	lettres += dt * 42
	mots.visible_characters = int(lettres)
	var derniere: bool = ligne == passage.lignes.size() - 1
	if _fini() and derniere and passage.has("choix") and choix.is_empty():
		for c in passage.choix:
			var b := Label.new()
			b.text = c[0]; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cadre.add_child(b); choix.append(b)
	suite.text = reponse
	suite.visible = _fini() and reponse != ""
	cadre.fleche.visible = _fini() and reponse == "" and choix.is_empty()
	# Les boutons sont mesurés d'abord : la boîte grandit avec eux.
	var k := Boite.echelle(size)
	var l := minf(size.x - 28 * k, 740 * k) - 48 * k
	var bas_boite := 0.
	for b in choix:
		habille(b, k)
		b.custom_minimum_size.x = l; b.size = Vector2(l, 0)
		bas_boite += b.size.y + 8 * k
	if reponse != "":
		habille(suite, k)
		suite.reset_size()
		bas_boite = suite.size.y + 8 * k
	cadre.place(size, bas_boite)
	var y := cadre.size.y - bas_boite - 10 * k
	for b in choix:
		b.position = Vector2(24 * k, y)
		y += b.size.y + 8 * k
	suite.position = Vector2(cadre.size.x - 24 * k - suite.size.x, y)

func habille(b: Label, k: float) -> void:
	etiquette(b, roundi(20 * k), Color("fff4d8"))
	b.add_theme_font_override("font", Boite.police(Boite.PAROLE, 800))
	var s := Boite.fond(Color("155278"), Color("fabc58"), 14 * k, 2 * k)
	s.content_margin_left = 18 * k; s.content_margin_right = 18 * k
	s.content_margin_top = 8 * k; s.content_margin_bottom = 8 * k
	b.add_theme_stylebox_override("normal", s)

func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch and e.pressed): return
	if ligne < 0:
		if lieu and bouton.visible and bouton.get_global_rect().grow(8).has_point(e.position):
			get_viewport().set_input_as_handled()
			ouvre(lieu.texte.ensuite if lieu.vu and lieu.texte.has("ensuite") else lieu.texte.debut)
		return
	get_viewport().set_input_as_handled()
	if not _fini():
		lettres = mots.text.length()
	elif ligne < passage.lignes.size() - 1:
		ligne += 1; lettres = 0; _affiche()
	elif passage.has("choix"):
		for i in choix.size():
			if choix[i].get_global_rect().grow(3).has_point(e.position):
				ouvre(passage.choix[i][1]); return
	else: ferme()
