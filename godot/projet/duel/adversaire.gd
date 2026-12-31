extends RefCounted
# Les choix de l'adversaire. Repris de combat.js, le jeu web.

const Regles = preload("regles.gd")

static func force(c) -> int: return c.a + c.h
static func par_force(x, y) -> bool: return force(x) > force(y)

# [carte, "poser" ou "recycler"], ou [] s'il n'a pas d'énergie.
static func energie(r: Regles, i: int) -> Array:
	var p := r.j[i]; var es := p.main.filter(func(c): return c.m.type == "energie")
	if es.is_empty() or p.energie_posee: return []
	es.sort_custom(func(a,b):return p.energies.filter(func(e):return e.m.el==a.m.el).size()<p.energies.filter(func(e):return e.m.el==b.m.el).size())
	var assez := p.energies.size() >= 8 and p.main.all(func(c): return c.m.cout <= p.energies.size())
	return [es[0], "recycler" if assez else "poser"]

static func creature(r: Regles, i: int):
	var choix = null
	for c in r.j[i].main:
		if c.m.type == "creature" and r.empechement(i, c) == "" and (choix == null or c.m.cout > choix.m.cout): choix = c
	return choix

# [sort, cible], ou [] s'il n'y a rien d'utile à lancer.
static func sort(r: Regles, i: int) -> Array:
	var p := r.j[i]; var o := r.j[1 - i]
	for c in p.main:
		if c.m.type != "sort" or r.empechement(i, c) != "": continue
		var ennemis=o.plateau.duplicate()
		ennemis.sort_custom(par_force)
		if c.m.id=="gel" and ennemis.all(func(b):return b.gel):continue
		if c.m.id=="bro" and p.plateau.filter(func(b):return not b.bouclier and b.h<=2).size()>ennemis.filter(func(b):return not b.bouclier and b.h<=2).size():continue
		if c.m.id!="bou":ennemis.sort_custom(func(a,b):return not a.bouclier and b.bouclier)
		match c.m.cible:
			"mc":
				var allies=p.plateau.duplicate()
				if c.m.id=="fou":
					allies=allies.filter(r.peut_attaquer)
					if allies.is_empty():continue
				allies.sort_custom(par_force)
				return [c,allies[0]]
			"ec":return [c,ennemis[0]]
			"ech":
				var n=5 if c.m.id=="ebo" else 3
				if o.pv<=n:return [c,null]
				for b in ennemis:
					if not b.bouclier and b.h<=n:return [c,b]
				return [c,null]
		if c.m.id=="tsu" and ennemis.is_empty() and p.pv==p.maximum and p.plateau.all(func(b):return b.h==b.mh):continue
		return [c,null]
	return []

# Il n'envoie pas une créature mourir pour rien, sauf s'il peut gagner ce tour.
static func attaquants(r: Regles, i: int) -> Array:
	var o := r.j[1 - i]; var prets := r.j[i].plateau.filter(r.peut_attaquer); var total := 0
	for c in prets: total += c.a
	return prets.filter(func(c): return o.pv <= total or not o.plateau.any(func(b):
		return r.peut_bloquer(b,c) and mort(b,c) and not mort(c,b)))

# Pour chaque attaquant, la liste de ses bloqueurs.
static func blocages(r: Regles, i: int, att: Array) -> Dictionary:
	var p := r.j[i]; var res := {}; var pris := []
	var ordre := att.duplicate(); ordre.sort_custom(par_force)
	var passe := 0; var reste := 0
	for a in att: res[a] = []; reste += a.a
	for a in ordre:
		reste -= a.a
		var mortel: bool = passe + a.a + reste >= p.pv
		var libres := p.plateau.filter(func(b): return r.peut_bloquer(b,a) and not b in pris)
		var survit := libres.filter(func(b): return not mort(a,b))
		var tue := survit.filter(func(b): return mort(b,a))
		var choix := (survit if survit.size() else libres) if mortel else tue
		if choix.is_empty(): passe += a.a; continue
		choix.sort_custom(func(x, y):
			var tx: bool = Regles.degats(x, a) >= a.h; var ty: bool = Regles.degats(y, a) >= a.h
			return tx if tx != ty else force(x) > force(y))
		res[a] = [choix[0]]; pris.append(choix[0])
	# Deux bloqueurs contre une grosse créature, si l'échange est bon.
	for a in ordre:
		if res[a].size() or force(a) < 6 or a.bouclier or a.initiative or a.a_mot("ini"): continue
		var libres := p.plateau.filter(func(b): return r.peut_bloquer(b,a) and not b in pris)
		var mieux := []; var prix := 999
		for x in libres.size():
			for y in range(x + 1, libres.size()):
				var b1 = libres[x]; var b2 = libres[y]
				if Regles.degats(b1, a) + Regles.degats(b2, a) < a.h: continue
				var perte := 999
				for b in [b1, b2]:
					if mort(a,b): perte = mini(perte, force(b))
				if perte == 999: perte = 0
				if perte < force(a) and perte < prix: prix = perte; mieux = [b1, b2]
		if mieux.size(): res[a] = mieux; pris.append_array(mieux)
	return res


static func mort(a,b)->bool:
	return not b.bouclier and (a.a_mot("tox") or Regles.degats(a,b)>=b.h)
