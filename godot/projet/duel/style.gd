extends RefCounted
# Couleurs, police et dessins communs du duel.

const POLICE := preload("nunito.ttf")
const OR := Color("e9b95a")
const BOIS := Color("2b1509")
const CREME := Color("fff3d6")
const VERT := Color("6fe08a")
const ROUGE := Color("ff6a5a")
const ENCRE := Color(0.03, 0.05, 0.1, 0.9)
const COULEURS := {"eau": Color("4db4f7"), "feu": Color("ff8a1f"), "terre":Color("dda369"), "air":Color("74e5da"),"glace":Color("9addff"),"vapeur":Color("dfbeef"),"bois":Color("8bd07d"),"foudre":Color("ffdb58"),"sable":Color("efc480"),"lave":Color("fa6245")}

static var _boites := {}

static func boite(fond: Color, rayon: int, bord := Color.TRANSPARENT, epais := 0, ombre := 0, couleur_ombre := Color(0, 0, 0, 0.45)) -> StyleBoxFlat:
	var k := [fond, rayon, bord, epais, ombre, couleur_ombre]
	if _boites.has(k): return _boites[k]
	var b := StyleBoxFlat.new()
	b.bg_color = fond; b.set_corner_radius_all(rayon); b.corner_detail = 8
	b.border_color = bord; b.set_border_width_all(epais)
	b.shadow_size = ombre; b.shadow_color = couleur_ombre
	b.anti_aliasing_size = 0.7
	_boites[k] = b
	return b

static func largeur(t: String, taille: int) -> float:
	return POLICE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x

# Texte centré en (x, y), rétréci s'il dépasse `large`.
static func texte(ci: CanvasItem, t: String, x: float, y: float, taille: int, couleur := CREME, large := 0.0, contour := 0, aligne := 0.5) -> void:
	var l := largeur(t, taille)
	while large > 0 and l > large and taille > 6: taille -= 1; l = largeur(t, taille)
	var p := Vector2(x - l * aligne, y + taille * 0.35)
	if contour: ci.draw_string_outline(POLICE, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, contour, Color(ENCRE, ENCRE.a * couleur.a))
	ci.draw_string(POLICE, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, couleur)

# Le symbole d'un élément : feu ▲, eau ▼, air ▲ barré, terre ▼ barré.
static func symbole(ci: CanvasItem, el: String, centre: Vector2, r: float, couleur: Color, trait_ := 0.0, plein := false) -> void:
	var s := -1.0 if el in ["feu", "air"] else 1.0
	var pts := PackedVector2Array()
	for k in 3:
		var a := s * PI / 2 + k * TAU / 3
		pts.append(centre + Vector2(cos(a), sin(a)) * r - Vector2(0, s * r * 0.22))
	if plein: ci.draw_colored_polygon(pts, couleur)
	if el in ["air","terre"]:
		ci.draw_line(centre-Vector2(r,0),centre+Vector2(r,0),ENCRE if plein else couleur,maxf(2,trait_),true)
	if trait_ > 0:
		pts.append(pts[0]); pts.append(pts[1])
		ci.draw_polyline(pts, couleur, trait_, true)
