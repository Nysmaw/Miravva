extends Control
signal termine(interlocuteur: Node)
var prenom := ""
# Bouton d'action et fenêtre de dialogue. Les textes viennent d'un fichier .json, le même pour le jeu web.
var commandes: Control
var lieu: Node = null
var passage: Dictionary
var ligne := -1
var lettres := 0.0
var zones: Array = []     # [rectangle, action] touchables en ce moment
var bouton := Label.new()
var cadre := Panel.new()
var nom := Label.new()
var mots := Label.new()
var suite := Label.new()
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
	cadre.add_theme_stylebox_override("panel", style(Color("fff3d9f7"), Color("d99a4e")))
	cadre.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cadre)
	etiquette(nom, 15, Color("1f66b0")); cadre.add_child(nom)
	etiquette(mots, 19, Color("40281a")); mots.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cadre.add_child(mots)
	etiquette(suite, 14, Color("a3703c")); suite.text = "Toucher pour continuer"; cadre.add_child(suite)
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
	nom.text = l[0]
	mots.text = str(l[1]).replace("{nom}", prenom)
	mots.add_theme_color_override("font_color", Color("40281a") if l[0] != "" else Color("8a6240"))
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
			etiquette(b, 17, Color("fff4d8"))
			b.add_theme_stylebox_override("normal", style(Color("1f66b0"), Color("ffd27a"), 14))
			b.text = c[0]; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cadre.add_child(b); choix.append(b)
	# Mise en place : la fenêtre grandit avec son texte et ses réponses.
	var l := minf(size.x - 28, 640)
	mots.position = Vector2(20, 36 if nom.text != "" else 18); mots.size.x = l - 40
	nom.position = Vector2(20, 12)
	var y := mots.position.y + mots.get_line_count() * mots.get_line_height() + 12
	for b in choix:
		b.position = Vector2(20, y); b.custom_minimum_size.x = l - 40; b.size = Vector2(l - 40, 0)
		y += b.size.y + 7
	suite.visible = _fini() and choix.is_empty()
	suite.position = Vector2(l - suite.size.x - 18, y - 4)
	var h := maxf(y + (22 if choix.is_empty() else 8), 88)
	cadre.size = Vector2(l, h)
	cadre.position = Vector2((size.x - l) / 2, size.y - h - bas)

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
