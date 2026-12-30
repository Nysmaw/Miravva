extends "res://dialogue/dialogue.gd"

# Laisser le gardien et les autres lieux utiliser l'interface d'origine.
signal contact
var professeur: Node3D
var heros: Node3D
var pointe := Polygon2D.new()
var actif := false
var reponse := ""
var suite_normale := ""

func confirmer(texte: String):
	reponse=texte
	suite_normale=suite.text
	suite.text=texte
	suite.add_theme_stylebox_override("normal",style(Color("155278"),Color("fabc58"),14))
	suite.add_theme_color_override("font_color",Color("fff3d9"))

func _input(e:InputEvent):
	if e is InputEventScreenTouch and e.pressed: contact.emit()
	if reponse!="" and e is InputEventScreenTouch and e.pressed and _fini():
		if not suite.visible or not suite.get_global_rect().has_point(e.position):
			get_viewport().set_input_as_handled()
			return
	super(e)


func _ready():
	super()
	pointe.color = Color("fff3d9")
	pointe.hide()
	cadre.add_child(pointe)

func ferme():
	if reponse!="":
		reponse=""
		suite.text=suite_normale
		suite.remove_theme_stylebox_override("normal")
	if actif:
		actif = false
		pointe.hide()
		for l in [mots, nom, suite]:
			l.remove_theme_font_size_override("font_size")
		etiquette(mots, 19, Color("40281a"))
		etiquette(nom, 15, Color("1f66b0"))
		etiquette(suite, 14, Color("a3703c"))
		mots.remove_theme_constant_override("line_spacing")
	super()

func _process(dt):
	if ligne < 0 or lieu != professeur:
		super(dt)
		return
	actif = true
	var paysage := size.x > size.y
	var echelle := clampf(minf(size.x, size.y) / 390., .92, 3.)
	var choix := reponse!=""
	var largeur := size.x * (.39 if choix else .445) if paysage else size.x - 32 * echelle
	largeur = minf(largeur, 435 * echelle)
	var px := roundi((21 if choix else 23) * echelle)
	nom.add_theme_font_size_override("font_size", roundi(18 * echelle))
	suite.add_theme_font_size_override("font_size", roundi(16 * echelle))
	mots.add_theme_font_size_override("font_size", px)
	mots.add_theme_constant_override("line_spacing", 0)
	lettres += dt * 42
	mots.visible_characters = int(lettres)
	var marge := 18 * echelle
	nom.position = Vector2(marge, 10 * echelle)
	mots.position = Vector2(marge, 40 * echelle)
	var disponible := largeur - 2 * marge
	mots.size = Vector2(disponible, 0)
	var reserve:= (110 if choix else 85)*echelle
	var plafond := size.y * (.92 if paysage else .49)
	while mots.get_line_count() * mots.get_line_height() + reserve > plafond and px > 17 * echelle:
		px -= 1
		mots.add_theme_font_size_override("font_size", px)
	var hauteur := mots.get_line_count() * mots.get_line_height() + reserve
	suite.visible = _fini()
	suite.reset_size()
	suite.position = Vector2(largeur - marge - suite.size.x, hauteur - suite.size.y - 10 * echelle)
	cadre.size = Vector2(largeur, hauteur)
	var camera := get_viewport().get_camera_3d()
	var partenaire:bool=professeur.get_script()==preload("res://histoire/binome.gd")
	var bouche := camera.unproject_position(professeur.global_position + Vector3.UP * (1.06 if partenaire else 1.45))
	var bord := (52 if choix and paysage else 12)*echelle
	pointe.show()
	if paysage:
		var droite := bouche.x < size.x*.49 if partenaire and choix else camera.to_local(heros.global_position).x < 0
		if professeur.get_script()==preload("res://histoire/conseil.gd"): droite=false
		var x := bouche.x + 44 * echelle if droite else bouche.x - largeur - 44 * echelle
		cadre.position = Vector2(clampf(x, bord, size.x - largeur - bord), clampf(bouche.y - hauteur * .32, 12*echelle, size.y - hauteur - 22*echelle))
		var y := clampf(bouche.y - cadre.position.y, 24 * echelle, hauteur - 24 * echelle)
		var base := Vector2(2 if droite else largeur - 2, y)
		pointe.polygon = PackedVector2Array([base + Vector2.UP * 10 * echelle, base + Vector2.RIGHT * (-19 if droite else 19) * echelle, base + Vector2.DOWN * 10 * echelle])
	else:
		cadre.position = Vector2((size.x - largeur) / 2, minf(bouche.y + 158 * echelle, size.y - hauteur - (46 if choix else 12)*echelle))
		var base := Vector2(largeur / 2, 2)
		pointe.polygon = PackedVector2Array([base + Vector2.LEFT * 11 * echelle, base + Vector2.UP * 18 * echelle, base + Vector2.RIGHT * 11 * echelle])
