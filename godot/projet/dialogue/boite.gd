class_name Boite
extends Panel
# La boîte de dialogue, la même partout : en bas de l'écran, le nom sur une étiquette.
# Un texte entre parenthèses est une pensée : police italique, fond bleu clair.
const PAROLE := preload("res://duel/nunito.ttf")
const PENSEE := preload("res://dialogue/lora-italique.ttf")
const HEROS := Color("187a74")
const BINOME := Color("c2502f")
const COULEURS := {"Le Conseil":Color("1d3f78"), "Le professeur":Color("6a4391"),
	"Le prospecteur":Color("8a5a14"), "Le gardien":Color("35597a"), "La marchande":Color("a03a5b"), "Toi":HEROS, "":Color("8a6240")}
static var heros := ""
var nom := Label.new()
var mots := Label.new()
var fleche := Polygon2D.new()
var couleur := BINOME
var pense := false

static func police(base: Font, graisse: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = base
	f.variation_opentype = {"wght":graisse}
	return f

static func fond(c: Color, bord: Color, rayon: float, trait_: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c; s.border_color = bord
	s.set_border_width_all(roundi(trait_)); s.set_corner_radius_all(roundi(rayon))
	return s

static func echelle(ecran: Vector2) -> float:
	return clampf(minf(ecran.x, ecran.y) / 390., .8, 3.)

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for n in [mots, nom, fleche]: add_child(n)
	for l in [mots, nom]: l.mouse_filter = MOUSE_FILTER_IGNORE
	mots.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mots.add_theme_constant_override("line_spacing", 0)
	nom.add_theme_font_override("font", police(PAROLE, 900))
	nom.add_theme_color_override("font_color", Color.WHITE)

func dit(qui: String, texte: String) -> void:
	pense = texte.begins_with("(") and texte.ends_with(")")
	nom.text = qui
	nom.visible = qui != ""
	mots.text = texte.substr(1, texte.length() - 2) if pense else texte
	couleur = HEROS if qui != "" and qui == heros else COULEURS.get(qui, BINOME)
	mots.add_theme_font_override("font", police(PENSEE, 600) if pense else police(PAROLE, 700))
	mots.add_theme_color_override("font_color", Color("1f3d5c") if pense else Color("2b1c14"))

# Le texte rétrécit seulement s'il prendrait trop de place. `reserve` : place gardée dessous pour les boutons.
func place(ecran: Vector2, reserve := 0.) -> void:
	var k := echelle(ecran)
	var large := minf(ecran.x - 28 * k, 740 * k)
	var marge := 24 * k
	var px := 25 * k
	while true:
		mots.add_theme_font_size_override("font_size", roundi(px))
		mots.size = Vector2(large - 2 * marge - (0. if reserve > 0. else 22 * k), 0)
		if px <= 18 * k or texte_haut() + reserve + 46 * k <= ecran.y * (.64 if reserve > 0. else .42): break
		px -= k
	var haut := maxf(texte_haut() + reserve + 46 * k, 88 * k)
	size = Vector2(large, haut)
	position = Vector2((ecran.x - large) / 2, ecran.y - haut - 18 * k)
	mots.position = Vector2(marge, 27 * k)
	var s := fond(Color("e3f0f8") if pense else Color("fff6e2"), couleur, 22 * k, 4 * k)
	s.shadow_color = Color(0, 0, 0, .35); s.shadow_size = roundi(9 * k); s.shadow_offset = Vector2(0, 4 * k)
	add_theme_stylebox_override("panel", s)
	var e := fond(couleur, Color("fff6e2"), 18 * k, 3 * k)
	e.content_margin_left = 18 * k; e.content_margin_right = 18 * k
	e.content_margin_top = 3 * k; e.content_margin_bottom = 3 * k
	nom.add_theme_stylebox_override("normal", e)
	nom.add_theme_font_size_override("font_size", roundi(20 * k))
	nom.reset_size()
	nom.position = Vector2(22 * k, -nom.size.y * .52)
	fleche.polygon = PackedVector2Array([Vector2(-11, -6) * k, Vector2(11, -6) * k, Vector2(0, 8) * k])
	fleche.color = couleur
	fleche.position = Vector2(large - 28 * k, haut - 22 * k)

func texte_haut() -> float:
	return mots.get_line_count() * mots.get_line_height()
