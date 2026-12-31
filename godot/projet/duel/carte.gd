extends Node2D
# Une carte à l'écran. Son origine est au centre, sa taille de base est 200 × 284.

const Style = preload("style.gd")
const Cartes = preload("cartes.gd")
const FORME := preload("carte.gdshader")
const L := 200.0
const H := 284.0
const TITRES := {"vdv": "Lien de vie", "cha": "Charge", "def": "Défenseur", "por": "Portée", "dra": "Pioche 1", "pie":"Piétinement", "vol":"Vol","ini":"Initiative","reg":"Régénération","gel":"Gel","cam":"Camouflage","bcl":"Bouclier","tox":"Toxique"}

var c                      # la carte des règles
var but := Transform2D()   # où la carte doit aller
var halo := Color.TRANSPARENT: set = _halo
var eteinte := false: set = _eteinte
var detail := false        # grande carte : montre les valeurs d'origine
var fond := Node2D.new()
var image: Sprite2D
var dessus := Node2D.new()
var mouvement: Tween
var forme_sort: String
func montrer_forme(cle:String):
	forme_sort=cle
	image.texture=image_de(cle)
	if c.m.type=="sort":_taille(Vector2(L-16,150),Vector2(0,5))
	else:_taille(Vector2(L-6,H-6),Vector2.ZERO)
	fond.queue_redraw()
	dessus.queue_redraw()

# Chargées seulement pour les deux decks du duel libre.
static var illustrations:Dictionary={}
# Aucun emprunt à une autre fusion en l’absence de dessin.
static func visuel(k:String)->String:
	if k=="drg":return "dos"
	var t=Cartes.CARTES[k].el
	if t in Cartes.PAIRES:
		var famille=k.get_slice("_",0)
		if famille=="drg" and t!="vapeur":return "dos"
		if famille in ["col","mur"] and not t in ["glace","vapeur"]:return famille
		if famille=="tmp" and t!="glace":return "tmp"
	return k

static func image_de(cle: String) -> Texture2D:
	cle=visuel(cle)
	if illustrations.has(cle):return illustrations[cle]
	# Réutiliser les illustrations déjà présentes dans l’histoire.
	if cle in ["parchemin","parchemin_eau"]: return load("res://histoire/parchemin-eau-229.webp")
	if cle=="cristal": return load("res://histoire/cristal219.webp")
	return load("res://duel/images/%s.webp" % cle)

func _init(carte) -> void:
	c = carte
	fond.draw.connect(_dessine_fond); add_child(fond)
	image = Sprite2D.new()
	var mat := ShaderMaterial.new(); mat.shader = FORME
	image.material = mat
	if c.m.type == "energie":
		image.texture = _degrade(c.m.el); _taille(Vector2(L - 8, H - 8), Vector2.ZERO)
	else:
		image.texture = image_de(c.apercu())
		if c.m.type == "sort": _taille(Vector2(L - 16, 150), Vector2(0, 5)); mat.set_shader_parameter("rayon", 6.0)
		else: _taille(Vector2(L - 6, H - 6), Vector2.ZERO); mat.set_shader_parameter("voile", 1.0)
	add_child(image)
	dessus.draw.connect(_dessine_dessus); add_child(dessus)

func _taille(t: Vector2, p: Vector2) -> void:
	image.scale = t / image.texture.get_size(); image.position = p
	image.material.set_shader_parameter("taille", t)

static var _fonds := {}
static func _degrade(el: String) -> Texture2D:
	if not _fonds.has(el):
		var g := Gradient.new()
		var k: Array = {"eau": ["39b6ff", "0b4a94"], "feu": ["ff6a3c", "7a0f14"],"air":["72ebe1","176b7e"],"terre":["dfae65","613620"]}[el]
		g.colors = PackedColorArray([Color(k[0]), Color(k[1])])
		var t := GradientTexture2D.new()
		t.gradient = g; t.width = 96; t.height = 136
		t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.36); t.fill_to = Vector2(1.05, 1.0)
		_fonds[el] = t
	return _fonds[el]

func _halo(v: Color) -> void:
	if v != halo: halo = v; fond.queue_redraw()

func _eteinte(v: bool) -> void:
	if v == eteinte: return
	eteinte = v; image.material.set_shader_parameter("gris", 0.85 if v else 0.0); dessus.queue_redraw()

func rafraichir() -> void: dessus.queue_redraw()

func eclair(force := 0.8) -> void:
	var t := create_tween()
	t.tween_method(func(v): image.material.set_shader_parameter("eclat", v), force, 0.0, 0.35)

func aller(p: Vector2, taille := 1.0, tourne := 0.0, duree := 0.3, elan := Tween.TRANS_CUBIC) -> Tween:
	if mouvement: mouvement.kill()
	if duree <= 0:
		position = p; scale = Vector2.ONE * taille; rotation = tourne; return null
	mouvement = create_tween().set_parallel().set_trans(elan).set_ease(Tween.EASE_OUT)
	mouvement.tween_property(self, "position", p, duree)
	mouvement.tween_property(self, "scale", Vector2.ONE * taille, duree)
	mouvement.tween_property(self, "rotation", tourne, duree)
	return mouvement

func contient(p: Vector2) -> bool:
	return Rect2(-L / 2, -H / 2, L, H).has_point(to_local(p))

func _dessine_fond() -> void:
	var r := Rect2(-L / 2, -H / 2, L, H)
	if halo.a > 0: fond.draw_style_box(Style.boite(halo, 22, Color.TRANSPARENT, 0, 16, Color(halo, 0.55)), r.grow(5))
	var b := Color("f4f1e6")
	var f := Color("0c1c30")
	if c.m.type == "sort": f = {"eau":Color("10395f"),"feu":Color("5a1d12"),"terre":Color("51331e"),"air":Color("125256")}.get(c.couleur(),Color("213145")); b = OR_SORT
	fond.draw_style_box(Style.boite(f, 15, b, 4, 10), r)

const OR_SORT := Color("e9c27a")

func _dessine_dessus() -> void:
	var d := dessus; var m: Dictionary = Cartes.CARTES[c.apercu() if forme_sort.is_empty() else forme_sort]
	var pale := Color(1, 1, 1, 0.5 if eteinte else 1.0)
	if m.type == "energie":
		Style.symbole(d, m.el, Vector2(0, 0), 52, Color(1, 1, 1, 0.35 if eteinte else 1.0), 9)
		return
	# Coût : le symbole d'abord, puis le reste dans un rond.
	var x := -L / 2 + 24; var y := -H / 2 + 24
	d.draw_circle(Vector2(x, y), 16, Color(0.02, 0.05, 0.1, 0.75), true, -1, true)
	var el=m.el if m.el!="" else c.couleur()
	if c.cle in Cartes.FORMES and c.element in Cartes.PAIRES and forme_sort=="":
		Style.texte(d,m.nom,0,-89,22,Style.CREME,180,6)
		Style.texte(d,"1 ou 2" if m.cout==1 else str(m.cout),x,y,18,Style.CREME,45,5)
		Style.texte(d,"Au choix",0,108,21,Style.CREME,180,6)
		return
	if m.id in ["pro","cri","sag"] and el in Cartes.PAIRES:
		Style.texte(d,str(m.cout),x,y,21,Style.CREME)
		if m.id=="sag" and forme_sort!="":
			for i in 2:
				Style.symbole(d,Cartes.PAIRES[el][i],Vector2(x+34+27*i,y),11,Style.COULEURS[Cartes.PAIRES[el][i]],0,true)
	elif el in Cartes.PAIRES:
		var es=Cartes.PAIRES[el]
		for i in 2:
			var col=Style.COULEURS[es[i]]
			d.draw_line(Vector2(-96+192*i,-122),Vector2(-96+192*i,122),col,6,true)
			d.draw_circle(Vector2(x+34*i,y),16,Style.ENCRE)
			Style.symbole(d,es[i],Vector2(x+34*i,y),12,col,0,true)
		if m.cout>2:
			d.draw_circle(Vector2(x+67,y),14,Style.CREME)
			Style.texte(d,str(m.cout-2),x+67,y,21,Style.BOIS)
	else:
		Style.symbole(d, el, Vector2(x, y), 11.5, Style.COULEURS[el] * pale, 0, true)
		if c.cle=="sei":
			Style.symbole(d,el,Vector2(x+24,y),11.5,Style.COULEURS[el]*pale,0,true)
			Style.texte(d,"+ X",x+56,y,20,Style.CREME)
		elif m.cout > 1:
			d.draw_circle(Vector2(x + 31, y), 14, Style.CREME * pale, true, -1, true)
			Style.texte(d, str(m.cout - 1), x + 31, y, 21, Color("33200f"))
	if m.type == "sort":
		var nom=m.nom
		var court=m.court
		if illustrations.is_empty():
			if c.cle=="cristal":
				nom="Cristal d'appel"
				court="Pioche une créature de coût 1 ou 2"
			if c.cle=="pluie":court="1 dégât aux ennemis, soigne 1 PV aux alliés"
		Style.texte(d, nom, 0, -H / 2 + 54, 22, Style.CREME * pale, L - 24)
		_paragraphe(court, 109, 18, pale)
		return
	Style.texte(d, m.nom, 0, -H / 2 + 55, 18, Color.WHITE * pale, L - 22, 7)
	var mots: Array = m.mots.map(func(k): return TITRES[k])
	if not detail and not c.cle in Cartes.FORMES:
		if c.a_mot("bcl") and not c.bouclier:mots.erase("Bouclier")
		if c.initiative and not c.a_mot("ini"):mots.append("Initiative")
		var badges=[]
		if c.gel:badges.append(["Gel","83ddff"])
		if c.bouclier:badges.append(["Bouclier","ffda80"])
		if c.a_mot("cam"):badges.append(["Camouflage","efb4ff"])
		for i in badges.size():
			var yy=45-i*38
			d.draw_style_box(Style.boite(Color(badges[i][1]),9),Rect2(-85,yy,170,34))
			Style.texte(d,badges[i][0],0,yy+17,25,Style.ENCRE,164)
	if not detail and not c.cle in Cartes.FORMES:
		mots.erase("Bouclier")
		mots.erase("Camouflage")
	var ym := H / 2 - 28 - (mots.size() - 1) * 9
	for t in mots: Style.texte(d, t, 0, ym, 17, Style.CREME * pale, L - 100, 7); ym += 19
	var a: int = m.a if detail or c.cle in Cartes.FORMES else c.a; var h: int = m.h if detail or c.cle in Cartes.FORMES else maxi(c.h, 0)
	Style.texte(d, str(a), -L / 2 + 28, H / 2 - 30, 44, Color.WHITE * pale, 0, 11)
	Style.texte(d, str(h), L / 2 - 28, H / 2 - 30, 44, (Style.ROUGE if h < c.mh and not detail else Color.WHITE) * pale, 0, 11)

func _paragraphe(t: String, y: float, taille: int, teinte: Color) -> void:
	var lignes := couper(t, taille, L - 26)
	if lignes.size() > 2: taille -= 2; lignes = couper(t, taille, L - 26)
	y -= (lignes.size() - 1) * taille * 0.6
	for l in lignes: Style.texte(dessus, l, 0, y, taille, Style.CREME * teinte); y += taille * 1.2

static func couper(t: String, taille: int, large: float) -> PackedStringArray:
	var res := PackedStringArray()
	for p in t.split("\n"):
		var ligne := ""
		for mot in p.split(" "):
			var essai := mot if ligne == "" else ligne + " " + mot
			if ligne != "" and Style.largeur(essai, taille) > large: res.append(ligne); ligne = mot
			else: ligne = essai
		res.append(ligne)
	return res
