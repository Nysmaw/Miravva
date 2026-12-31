extends Node2D
# Ce qui entoure les cartes : barres des joueurs, pioches, message et boutons.

const Style = preload("style.gd")
const HEROINE := preload("images/heroine.webp")
const FEU := preload("images/feu.webp")
const DOS := preload("images/dos.webp")
var portrait: Texture2D
var moi: Texture2D = HEROINE   # l’histoire met celui du garçon
var vie_max_adverse:=20.0
var adversaire := "Adversaire"
var element := "feu"
var d   # le duel

func _init(duel) -> void: d = duel

func _process(_t: float) -> void: queue_redraw()

func _draw() -> void:
	if d.R == null: return
	for i in [1, 0]: _joueur(i)
	if d.etat == "bloc":
		for b in d.blocs:
			var p: Vector2 = d.noeuds[b].position; var q: Vector2 = d.noeuds[d.blocs[b]].position
			draw_line(p, q, Color(Style.ENCRE, 0.6), 9, true); draw_line(p, q, Style.OR, 5, true); draw_circle(q, 8, Style.OR, true, -1, true)
	if d.texte_message != "" and d.zoom == null:
		var a := clampf(d.vie_message * 3, 0, 1); var t := 15
		var lignes: PackedStringArray = d.Carte.couper(d.texte_message, t, minf(d.W - 60, 420))
		var l := 0.0
		for x in lignes: l = maxf(l, Style.largeur(x, t))
		var r := Rect2(d.pos_message - Vector2(l / 2 + 16, 14 + (lignes.size() - 1) * 9), Vector2(l + 32, 28 + (lignes.size() - 1) * 18))
		draw_style_box(Style.boite(Color(Style.BOIS, 0.93 * a), 14, Color(Style.OR, a), 1, 5, Color(0, 0, 0, 0.35 * a)), r)
		for k in lignes.size(): Style.texte(self, lignes[k], d.pos_message.x, r.position.y + 14 + k * 18, t, Color(Style.CREME, a))
	if d.etat == "debut" and d.zoom == null:
		Style.texte(self, "Ta main de départ", d.W / 2, d.y_titre, 24, Style.BOIS)
		if d.afficher_aide and preload("livre/aspect.gd").aide:Style.texte(self, "Touche une carte pour la lire", d.W / 2, d.y_titre + 25, 14, Color(Style.BOIS, 0.8))
	if d.zoom == null and d.etat != "fin":
		for b in d.boutons(): bouton(self, b)
	if not portrait: Style.texte(self, d.VERSION, 34, d.H - 6, 9, Color(1, 1, 1, 0.55), 0, 0, 0)

static func bouton(ci: CanvasItem, b: Dictionary) -> void:
	var on: bool = b.get("actif", true); var fort: bool = b.get("fort", false)
	var fond := Color("b5651d") if fort else Color("4a2612")
	if not on: fond = Color("33241b")
	ci.draw_style_box(Style.boite(fond, 13, Color(Style.OR, 1.0 if on else 0.35), 2, 4), b.r)
	var c: Vector2 = b.r.get_center()
	Style.texte(ci, b.t, c.x, c.y, 17, Color(Style.CREME, 1.0 if on else 0.5), b.r.size.x - 12)

func _joueur(i: int) -> void:
	var p = d.R.j[i]; var l: Dictionary = d.place[i]; var el: String = [d.mon_element, element][i]
	draw_style_box(Style.boite(Style.BOIS, 15, Style.OR, 2, 6), l.barre)
	# Portrait
	var c: Vector2 = l.portrait
	var vise: bool = i == 1 and d.etat == "cible" and d.sort_en_main.m.cible=="ech"
	if vise: draw_circle(c, 33 + sin(Time.get_ticks_msec() * 0.008) * 2, Color(Style.ROUGE, 0.75), true, -1, true)
	draw_circle(c, 28, Style.OR, true, -1, true)
	draw_circle(c, 25.5, Color("7a2415") if i else Color("9fc4d8"), true, -1, true)
	if i and portrait: draw_texture_rect(portrait, Rect2(c - Vector2(26, 26), Vector2(52, 52)), false)
	elif i and d.libre_essai: Style.symbole(self,el,c,17,Style.COULEURS[el],4)
	elif i: draw_texture_rect(FEU, Rect2(c - Vector2(24, 25), Vector2(48, 48)), false)
	else: draw_texture_rect(moi, Rect2(c - Vector2(26, 34), Vector2(57, 59)), false)
	# Points de vie
	var r: Rect2 = l.pv; var k := clampf(d.pv_vus[i] / (vie_max_adverse if i and vie_max_adverse==3 else float(p.maximum)), 0, 1)
	draw_style_box(Style.boite(Color("140a05"), 9, Color(Style.OR, 0.6), 1), r)
	if k > 0.02: draw_style_box(Style.boite(Color("2f8f4e").lerp(Color("b8362a"), clampf(1.4 - k * 2.2, 0, 1)), 8), Rect2(r.position + Vector2(2, 2), Vector2(maxf(14, (r.size.x - 4) * k), r.size.y - 4)))
	Style.texte(self, "%d PV" % maxi(roundi(d.pv_vus[i]), 0), r.get_center().x, r.get_center().y, 14, Color.WHITE, 0, 4)
	if not (i and d.couche) or portrait: Style.texte(self, adversaire if i else "Toi", l.nom.x, l.nom.y, 13, Style.CREME, 0, 0, 0)
	if i and vie_max_adverse==3:return
	# Énergies libres
	if el in preload("cartes.gd").PAIRES:
		var es=preload("cartes.gd").PAIRES[el]
		for j in 2:
			var n=p.energies.filter(func(e):return not e.usee and e.m.el==es[j]).size()
			Style.symbole(self,es[j],l.info+Vector2(5+27*j,0),8,Style.COULEURS[es[j]],0,true)
			Style.texte(self,str(n),l.info.x+17+27*j,l.info.y,14)
	else:
		Style.symbole(self, el, l.info + Vector2(8, 0), 9, Style.COULEURS[el], 0, true)
		Style.texte(self, "%d/%d" % [p.libres(), p.energies.size()], l.info.x + 21, l.info.y, 16, Style.CREME, 0, 0, 0)
	if i and not (portrait and d.couche):
		draw_texture_rect(DOS, Rect2(l.info + Vector2(56, -11), Vector2(16, 22)), false)
		Style.texte(self, str(p.main.size()), l.info.x + 77, l.info.y, 16, Style.CREME, 0, 0, 0)
	if d.etat == "debut": return
	# Pioche
	var h: float = l.h_pioche; var t := Vector2(h * 0.704, h); var q: Vector2 = l.pioche - t / 2
	for n in mini(3, ceili(p.pioche.size() / 8.0)): draw_texture_rect(DOS if i else preload("livre/aspect.gd").dos(d.mon_element), Rect2(q - Vector2(n, n) * 1.5, t), false)
	if p.pioche.is_empty(): draw_style_box(Style.boite(Color(0, 0, 0, 0.12), 5, Color(Style.BOIS, 0.4), 1), Rect2(q, t))
	draw_circle(l.pioche + Vector2(t.x, t.y) * 0.42, 10, Style.BOIS, true, -1, true)
	Style.texte(self, str(p.pioche.size()), l.pioche.x + t.x * 0.42, l.pioche.y + t.y * 0.42, 11)
