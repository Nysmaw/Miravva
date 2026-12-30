extends SceneTree
# Vérifie les règles du duel, puis fait jouer 600 parties à l'ordinateur contre lui-même.

const Regles = preload("res://duel/regles.gd")
const IA = preload("res://duel/adversaire.gd")
var fautes := 0

func ok(vrai: bool, quoi: String) -> void:
	if not vrai: fautes += 1; print("RATÉ : ", quoi)

func vide() -> Regles:
	var r := Regles.new("eau", "feu", 1)
	for p in r.j: p.pioche.append_array(p.main); p.main.clear()
	return r

func met(r: Regles, i: int, cle: String) -> Regles.Carte:
	var c := Regles.Carte.new(cle); c.prete = true; r.j[i].plateau.append(c); return c

func main_de(r: Regles, i: int, cle: String, energies := 0) -> Regles.Carte:
	var c := Regles.Carte.new(cle); r.j[i].main.append(c)
	for k in energies: r.j[i].energies.append(Regles.Carte.new("energie_eau"))
	return c

func _init() -> void:
	var r := vide()
	var j:=r.j[0]
	j.pioche.clear()
	for k in ["pluie","pel_eau","energie_eau","mur_eau","ele_eau"]:
		j.pioche.append(Regles.Carte.new(k))
	var premier:=j.pioche[3]
	ok(r.lancer(0,main_de(r,0,"prospecteur",1)) and j.main.back().cle=="energie_eau" and j.libres()==0,"Prospecteur")
	ok(r.lancer(0,main_de(r,0,"cristal",1)) and j.main.back()==premier and j.pioche.back().cle=="ele_eau","Cristal, première petite créature")
	ok(r.lancer(0,main_de(r,0,"parchemin",2)) and j.main[2].cle=="ele_eau" and j.main[3].cle=="pel_eau" and j.libres()==0,"Parchemin et ordre des cartes restantes")
	ok(r.lancer(0,main_de(r,0,"cristal",1)) and j.pioche.size()==1 and j.pv==20,"Recherche infructueuse")
	r=vide()
	var a := met(r, 0, "ele_eau"); var b := met(r, 1, "mur_feu")
	r.frapper(0, a, [b])
	ok(b.h == 1 and a.h == 3, "avantage de l'eau (4 dégâts) et lien de vie : %d %d" % [b.h, a.h])
	r = vide(); a = met(r, 1, "pel_feu"); b = met(r, 0, "pel_eau"); r.frapper(1, a, [b])
	ok(b.h == 1 and a.h == -1 and r.j[1].plateau.is_empty(), "le feu n'a pas de bonus contre l'eau")
	r = vide(); a = met(r, 0, "ele_eau"); a.h = 1; r.frapper(0, a, [])
	ok(r.j[1].pv == 17 and a.h == 3 and not a.prete, "attaque directe et lien de vie plafonné")
	r = vide(); a = met(r, 0, "ele_eau"); a.h = 1; b = met(r, 1, "ele_feu"); r.frapper(0, a, [b])
	ok(a.h <= 0 and b.h <= 0 and r.j[0].plateau.is_empty() and r.j[1].plateau.is_empty(), "échange mortel, pas de soin d'une carte morte")
	r = vide(); a = met(r, 1, "ele_feu"); b = met(r, 0, "pel_eau"); var b2 := met(r, 0, "pes_eau"); r.frapper(1, a, [b, b2])
	ok(a.h == -1 and b.h == 0 and b2.h == 2, "deux bloqueurs : %d %d %d" % [a.h, b.h, b2.h])
	r = vide(); a = met(r, 0, "pel_eau"); a.h = 1; b = met(r, 1, "pel_feu"); var p := main_de(r, 0, "pluie", 2)
	ok(r.lancer(0, p) and a.h == 2 and r.j[1].plateau.is_empty() and r.j[0].libres() == 0, "Pluie")
	r = vide(); p = main_de(r, 0, "pluie", 2); ok(r.empechement(0, p) != "", "Pluie sans cible refusée")
	r = vide(); p = main_de(r, 0, "tourbillon", 2); ok(not r.lancer(0, p), "sort trop cher refusé")
	r = vide(); p = main_de(r, 0, "tourbillon", 3); r.lancer(0, p); ok(r.j[1].pv == 17, "Tourbillon sur le héros")
	r = vide(); p = main_de(r, 0, "pes_eau", 1); r.invoquer(0, p); ok(r.j[0].main.size() == 1 and not p.prete, "Petit esprit pioche et attend")
	r = vide(); p = main_de(r, 0, "ele_feu", 3); r.invoquer(0, p); ok(p.prete, "Charge")
	r = vide(); met(r, 0, "mur_eau"); r.debut_tour(0); ok(not r.peut_attaquer(r.j[0].plateau[0]), "le Mur n'attaque pas")
	r = vide(); p = main_de(r, 0, "energie_eau"); b = main_de(r, 0, "energie_eau")
	ok(r.poser_energie(0, p) and not r.poser_energie(0, b) and not r.recycler(0, b), "une seule énergie par tour")
	r = vide(); r.j[0].pioche.clear(); r.debut_tour(0); ok(r.j[0].pv == 19, "pioche vide : 1 dégât")
	r = vide(); for k in 8: main_de(r, 0, "energie_eau")
	r.piocher(0); ok(r.j[0].main.size() == 8 and r.j[0].defausse.size() == 1, "main pleine")
	r = vide(); r.j[1].pv = 3; a = met(r, 0, "ele_eau"); r.frapper(0, a, []); ok(r.gagnant == 0, "victoire")
	parties()
	print("règles : ", "TOUT EST BON" if fautes == 0 else "%d ratés" % fautes); quit(1 if fautes else 0)

func parties() -> void:
	var gains := [0, 0]; var tours := []
	for g in 600:
		var r := Regles.new("eau", "feu", g); var i := 0; var t := 0
		while r.gagnant < 0 and t < 200:
			r.debut_tour(i, t == 0); tour(r, i); i = 1 - i; t += 1
			for p in r.j:
				var n := p.pioche.size() + p.main.size() + p.plateau.size() + p.energies.size() + p.defausse.size()
				if n != 30 or p.main.size() > 8 or p.plateau.size() > 5: ok(false, "cartes perdues : %d" % n)
		ok(r.gagnant >= 0, "partie %d sans fin" % g)
		gains[r.gagnant] += 1; tours.append(ceili(t / 2.0))
	tours.sort()
	print("600 parties : eau %d, feu %d ; tours par joueur : médiane %d, de %d à %d" % [gains[0], gains[1], tours[300], tours[0], tours[-1]])

func tour(r: Regles, i: int) -> void:
	var e := IA.energie(r, i)
	if e.size(): r.call("poser_energie" if e[1] == "poser" else "recycler", i, e[0])
	while r.gagnant < 0:
		var c = IA.creature(r, i)
		if c == null: break
		r.invoquer(i, c)
	while r.gagnant < 0:
		var s := IA.sort(r, i)
		if s.is_empty(): break
		ok(r.lancer(i, s[0], s[1]), "sort de l'ordinateur")
	if r.gagnant >= 0: return
	var att := IA.attaquants(r, i); var bl := IA.blocages(r, 1 - i, att)
	for a in att: r.frapper(i, a, bl[a].filter(func(b): return b.h > 0))
