extends Node2D
# Plateau tactile partagé par les leçons et le duel libre.
# Les règles sont dans regles.gd, les choix de l'adversaire dans adversaire.gd.

const VERSION := "Miravva · Duel 27"
const Regles = preload("regles.gd")
const IA = preload("adversaire.gd")
const Carte = preload("carte.gd")
const Cartes = preload("cartes.gd")
const Style = preload("style.gd")
const Hud = preload("hud.gd")
const Effets = preload("effets.gd")
const PLATEAU := preload("images/plateau.webp")

var attaque_faite=false
var mon_element := "eau"
var rival := "feu"
var personnel={}
var libre_essai := false
var afficher_aide := true
var R: Regles
var etat := "attente"   # debut, moi, cible, bloc, attente, fin
var tour := 0
var noeuds := {}        # carte des règles -> carte à l'écran
var attaquants := []
var assaillants := []   # créatures adverses qui attaquent
var blocs := {}         # mon bloqueur -> l'attaquant
var sort_en_main        # sort qui attend sa cible
var bloqueur            # bloqueur touché, qui attend son attaquant
var pv_vus := [20.0, 20.0]
var texte_message := ""
var vie_message := 0.0
var zoom: Carte
var zoom_carte

var retrait_main := 58.0
var W := 390.0
var H := 680.0
var couche := false     # écran en largeur
var place := [{}, {}]
var pos_message := Vector2()
var y_titre := 0.0

var fond := Node2D.new()
var table := Node2D.new()
var hud: Hud
var effets := Effets.new()
var voile := Node2D.new()
signal bloque

func _ready() -> void:
	add_to_group("duel_actif")
	process_mode=Node.PROCESS_MODE_PAUSABLE
	Engine.max_fps = 60
	fond.draw.connect(_dessine_fond); fond.z_index = -10; add_child(fond)
	add_child(table)
	hud = Hud.new(self); hud.z_index = 30; add_child(hud)
	effets.z_index = 50; add_child(effets)
	voile.z_index = 60; voile.draw.connect(_dessine_voile); add_child(voile)
	get_window().size_changed.connect(_taille)
	_taille(); nouvelle_partie()

# --- Mise en place selon la taille de l'écran ---
func _taille() -> void:
	var f := get_window(); couche = f.size.x > f.size.y
	f.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	f.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	f.content_scale_size = Vector2i(780, 390) if couche else Vector2i(390, 660)
	var t := get_viewport_rect().size; W = t.x; H = t.y
	if apercus.size():disposer_formes()
	if couche:
		place[1] = {"barre": Rect2(8, 8, 216, 50), "portrait": Vector2(38, 33), "nom": Vector2(74, 20), "pv": Rect2(72, 32, 142, 19), "info": Vector2(76, 20),
			"energies": Vector2(116, 92), "l_energies": 210.0, "h_energie": 52.0, "pioche": Vector2(W - 40, 46), "h_pioche": 62.0, "creatures": Vector2((W + 130) / 2, 68)}
		place[0] = {"barre": Rect2(8, H - 68, 216, 50), "portrait": Vector2(38, H - 43), "nom": Vector2(74, H - 56), "pv": Rect2(72, H - 44, 142, 19), "info": Vector2(158, H - 56),
			"energies": Vector2(116, H - 104), "l_energies": 210.0, "h_energie": 52.0, "pioche": Vector2(W - 40, H - 118), "h_pioche": 62.0, "creatures": Vector2((W + 130) / 2, H - 194)}
		var libre := H - 126 - 8
		for i in 2: place[i].h_creature = (libre - 34) / 2 - 8; place[i].l_creatures = W - 330
		place[1].creatures.y = 10 + place[1].h_creature / 2
		place[0].creatures.y = H - 134 - place[0].h_creature / 2
		pos_message = Vector2((W + 130) / 2, (place[0].creatures.y + place[1].creatures.y) / 2)
		y_titre = 32
	else:
		place[1] = {"barre": Rect2(8, 8, W - 16, 46), "portrait": Vector2(W / 2, 35), "nom": Vector2(20, 18), "pv": Rect2(18, 27, W / 2 - 60, 19), "info": Vector2(W - 124, 31),
			"energies": Vector2(W / 2 + 26, 97), "l_energies": W - 76.0, "h_energie": 56.0, "pioche": Vector2(34, 97), "h_pioche": 60.0}
		place[0] = {"barre": Rect2(8, H - 64, W - 16, 48), "portrait": Vector2(42, H - 42), "nom": Vector2(80, H - 53), "pv": Rect2(78, H - 43, W * 0.3, 19), "info": Vector2(W * 0.3 + 88, H - 40),
			"energies": Vector2(W / 2 - 26, H - 196), "l_energies": W - 76.0, "h_energie": 56.0, "pioche": Vector2(W - 34, H - 196), "h_pioche": 60.0}
		var haut := 130.0; var bas := H - 230.0; var h := (bas - haut - 34) / 2
		for i in 2: place[i].h_creature = minf(h - 6, 190); place[i].l_creatures = W - 20
		place[1].creatures = Vector2(W / 2, haut + h / 2); place[0].creatures = Vector2(W / 2, bas - h / 2)
		pos_message = Vector2(W / 2, (haut + bas) / 2)
		y_titre = 150
	fond.queue_redraw(); voile.queue_redraw()
	if R:
		if zoom: fermer_zoom()
		placer(0)

func _dessine_fond() -> void:
	fond.draw_rect(Rect2(0, 0, W, H), Style.BOIS)
	if couche:
		fond.draw_set_transform(Vector2(W, 0), PI / 2)
		fond.draw_texture_rect(PLATEAU, Rect2(0, 0, H, W), false)
		fond.draw_set_transform(Vector2.ZERO)
	else: fond.draw_texture_rect(PLATEAU, Rect2(0, 0, W, H), false)
	if etat != "debut":
		var l: float = place[0].l_creatures * 0.46
		fond.draw_line(pos_message - Vector2(l, 0), pos_message + Vector2(l, 0), Color(0.35, 0.2, 0.08, 0.5), 1.2, true)

# Largeur et positions d'une rangée de cartes de hauteur h, serrée dans `large`.
func rangee(n: int, centre: Vector2, large: float, h: float, ecart: float, serrer: bool) -> Array:
	var l := h * 0.704
	if not serrer and n > 0: l = minf(l, (large - (n - 1) * ecart) / n)
	var pas := l + ecart
	if serrer and n > 1: pas = minf(pas, (large - l) / (n - 1))
	var pts := []
	for k in n: pts.append(centre + Vector2((k - (n - 1) / 2.0) * pas, 0))
	return [l / Carte.L, pts]

func noeud(c, depuis: Vector2, taille := 0.2) -> Carte:
	if not noeuds.has(c):
		var n := Carte.new(c); n.position = depuis; n.scale = Vector2.ONE * taille
		noeuds[c] = n; table.add_child(n)
	return noeuds[c]

func placer(duree := 0.32) -> void:
	if etat == "debut": _placer_debut(duree); return
	for i in 2:
		var p := R.j[i]; var l: Dictionary = place[i]
		var g := rangee(p.energies.size(), l.energies, l.l_energies, l.h_energie, 5, true)
		for k in p.energies.size():
			var n := noeud(p.energies[k], l.portrait); n.z_index = 0; n.halo = Color.TRANSPARENT; n.eteinte = n.c.usee
			n.aller(g[1][k], g[0], 0, duree); table.move_child(n, -1)
		g = rangee(p.plateau.size(), l.creatures, l.l_creatures, l.h_creature, 8, false)
		for k in p.plateau.size():
			var c = p.plateau[k]; var n := noeud(c, l.portrait); n.rafraichir(); n.z_index = 5; n.halo = halo_de(c, i)
			var leve := Vector2.ZERO
			if c in attaquants: leve.y = -7 if couche else -14
			if c in assaillants: leve.y = 7 if couche else 14
			n.aller(g[1][k] + leve, g[0], 0, duree)
	var m := R.j[0].main; var nb := m.size()
	var centre := Vector2((W + 100) / 2, H - retrait_main) if couche else Vector2(W / 2, H - 100)
	var h := 105.0 if libre_essai and couche else 128.0
	var g := rangee(nb, centre, W - 400 if couche else W - 24, h, 2, true)
	for k in nb:
		var n := noeud(m[k], place[0].pioche); var q := k - (nb - 1) / 2.0
		n.z_index = 10 + k; n.halo = halo_de(m[k], 0)
		if n == tenue: continue
		n.aller(g[1][k] + Vector2(0, q * q * 1.3 - (12.0 if m[k] == sort_en_main else 0.0)), g[0], q * 0.02, duree)

func _placer_debut(duree: float) -> void:
	var m := R.j[0].main; var nb := m.size()
	var par := nb if couche else 4
	var h := 170.0 if couche else minf(150, (H - 380) / 2)
	for k in nb:
		var rang := k / par; var dans := mini(par, nb - rang * par)
		h = minf(h, ((W - 28 - (par - 1) * 7) / par) / 0.704)
		var g := rangee(dans, Vector2(W / 2, H * 0.5 if couche else y_titre + 60 + h / 2 + rang * (h + 12)), W - 28, h, 7, false)
		var n := noeud(m[k], Vector2(W / 2, H + 80)); n.z_index = 10 + k; n.halo = Color.TRANSPARENT
		n.aller(g[1][k - rang * par], g[0], 0, duree)

func halo_de(c, i: int) -> Color:
	match etat:
		"moi":
			if i: return Color.TRANSPARENT
			if c in attaquants: return Style.OR
			if c in R.j[0].main: return Color("7fd4ff") if R.empechement(0, c) == "" else Color.TRANSPARENT
			if not attaque_faite and R.peut_attaquer(c): return Style.VERT
		"cible":
			if R.cible_valide(0,sort_en_main,c):return Style.VERT if i==0 else Style.ROUGE
			if c == sort_en_main: return Style.OR
		"initiative":
			if c in R.j[0].plateau:return Style.VERT
		"bloc":
			if c in assaillants:return Style.ROUGE
			if c == bloqueur or blocs.has(c): return Style.OR
			if c in R.j[0].plateau and assaillants.any(func(a):return R.peut_bloquer(c,a)): return Style.VERT
	if c in assaillants: return Style.ROUGE
	return Color.TRANSPARENT

func message(t: String, duree := 2.8) -> void: texte_message = t; vie_message = duree

func attendre(s: float) -> void: await get_tree().create_timer(s,false).timeout

func passer(e: String) -> void:
	etat = e; fond.queue_redraw(); placer(0.22)

# --- Déroulement ---
func nouvelle_partie() -> void:
	for n in noeuds.values(): n.queue_free()
	noeuds.clear(); attaquants.clear(); assaillants.clear(); blocs.clear()
	attaque_faite=false
	sort_en_main = null; bloqueur = null; tour = 0; pv_vus = [20.0, 20.0]
	hud.element=rival
	if libre_essai:
		hud.adversaire=rival.capitalize()
	R = Regles.new(mon_element, rival,-1,personnel if libre_essai else {}); texte_message = ""
	R.pioche_guidee=false
	voile.queue_redraw(); passer("debut")

func garder() -> void:
	passer("attente"); await attendre(0.35)
	R.debut_tour(0, true)
	if preload("livre/aspect.gd").aide:message("À toi ! Pose une énergie, puis invoque.", 5)
	passer("moi")

func changer_main() -> void:
	for c in R.j[0].main: noeuds[c].queue_free(); noeuds.erase(c)
	R.reprendre(0); placer()

# Montre ce que les règles viennent de noter : dégâts, soins, morts, pioches.
func montrer() -> void:
	var notes := R.journal.duplicate(); R.journal.clear()
	var pause := 0.0; var decale := {}
	for e in notes:
		match e.t:
			"force":
				if noeuds.has(e.c):noeuds[e.c].rafraichir()
			"retour":
				if noeuds.has(e.c):
					disparaitre(noeuds[e.c])
					noeuds.erase(e.c)
			"vie":
				var n: Carte = noeuds.get(e.c)
				if n == null: continue
				var k: int = decale.get(e.c, 0); decale[e.c] = k + 1
				n.rafraichir(); n.eclair(0.8 if e.n < 0 else 0.35)
				effets.nombre(n.position + Vector2(k * 26 - 4, -6), "%+d" % e.n if e.n > 0 else "−%d" % -e.n, Style.VERT if e.n > 0 else Style.ROUGE)
				pause = maxf(pause, 0.5)
			"pv":
				var t := create_tween(); t.tween_method(func(v): pv_vus[e.i] = v, pv_vus[e.i], float(R.j[e.i].pv), 0.4)
				effets.nombre(place[e.i].portrait + Vector2(0, 46 if e.i else -46), "%+d" % e.n, Style.VERT if e.n>0 else Style.ROUGE)
				if e.n<0:secouer(4.0 - e.n)
				if e.get("vide"): message("Plus de cartes à piocher : %s 1 PV." % ("tu perds" if e.i == 0 else "l’adversaire perd"))
				pause = maxf(pause, 0.6)
			"brule": message("%s main est pleine : une carte part à la défausse." % ("Ta" if e.i == 0 else "Sa"))
			"pioche": pause = maxf(pause, 0.25)
	if pause >= 0.5: await attendre(0.35)
	for e in notes:
		if e.t == "mort" and noeuds.has(e.c): disparaitre(noeuds[e.c], e.c.couleur()); noeuds.erase(e.c)
	placer()
	if pause > 0: await attendre(pause)
	if R.gagnant >= 0 and etat != "fin": await finir()

func disparaitre(n: Carte, el := "") -> void:
	n.z_index = 20; n.halo = Color.TRANSPARENT
	if n.mouvement: n.mouvement.kill()
	if el != "": effets.impact(n.position, el, 1.3)
	var t := create_tween().set_parallel()
	t.tween_property(n, "modulate:a", 0.0, 0.32); t.tween_property(n, "scale", n.scale * 0.8, 0.32)
	t.chain().tween_callback(n.queue_free)

func secouer(f: float) -> void:
	var t := create_tween()
	for k in 5: t.tween_property(table, "position", Vector2(randf_range(-f, f), randf_range(-f, f)) * (1 - k / 5.0), 0.04)
	t.tween_property(table, "position", Vector2.ZERO, 0.05)

var choix_formes=[]
var apercus=[]
var en_choix
var decision={}
var cible_eclair
var allie_eclair

func presenter(c,choix):
	en_choix=c
	choix_formes=choix
	passer("formes")
	for f in choix:
		var carte=Carte.new(Regles.Carte.new(c.cle+"_"+f.t))
		carte.detail=true
		carte.z_index=61
		add_child(carte)
		apercus.append(carte)
	disposer_formes()

func disposer_formes():
	var pas=minf(226,(W-16)/apercus.size())
	var facteur=minf((pas-10)/200,(H-124)/284)
	for i in apercus.size():
		var carte=apercus[i]
		carte.position=Vector2(W/2+(i-(apercus.size()-1)*.5)*pas,H/2-5)
		carte.scale=Vector2.ONE*facteur
	voile.queue_redraw()

func fermer_formes(p,annule):
	var choix={}
	for i in apercus.size():
		var carte=apercus[i]
		if not annule and carte.contient(p) and carte.contient(debut):choix=choix_formes[i]
		carte.queue_free()
	apercus.clear()
	choix_formes=[]
	var c=en_choix
	en_choix=null
	voile.queue_redraw()
	passer("moi")
	if choix.size():jouer(c,false,choix)

func dessiner_formes():
	voile.draw_rect(Rect2(0,0,W,H),Color("081323ed"))
	var ecart=apercus[0].scale.x*142
	Style.texte(voile,"Choisis la forme",W/2,H/2-ecart-35,23,Style.CREME)
	for i in apercus.size():
		var n=apercus[i]
		var y=n.position.y+ecart+22
		var al=Regles.compter(choix_formes[i].prix)
		var x=n.position.x-(al.size()-1)*22
		for el in al:
			Style.symbole(voile,el,Vector2(x-8,y),10,Style.COULEURS[el],0,true)
			Style.texte(voile,str(al[el]),x+10,y,17)
			x+=44
	Style.texte(voile,"Touche à côté pour annuler",W/2,H/2+ecart+45,14,Style.OR)

func infusion(n,t):
	var es=Cartes.elements(t)
	if es.size()<2:return
	var traces=[]
	for i in 2:
		var point=Sprite2D.new()
		point.texture=effets.rond
		point.modulate=Style.COULEURS[es[i]]
		point.scale=Vector2(2.4,5)
		point.position.x=86*(2*i-1)
		traces.append(point)
		n.add_child(point)
		point.create_tween().set_trans(Tween.TRANS_SINE).tween_property(point,"position:x",0.,.32)
	await attendre(.32)
	for point in traces:point.queue_free()
	n.eclair(.7)

func option_auto(i,c):
	if not c.cle in Cartes.FORMES:return {}
	if i==0 and decision.size():return decision
	return R.formes(R.j[i],c).back()


func jouer(c, recycle := false, option:Dictionary={}) -> void:
	var non := R.empechement(0, c)
	if etat != "moi" or non != "": message(non); placer(); return
	decision=option
	if c.cle in Cartes.FORMES and option.is_empty() and libre_essai:
		var choix=R.formes(R.j[0],c)
		if choix.size()>1:
			presenter(c,choix)
			return
		decision=choix.front()
	attaquants.clear()
	if c.m.type == "sort" and c.m.cible != "":
		sort_en_main = c; message({"mc":"Choisis une de tes créatures.","ec":"Choisis une créature adverse.","ech":"Touche une créature adverse ou son portrait."}[c.m.cible],99); passer("cible"); return
	passer("attente")
	if recycle:
		var n: Carte = noeuds[c]; noeuds.erase(c); R.recycler(0, c); disparaitre(n); message("Énergie recyclée : tu pioches 1 carte."); await montrer()
	elif c.m.type == "energie":
		R.poser_energie(0, c); placer(); effets.impact(place[0].energies, c.couleur(), 0.6); await attendre(0.2)
	elif c.m.type == "creature": await arriver(0, c)
	else: await jeter(0, c, null)
	if R.gagnant < 0: passer("moi")

func arriver(i: int, c) -> void:
	var n := noeud(c, place[i].portrait); var opt=option_auto(i,c)
	if libre_essai and opt.size():
		n.z_index=45
		if opt.t in Cartes.PAIRES:
			n.aller(pos_message,.8,0,.24)
			await infusion(n,opt.t)
		n.montrer_forme(c.cle+"_"+opt.t)
	R.invoquer(i,c,opt.get("t",""),opt.get("prix",[]))
	n.forme_sort=""
	var mots:Array=c.m.mots
	placer(0.35)
	await attendre(0.3)
	effets.impact(n.position, c.couleur(), 1.1); n.eclair(0.5)
	if i == 0 and "dra" in mots: message("%s : tu pioches 1 carte." % Cartes.CARTES[c.apercu()].nom)
	await montrer()

func jeter(i: int, c, cible) -> void:
	var n := noeud(c, place[i].portrait); n.z_index = 45; n.halo = Color.TRANSPARENT
	var opt=option_auto(i,c)
	var el=opt.get("t",c.couleur())
	if libre_essai and c.cle=="parchemin":el=Regles.type_paye(Regles.compter(R.paiement(R.j[i],c)))
	n.aller(pos_message, 0.8, 0, 0.28)
	if libre_essai and el in Cartes.PAIRES:await infusion(n,el)
	if libre_essai and c.cle in ["parchemin","tmp"]:n.montrer_forme(c.cle+"_"+el)
	await attendre(0.55)
	noeuds.erase(c)
	if c.m.cible != "":
		var but: Vector2 = noeuds[cible].position if cible else place[1 - i].portrait
		var t := create_tween().set_parallel(); t.tween_property(n, "modulate:a", 0.0, 0.25); t.tween_property(n, "scale", Vector2.ONE * 0.5, 0.25)
		await effets.projectile(pos_message, but, el)
	else:
		create_tween().tween_property(n, "modulate:a", 0.0, 0.3)
		var l: Dictionary = place[i if c.m.id in ["sou","mur","ren","tem","pro","cri","sag","sve","svt","sva","svf"] else 1 - i]; var r := Vector2(l.l_creatures, l.h_creature)
		await effets.pluie(Rect2(l.creatures - r / 2, r), el)
	n.queue_free()
	R.lancer(i,c,cible,opt.get("t",""),opt.get("prix",[]),allie_eclair if i==0 else null)
	allie_eclair=null
	await montrer()

# Montre en grand la carte que l'adversaire joue.
func reveler(c, t: String) -> void:
	message(t); var n := noeud(c, place[1].portrait); n.z_index = 45
	n.aller(Vector2(W / 2, H * 0.45), 1.15 if not couche else 1.0, 0, 0.3); await attendre(1.35)

# Une attaque : la carte se lève, fonce sur sa cible, puis revient.
func charger(i: int, a, bs: Array) -> void:
	var n: Carte = noeuds[a]; var base := n.scale.x
	var but: Vector2 = place[1 - i].portrait if bs.is_empty() else noeuds[bs[0]].position
	n.z_index = 45; n.aller(n.position + Vector2(0, 16 if i == 0 else -16), base * 1.15, 0.05, 0.2); await attendre(0.24)
	var sens := (but - n.position).normalized()
	if n.mouvement: n.mouvement.kill()
	n.mouvement = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	n.mouvement.tween_property(n, "position", but - sens * (30.0 if bs.is_empty() else place[i].h_creature * 0.45), 0.17)
	await n.mouvement.finished
	effets.impact(but, a.m.el, 1.2); secouer(5)
	R.frapper(i, a, bs); await montrer()

func resoudre(i: int, paires: Array) -> void:
	for p in paires:
		if R.gagnant >= 0: return
		if p[0].h <= 0: continue
		await charger(i, p[0], p[1].filter(func(b): return b.h > 0))
		if R.gagnant < 0: await attendre(0.12)

func attaquer() -> void:
	var att := R.j[0].plateau.filter(func(c): return c in attaquants)
	var bl := IA.blocages(R, 1, att); var nb := 0
	attaque_faite=true
	attaquants = att; passer("attente")
	for a in att: nb += bl[a].size()
	message("L’adversaire bloque !" if nb else "Aucun blocage."); await attendre(0.6)
	attaquants = []
	await resoudre(0, att.map(func(a): return [a, bl[a]]))
	if R.gagnant < 0: passer("moi")

func finir_tour() -> void:
	attaquants.clear(); tour = 1; passer("attente"); message("Tour adverse", 1.5); await attendre(0.7)
	R.debut_tour(1); await montrer()
	if R.gagnant < 0: await tour_adverse()
	if R.gagnant >= 0: return
	attaque_faite=false
	tour = 0; R.debut_tour(0); message("À toi !", 1.6); await montrer()
	if R.gagnant < 0: passer("moi")

func tour_adverse() -> void:
	var e := IA.energie(R, 1)
	if e.size():
		if e[1] == "poser": noeud(e[0], place[1].portrait); R.poser_energie(1, e[0]); placer()
		else: R.recycler(1, e[0]); message("L’adversaire recycle une énergie."); await montrer()
		await attendre(0.55)
	while R.gagnant < 0:
		var c = IA.creature(R, 1)
		if c == null: break
		var opt=option_auto(1,c)
		var cle=c.cle+"_"+opt.t if opt.size() else c.cle
		await reveler(c, "L’adversaire invoque %s." % Cartes.CARTES[cle].nom)
		await arriver(1,c)
	while R.gagnant < 0:
		var s := IA.sort(R, 1)
		if s.is_empty(): break
		var cle=s[0].cle
		if cle=="tmp":cle+="_"+option_auto(1,s[0]).t
		if cle=="parchemin":cle+="_"+Regles.type_paye(Regles.compter(R.paiement(R.j[1],s[0])))
		await reveler(s[0], "L’adversaire lance %s." % Cartes.CARTES[cle].nom)
		await jeter(1, s[0], s[1])
	if R.gagnant >= 0: return
	assaillants = IA.attaquants(R, 1)
	if assaillants.is_empty(): return
	placer(); message("L’adversaire attaque !"); await attendre(0.8)
	blocs.clear(); bloqueur = null
	if R.j[0].plateau.any(func(b):return assaillants.any(func(a):return R.peut_bloquer(b,a))):
		if afficher_aide:message("Touche ta créature pour bloquer." if assaillants.size() == 1 else "Touche ta créature, puis l’attaquant à bloquer.", 99)
		passer("bloc"); await bloque
	passer("attente"); texte_message = ""
	var paires := []
	for a in assaillants: paires.append([a, R.j[0].plateau.filter(func(b): return blocs.get(b) == a)])
	assaillants = []; blocs = {}; bloqueur = null
	await resoudre(1, paires)

func finir() -> void:
	etat = "fin"; texte_message = ""; await attendre(0.7); fini = true; voile.queue_redraw()
var fini := false

# --- Boutons ---
func boutons() -> Array:
	if zoom:
		var y := H - 62.0 if not couche else H - 66.0; var x := W / 2
		var res := []
		var libre: bool = etat == "moi" and zoom_carte in R.j[0].main
		if couche: x = W * 0.66
		if libre and R.empechement(0, zoom_carte) == "":
			var t: String = {"energie": "Poser", "creature": "Invoquer", "sort": "Lancer"}[zoom_carte.m.type]
			if zoom_carte.m.type == "energie":
				res.append({"id": "recycler", "t": "Recycler", "r": Rect2(x - 170, y - 62, 160, 50)})
				res.append({"id": "jouer", "t": t, "fort": true, "r": Rect2(x + 10, y - 62, 160, 50)})
			else: res.append({"id": "jouer", "t": t, "fort": true, "r": Rect2(x - 100, y - 62, 200, 50)})
		res.append({"id": "fermer", "t": "Fermer", "r": Rect2(x - 70, y, 140, 42)})
		return res
	if etat == "fin": return [{"id": "rejouer", "t": "Rejouer", "fort": true, "r": Rect2(W / 2 - 100, H * 0.6, 200, 54)}] if fini else []
	if etat == "debut":
		var y := H - 72 if couche else H - 140
		var n := R.j[0].taille_main - 1
		var res := [{"id": "garder", "t": "Garder", "fort": true, "r": Rect2(W / 2 + 6, y, 160, 50)}]
		if n >= 4: res.append({"id": "changer", "t": "Changer (%d cartes)" % n, "r": Rect2(W / 2 - 166, y, 160, 50)})
		return res
	var b := {"id": "principal", "fort": true, "r": Rect2(W - 122, H - 70, 114, 52) if couche else Rect2(W - 126, H - 60, 112, 40)}
	match etat:
		"moi": b.t = "Attaquer (%d)" % attaquants.size() if attaquants.size() else "Fin de tour"
		"cible","initiative": b.t = "Annuler"
		"bloc": b.t = "Bloquer (%d)" % blocs.size() if blocs.size() else "Ne pas bloquer"
		_: b.t = "Adversaire…" if tour else "…"; b.actif = false
	return [b]

func action(id: String) -> void:
	match id:
		"garder": garder()
		"changer": changer_main()
		"fermer": fermer_zoom()
		"jouer": var c = zoom_carte; fermer_zoom(); jouer(c)
		"recycler": var c = zoom_carte; fermer_zoom(); jouer(c, true)
		"rejouer":
			if libre_essai:get_tree().reload_current_scene()
			else:
				fini=false
				nouvelle_partie()
		"principal":
			match etat:
				"moi":
					if attaquants.size(): attaquer()
					else: finir_tour()
				"cible","initiative": cible_eclair=null; allie_eclair=null; sort_en_main = null; texte_message = ""; passer("moi")
				"bloc": bloque.emit()

# --- Grande carte ---
func agrandir(c) -> void:
	zoom_carte = c; zoom = Carte.new(c); zoom.detail = c in R.j[0].main; zoom.z_index = 61; add_child(zoom)
	var t := minf(1.35, (H - 320) / 284.0) if not couche else (H - 40) / 284.0
	var p := Vector2(W / 2, 24 + 142 * t) if not couche else Vector2(W * 0.28, H / 2)
	zoom.position = noeuds[c].position if noeuds.has(c) else p; zoom.scale = noeuds[c].scale if noeuds.has(c) else Vector2.ONE
	zoom.aller(p, t, 0, 0.2); voile.queue_redraw()

func fermer_zoom() -> void:
	if zoom: zoom.queue_free()
	zoom = null; zoom_carte = null; voile.queue_redraw()

func _dessine_voile() -> void:
	if apercus.size():
		dessiner_formes()
		return
	if zoom:
		voile.draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.03, 0.02, 0.82))
		var x := W * 0.66 if couche else W / 2; var y := H * 0.16 if couche else 24 + 284 * minf(1.35, (H - 320) / 284.0) + 28
		var large := minf(W - 50, 360); var non := R.empechement(0, zoom_carte) if etat == "moi" and zoom_carte in R.j[0].main else ""
		var lignes := Carte.couper(Cartes.texte(zoom_carte.apercu()).replace("🪨🪨","2 Terre"), 15, large)
		if lignes.size() == 1 and lignes[0] == "": lignes = PackedStringArray(["Pas de capacité."])
		if not couche and lignes.size() > 5: y -= 8
		for l in lignes: Style.texte(voile, l, x, y, 15); y += 20
		if non != "": Style.texte(voile, non, x, y + 6, 15, Style.OR, large)
		for b in boutons(): Hud.bouton(voile, b)
	elif etat == "fin" and fini:
		voile.draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.03, 0.02, 0.8))
		var gagne := R.gagnant == 0
		Style.texte(voile, "Victoire !" if gagne else "Défaite", W / 2, H * 0.36, 48, Style.OR if gagne else Style.ROUGE)
		Style.texte(voile, "Victoire de l’élément %s." % mon_element.capitalize() if gagne else "Garde des créatures pour bloquer et retente ta chance.", W / 2, H * 0.47, 16, Style.CREME, W - 40)
		for b in boutons(): Hud.bouton(voile, b)

# --- Toucher ---
var zoom_appui := false
var doigt := -1
var debut := Vector2()
var temps := 0.0
var sous                 # carte sous le doigt
var tenue: Carte         # carte de la main que l'on fait glisser

func carte_en(p: Vector2):
	var m := R.j[0].main
	for k in range(m.size() - 1, -1, -1):
		if noeuds.has(m[k]) and noeuds[m[k]].contient(p): return m[k]
	for i in 2:
		for c in R.j[i].plateau:
			if noeuds.has(c) and noeuds[c].contient(p): return c
	return null

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and doigt < 0: doigt = e.index; _appui(e.position)
		elif not e.pressed and e.index == doigt: doigt = -1; _lache(e.position, e.canceled)
	elif e is InputEventScreenDrag and e.index == doigt: _glisse(e.position)

func _appui(p: Vector2) -> void:
	zoom_appui = false
	debut = p; temps = 0.0; sous = null; tenue = null
	if zoom == null and etat != "fin" and bouton_en(p) == "" and not barre_en(p): sous = carte_en(p)

func barre_en(p: Vector2) -> bool:
	return etat != "debut" and (place[0].barre.has_point(p) or place[1].barre.has_point(p))

func bouton_en(p: Vector2) -> String:
	for b in boutons():
		if b.get("actif", true) and b.r.grow(4).has_point(p): return b.id
	return ""

func _glisse(p: Vector2) -> void:
	if tenue == null and sous != null and etat == "moi" and zoom == null and sous in R.j[0].main and p.distance_to(debut) > 14:
		tenue = noeuds[sous]; tenue.z_index = 46
		if tenue.mouvement: tenue.mouvement.kill()
		tenue.rotation = 0
	if tenue: tenue.position = p - Vector2(0, 40)

func _lache(p: Vector2, annule: bool) -> void:
	if apercus.size():
		sous=null
		fermer_formes(p,annule)
		return
	var c = sous; sous = null
	if tenue:
		tenue = null
		var haut := H - (140.0 if couche else 175.0)
		if annule or etat != "moi" or p.y > haut: placer(); return
		var non := R.empechement(0, c)
		if non != "": message(non); placer(); return
		# Comme au toucher, laisser choisir avant de consommer l’action du tour.
		if c.m.type == "energie":
			placer()
			agrandir(c)
			return
		var but = carte_en_face(p,0 if c.m.get("cible")=="mc" else 1)
		jouer(c)
		if etat == "cible" and (but != null or viser_heros(p)): choisir_cible(but)
		return
	if annule or zoom_appui: return
	var b := bouton_en(debut)
	if b != "":
		if bouton_en(p) == b: action(b)
		return
	if zoom:
		fermer_zoom()
		return
	if p.distance_to(debut) > 24: return
	toucher(c, p)

func carte_en_face(p,i:=1):
	for c in R.j[i].plateau:
		if noeuds.has(c) and noeuds[c].contient(p): return c
	return null

func viser_heros(p: Vector2) -> bool: return place[1].barre.grow(8).has_point(p) or p.distance_to(place[1].portrait) < 40

func choisir_cible(c) -> void:
	if not R.cible_valide(0,sort_en_main,c):return
	if sort_en_main.m.id=="ecl" and not allie_eclair:
		if R.j[0].plateau.size()>1:
			cible_eclair=c
			message("Choisis un allié pour Initiative.",99)
			passer("initiative")
			return
		if R.j[0].plateau.size()==1:allie_eclair=R.j[0].plateau[0]
	var s = sort_en_main; sort_en_main = null; texte_message = ""; passer("attente")
	await jeter(0, s, c)
	if R.gagnant < 0: passer("moi")

func toucher(c, p: Vector2) -> void:
	match etat:
		"initiative":
			if c in R.j[0].plateau:
				allie_eclair=c
				choisir_cible(cible_eclair)
				cible_eclair=null
			return
		"cible":
			if c != null and R.cible_valide(0,sort_en_main,c): choisir_cible(c); return
			if viser_heros(p): choisir_cible(null); return
		"moi":
			if c != null and c in R.j[0].plateau and not attaque_faite and R.peut_attaquer(c):
				if c in attaquants: attaquants.erase(c)
				else: attaquants.append(c)
				placer(0.15); return
		"bloc":
			if c != null and c in R.j[0].plateau and assaillants.any(func(a):return R.peut_bloquer(c,a)):
				if blocs.has(c): blocs.erase(c); bloqueur = null
				elif assaillants.size() == 1: blocs[c] = assaillants[0]
				else: bloqueur = null if bloqueur == c else c
				placer(0.15); return
			if c != null and c in assaillants and bloqueur != null:
				if not R.peut_bloquer(bloqueur,c):
					message("Camouflage empêche le blocage." if c.a_mot("cam") else "Il faut Vol ou Portée pour bloquer.",2)
					return
				blocs[bloqueur] = c; bloqueur = null; placer(0.15); return
	if c != null: agrandir(c)

func _process(d: float) -> void:
	if vie_message > 0:
		vie_message -= d
		if vie_message <= 0: texte_message = ""
	if doigt >= 0:
		temps += d
		# Appui long : lire n'importe quelle carte.
		if temps > 0.45 and sous != null and tenue == null and zoom == null and etat in ["moi", "bloc", "cible"]:
			var c = sous; sous = null; zoom_appui = true; agrandir(c)
