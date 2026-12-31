extends RefCounted
# Les règles du duel, sans aucune image. Repris de combat.js, le jeu web.
# Chaque action écrit dans `journal` ce qui s'est passé, pour que l'écran le montre.

const Cartes = preload("cartes.gd")
const MAIN_MAX := 8
const PLATEAU_MAX := 5

class Carte extends RefCounted:
	var cle: String
	var origine: String
	var element := "eau"
	var temporaire := 0
	var paiement := {}
	func couleur() -> String:
		if not m.el.is_empty():return m.el
		return paiement.keys()[0] if paiement.size()==1 else element
	func apercu() -> String:
		return cle+"_"+element if cle in Cartes.FORMES else cle
	var m: Dictionary
	var a := 0
	var h := 0
	var mh := 0
	var prete := false    # peut attaquer
	var bloque := false   # a déjà bloqué
	var usee := false     # énergie dépensée
	func _init(k: String) -> void:
		origine=k; cle = k; m = Cartes.CARTES[k]; neuve()
	func neuve() -> void:
		temporaire=0; a = m.get("a", 0); h = m.get("h", 0); mh = h; prete = false; bloque = false; usee = false
	func a_mot(k: String) -> bool: return k in m.get("mots", [])

class Joueur extends RefCounted:
	var pv := 20
	var maximum := 20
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
# Les pioches guidées de la v24 sont préparées depuis le sommet.
var pioche_guidee := true
var hasard := RandomNumberGenerator.new()

func _init(moi := "eau", autre := "feu", graine := -1) -> void:
	if graine >= 0: hasard.seed = graine
	else: hasard.randomize()
	for el in [moi, autre]:
		var p := Joueur.new()
		var deck=Cartes.deck(el)
		for k in deck:
			for n in deck[k]:
				var c=Carte.new(k)
				c.element=el
				p.pioche.append(c)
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
	for k in (range(pile.size()-1,-1,-1) if pioche_guidee else range(pile.size())):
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
	for b in j[1-i].plateau:
		if b.temporaire:
			b.a-=b.temporaire
			b.temporaire=0
			noter({"t":"force","c":b})
	for e in p.energies: e.usee = false
	p.energie_posee = false
	if not sans_pioche: piocher(i)
	for c in p.plateau: c.prete = not c.a_mot("def")
	for c in j[1 - i].plateau: c.bloque = false

func poser_energie(i: int, c: Carte) -> bool:
	if c.m.type != "energie" or empechement(i, c) != "": return false
	j[i].main.erase(c); j[i].energies.append(c); j[i].energie_posee = true
	return true

func recycler(i: int, c: Carte) -> bool:
	if c.m.type != "energie" or empechement(i, c) != "": return false
	j[i].main.erase(c); j[i].defausse.append(c); j[i].energie_posee = true
	piocher(i); return true

# Une couleur imposée d'abord, puis les énergies génériques. La sélection
# explicite permet au prochain lot de proposer plusieurs formes pour un paiement.
func paiement(p:Joueur,c:Carte,forme:="",selection:Array=[]) -> Array:
	var libres=p.energies.filter(func(e):return not e.usee)
	var cout:int=libres.size() if c.cle=="sei" else c.m.cout
	if libres.size()<c.m.cout:return []
	var choix=[]
	if not selection.is_empty():
		if selection.size()!=cout:return []
		for e in selection:
			if not e in libres:return []
			libres.erase(e)
			choix.append(e)
		libres=choix.duplicate()
		choix.clear()
	var requis:String=forme if c.cle in Cartes.FORMES else c.m.el
	if not forme.is_empty() and not c.cle in Cartes.FORMES:return []
	var n:int=c.m.get("paiement",{}).get(requis,0 if requis.is_empty() else 1)
	for e in libres.duplicate():
		if n and e.m.el==requis:
			choix.append(e)
			libres.erase(e)
			n-=1
	if n:return []
	choix.append_array(libres.slice(0,cout-choix.size()))
	return choix

func empechement(i:int,c:Carte) -> String:
	var p=j[i]
	var o=j[1-i]
	if gagnant>=0 or not c in p.main:return "Cette carte n’est pas dans ta main."
	if c.m.type=="energie":return "Tu as déjà posé une énergie ce tour." if p.energie_posee else ""
	if p.libres()<c.m.cout:return "Énergie insuffisante."
	if paiement(p,c).is_empty():return "Il faut deux énergies Terre." if c.cle=="sei" else "Il manque une énergie "+c.m.el+"."
	if c.m.type=="creature":return "Ton plateau est plein." if p.plateau.size()>=PLATEAU_MAX else ""
	match c.m.id:
		"plu":
			if o.plateau.is_empty() and not p.plateau.any(func(x):return x.h<x.mh):return "Aucun ennemi ni allié blessé."
		"fou","car","mur":
			if p.plateau.is_empty():return "Tu n’as aucune créature en jeu."
		"nue","cou","cyc","tmp","bou":
			if o.plateau.is_empty():return "L’adversaire n’a aucune créature en jeu."
	return ""

func payer(p:Joueur,c:Carte,forme:String,selection:Array) -> bool:
	var es=paiement(p,c,forme,selection)
	if es.is_empty():return false
	c.paiement.clear()
	for e in es:
		e.usee=true
		c.paiement[e.m.el]=c.paiement.get(e.m.el,0)+1
	if c.cle=="parchemin" and c.paiement.size()==1:
		c.cle+="_"+es[0].m.el
		c.m=Cartes.CARTES[c.cle]
	elif c.cle in Cartes.FORMES:
		c.cle+="_"+es[0].m.el
		c.m=Cartes.CARTES[c.cle]
		c.neuve()
	return true

func invoquer(i:int,c:Carte,forme:="",selection:Array=[]) -> bool:
	if c.m.type!="creature" or empechement(i,c)!="":return false
	var p=j[i]
	if not payer(p,c,forme,selection):return false
	p.main.erase(c)
	p.plateau.append(c)
	c.prete=c.a_mot("cha")
	if c.a_mot("dra"):piocher(i)
	return true

func renforcer(c:Carte,n:int):
	c.mh+=n
	soigner(c,n)

func gagner(i:int,n:int,permanent:=true):
	var p=j[i]
	if gagnant>=0 or p.pv<=0:return
	if not permanent:n=mini(n,p.maximum-p.pv)
	if n<=0:return
	p.pv+=n
	p.maximum=maxi(p.maximum,p.pv)
	noter({"t":"pv","i":i,"n":n})

func renvoyer(i:int,c:Carte):
	j[i].plateau.erase(c)
	noter({"t":"retour","i":i,"c":c})
	c.cle=c.origine
	c.m=Cartes.CARTES[c.cle]
	c.paiement.clear()
	c.neuve()
	recevoir(i,c)

func cible_valide(i:int,c:Carte,cible:Carte) -> bool:
	match c.m.cible:
		"mc":return cible in j[i].plateau
		"ec":return cible in j[1-i].plateau
		"ech":return cible==null or cible in j[1-i].plateau
	return cible==null

func lancer(i:int,c:Carte,cible:Carte=null,forme:="",selection:Array=[]) -> bool:
	if c.m.type!="sort" or empechement(i,c)!="" or not cible_valide(i,c,cible):return false
	var p=j[i]
	var o=j[1-i]
	var x=p.libres()-2
	if not payer(p,c,forme,selection):return false
	p.main.erase(c)
	p.defausse.append(c)
	match c.m.id:
		"pro","cri":chercher(i,c.m.id=="pro")
		"sag":
			piocher(i)
			piocher(i)
		"svf","sve","svt","sva":
			piocher(i)
			gagner(i,2)
		"fou":
			cible.a+=2
			cible.temporaire+=2
			noter({"t":"force","c":cible})
		"car":renforcer(cible,4)
		"sou","mur":
			for b in p.plateau:renforcer(b,2)
			if c.m.id=="sou":gagner(i,2)
		"bou":renvoyer(1-i,cible)
		"cyc":
			for b in o.plateau.duplicate():renvoyer(1-i,b)
		"mar","bdf","ven","ebo":
			var n=5 if c.m.id=="ebo" else 3
			if cible:blesser(cible,n)
			else:blesser_heros(1-i,n)
		"plu","nue","tmp","inc","tsu","sei","cou":
			var n={"plu":1,"nue":2,"tmp":4,"inc":6,"tsu":4,"sei":x,"cou":1}[c.m.id]
			for b in o.plateau:blesser(b,n)
			match c.m.id:
				"plu":
					for b in p.plateau:soigner(b,1)
				"inc":blesser_heros(1-i,4)
				"sei":blesser_heros(1-i,x)
				"tsu":
					for b in p.plateau:soigner(b,b.mh)
					gagner(i,4,false)
	nettoyer()
	return true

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
func peut_bloquer(c: Carte, a: Carte=null) -> bool:
	return c.h>0 and not c.bloque and (not a or not a.a_mot("vol") or c.a_mot("vol") or c.a_mot("por"))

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
	bs=bs.filter(func(b):return b in j[1-i].plateau and peut_bloquer(b,a))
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
			if a.a_mot("pie") and n>b.h:blesser_heros(1-i,n-b.h)
			blesser(b, n)
	for b in bs:
		var n := degats(b, a)
		if b.a_mot("vdv"): soins[b] = soins.get(b, 0) + mini(maxi(a.h, 0), n)
		blesser(a, n)
	for c in soins: soigner(c, soins[c])
	nettoyer()
