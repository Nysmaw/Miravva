extends RefCounted
# Les règles du duel, sans aucune image. Repris de combat.js, le jeu web.
# Chaque action écrit dans `journal` ce qui s'est passé, pour que l'écran le montre.

const Cartes = preload("cartes.gd")
const MAIN_MAX := 8
const PLATEAU_MAX := 5

class Carte extends RefCounted:
	var cle: String
	var m: Dictionary
	var a := 0
	var h := 0
	var mh := 0
	var prete := false    # peut attaquer
	var bloque := false   # a déjà bloqué
	var usee := false     # énergie dépensée
	func _init(k: String) -> void:
		cle = k; m = Cartes.CARTES[k]; neuve()
	func neuve() -> void:
		a = m.get("a", 0); h = m.get("h", 0); mh = h; prete = false; bloque = false; usee = false
	func a_mot(k: String) -> bool: return k in m.get("mots", [])

class Joueur extends RefCounted:
	var pv := 20
	var pioche: Array[Carte] = []
	var main: Array[Carte] = []
	var plateau: Array[Carte] = []
	var energies: Array[Carte] = []
	var defausse: Array[Carte] = []
	var energie_posee := false
	var taille_main := 7
	func libres() -> int: return energies.filter(func(e): return not e.usee).size()

var j: Array[Joueur] = []
var journal: Array[Dictionary] = []
var gagnant := -1
var hasard := RandomNumberGenerator.new()

func _init(moi := "eau", autre := "feu", graine := -1) -> void:
	if graine >= 0: hasard.seed = graine
	else: hasard.randomize()
	for el in [moi, autre]:
		var p := Joueur.new()
		for k in Cartes.DECKS[el]:
			for n in Cartes.DECKS[el][k]: p.pioche.append(Carte.new(k))
		j.append(p); distribuer(p)
	# L'adversaire reprend sa main s'il a trop peu ou trop d'énergies.
	var e := j[1]
	while e.taille_main > 4 and (nb_energies(e) < 2 or nb_energies(e) > 5): reprendre(1)

func nb_energies(p: Joueur) -> int: return p.main.filter(func(c): return c.m.type == "energie").size()

func distribuer(p: Joueur) -> void:
	p.pioche.append_array(p.main); p.main.clear()
	for k in range(p.pioche.size() - 1, 0, -1):
		var q := hasard.randi_range(0, k); var c := p.pioche[k]; p.pioche[k] = p.pioche[q]; p.pioche[q] = c
	for k in p.taille_main: p.main.append(p.pioche.pop_back())

func reprendre(i: int) -> void:
	j[i].taille_main -= 1; distribuer(j[i])

func noter(d: Dictionary) -> void: journal.append(d)

func piocher(i: int) -> void:
	if gagnant >= 0: return
	var p := j[i]
	if p.pioche.is_empty():
		p.pv -= 1; noter({"t": "pv", "i": i, "n": -1, "vide": true}); verifier(); return
	recevoir(i,p.pioche.pop_back())

# Seule la carte trouvée quitte la pioche. Son sommet est en fin de tableau.
func chercher(i:int, energie:bool):
	var pile:=j[i].pioche
	for k in range(pile.size()-1,-1,-1):
		var m:=pile[k].m
		if (m.type=="energie" if energie else m.type=="creature" and m.cout in [1,2]):
			recevoir(i,pile.pop_at(k))
			return

func recevoir(i:int,c:Carte):
	var p:=j[i]
	if p.main.size() >= MAIN_MAX:
		p.defausse.append(c); noter({"t": "brule", "i": i, "c": c})
	else:
		p.main.append(c); noter({"t": "pioche", "i": i, "c": c})

func debut_tour(i: int, sans_pioche := false) -> void:
	var p := j[i]
	for e in p.energies: e.usee = false
	p.energie_posee = false
	if not sans_pioche: piocher(i)
	for c in p.plateau: c.prete = not c.a_mot("def")
	for c in j[1 - i].plateau: c.bloque = false

# Pourquoi cette carte ne peut pas être jouée. Vide si elle peut l'être.
func empechement(i: int, c: Carte) -> String:
	var p := j[i]
	if gagnant >= 0 or not c in p.main: return "Cette carte n’est pas dans ta main."
	if c.m.type == "energie": return "Tu as déjà posé une énergie ce tour." if p.energie_posee else ""
	var manque: int = c.m.cout - p.libres()
	if manque > 0: return "Il te manque %d énergie%s." % [manque, "s" if manque > 1 else ""]
	if c.m.type == "creature": return "Ton plateau est plein." if p.plateau.size() >= PLATEAU_MAX else ""
	if c.cle == "pluie" and j[1 - i].plateau.is_empty() and not p.plateau.any(func(x): return x.h < x.mh):
		return "Aucune cible : pas de créature adverse ni d’allié blessé."
	if c.cle == "pluie_feu" and j[1 - i].plateau.is_empty(): return "L’adversaire n’a aucune créature en jeu."
	return ""

func poser_energie(i: int, c: Carte) -> bool:
	if c.m.type != "energie" or empechement(i, c) != "": return false
	j[i].main.erase(c); j[i].energies.append(c); j[i].energie_posee = true
	return true

func recycler(i: int, c: Carte) -> bool:
	if c.m.type != "energie" or empechement(i, c) != "": return false
	j[i].main.erase(c); j[i].defausse.append(c); j[i].energie_posee = true
	piocher(i); return true

func payer(p: Joueur, n: int) -> void:
	for e in p.energies:
		if n > 0 and not e.usee: e.usee = true; n -= 1

func invoquer(i: int, c: Carte) -> bool:
	if c.m.type != "creature" or empechement(i, c) != "": return false
	var p := j[i]
	payer(p, c.m.cout); p.main.erase(c); p.plateau.append(c); c.prete = c.a_mot("cha")
	if c.a_mot("dra"): piocher(i)
	return true

# cible : une Carte adverse, ou null pour le héros adverse.
func lancer(i: int, c: Carte, cible: Carte = null) -> bool:
	if c.m.type != "sort" or empechement(i, c) != "": return false
	var p := j[i]; var o := j[1 - i]
	if cible and not cible in o.plateau: return false
	payer(p, c.m.cout); p.main.erase(c); p.defausse.append(c)
	match c.cle:
		"prospecteur","cristal": chercher(i,c.cle=="prospecteur")
		"parchemin":
			piocher(i)
			piocher(i)
		"pluie":
			for x in o.plateau: blesser(x, 1)
			for x in p.plateau: soigner(x, 1)
		"pluie_feu":
			for x in o.plateau: blesser(x, 2)
		"tourbillon", "boule":
			if cible: blesser(cible, 3)
			else: blesser_heros(1 - i, 3)
	nettoyer(); return true

func blesser(c: Carte, n: int) -> void:
	c.h -= n; noter({"t": "vie", "c": c, "n": -n})

func soigner(c: Carte, n: int) -> void:
	n = mini(n, c.mh - c.h)
	if c.h > 0 and n > 0: c.h += n; noter({"t": "vie", "c": c, "n": n})

func blesser_heros(i: int, n: int) -> void:
	j[i].pv -= n; noter({"t": "pv", "i": i, "n": -n})

func nettoyer() -> void:
	for i in 2:
		for c in j[i].plateau.duplicate():
			if c.h <= 0:
				j[i].plateau.erase(c); j[i].defausse.append(c); noter({"t": "mort", "i": i, "c": c})
	verifier()

func verifier() -> void:
	if gagnant < 0 and (j[0].pv <= 0 or j[1].pv <= 0): gagnant = 1 if j[0].pv <= 0 else 0

# --- Combat ---
static func bonus(a: Carte, t: Carte) -> int: return 1 if Cartes.AVANTAGE[a.m.el] == t.m.el else 0
static func degats(a: Carte, t: Carte) -> int: return a.a + bonus(a, t)

func peut_attaquer(c: Carte) -> bool: return c.prete and c.h > 0 and not c.a_mot("def")
func peut_bloquer(c: Carte) -> bool: return c.h > 0 and not c.bloque

# Contre plusieurs bloqueurs : tuer d'abord les plus gros, le reste sur un survivant.
func repartir(a: Carte, bs: Array) -> Array:
	var reste := a.a; var d := []; d.resize(bs.size()); d.fill(0)
	var ordre := range(bs.size())
	ordre.sort_custom(func(x, y): return bs[x].a + bs[x].h > bs[y].a + bs[y].h)
	for k in ordre:
		var besoin := maxi(1, bs[k].h - bonus(a, bs[k]))
		if reste >= besoin: d[k] = besoin; reste -= besoin
	if reste > 0:
		var sur: int = ordre[0]
		for k in ordre:
			if d[k] < bs[k].h: sur = k; break
		d[sur] += reste
	return d

# Une attaque : bs est vide si rien ne bloque.
func frapper(i: int, a: Carte, bs: Array) -> void:
	if gagnant >= 0 or a.h <= 0: return
	a.prete = false
	if bs.is_empty():
		var n := mini(j[1 - i].pv, a.a)
		blesser_heros(1 - i, a.a)
		if a.a_mot("vdv"): soigner(a, n)
		nettoyer(); return
	var d := repartir(a, bs); var soins := {}
	for k in bs.size():
		var b: Carte = bs[k]
		b.bloque = true
		if d[k] > 0:
			var n: int = d[k] + bonus(a, b)
			if a.a_mot("vdv"): soins[a] = soins.get(a, 0) + mini(b.h, n)
			blesser(b, n)
	for b in bs:
		var n := degats(b, a)
		if b.a_mot("vdv"): soins[b] = soins.get(b, 0) + mini(maxi(a.h, 0), n)
		blesser(a, n)
	for c in soins: soigner(c, soins[c])
	nettoyer()
