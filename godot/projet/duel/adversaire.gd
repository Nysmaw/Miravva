extends RefCounted
# Les choix de l'adversaire. Repris de combat.js, le jeu web.

const Regles = preload("regles.gd")

static func force(c) -> int: return c.a + c.h
static func par_force(x, y) -> bool: return force(x) > force(y)

# [carte, "poser" ou "recycler"], ou [] s'il n'a pas d'énergie.
static func energie(r: Regles, i: int) -> Array:
	var p := r.j[i]; var es := p.main.filter(func(c): return c.m.type == "energie")
	if es.is_empty(): return []
	var assez := p.energies.size() >= 5 and p.main.all(func(c): return c.m.cout <= p.energies.size())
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
		match c.cle:
			"boule", "tourbillon":
				var k := o.plateau.filter(func(x): return x.h <= 3)
				k.sort_custom(par_force)
				if k.size(): return [c, k[0]]
				if o.pv <= 3: return [c, null]
			"pluie_feu":
				if o.plateau.size() >= 2 or o.plateau.any(func(x): return x.h <= 2): return [c, null]
			"pluie":
				if p.plateau.filter(func(x): return x.h < x.mh).size() >= 2 or o.plateau.any(func(x): return x.h <= 1): return [c, null]
	return []

# Il n'envoie pas une créature mourir pour rien, sauf s'il peut gagner ce tour.
static func attaquants(r: Regles, i: int) -> Array:
	var o := r.j[1 - i]; var prets := r.j[i].plateau.filter(r.peut_attaquer); var total := 0
	for c in prets: total += c.a
	return prets.filter(func(c): return o.pv <= total or not o.plateau.any(func(b):
		return r.peut_bloquer(b) and Regles.degats(b, c) >= c.h and Regles.degats(c, b) < b.h))

# Pour chaque attaquant, la liste de ses bloqueurs.
static func blocages(r: Regles, i: int, att: Array) -> Dictionary:
	var p := r.j[i]; var res := {}; var pris := []
	var ordre := att.duplicate(); ordre.sort_custom(par_force)
	var passe := 0; var reste := 0
	for a in att: res[a] = []; reste += a.a
	for a in ordre:
		reste -= a.a
		var mortel: bool = passe + a.a + reste >= p.pv
		var libres := p.plateau.filter(func(b): return r.peut_bloquer(b) and not b in pris)
		var survit := libres.filter(func(b): return Regles.degats(a, b) < b.h)
		var tue := survit.filter(func(b): return Regles.degats(b, a) >= a.h)
		var choix := (survit if survit.size() else libres) if mortel else tue
		if choix.is_empty(): passe += a.a; continue
		choix.sort_custom(func(x, y):
			var tx: bool = Regles.degats(x, a) >= a.h; var ty: bool = Regles.degats(y, a) >= a.h
			return tx if tx != ty else force(x) > force(y))
		res[a] = [choix[0]]; pris.append(choix[0])
	# Deux bloqueurs contre une grosse créature, si l'échange est bon.
	for a in ordre:
		if res[a].size() or force(a) < 6: continue
		var libres := p.plateau.filter(func(b): return r.peut_bloquer(b) and not b in pris)
		var mieux := []; var prix := 999
		for x in libres.size():
			for y in range(x + 1, libres.size()):
				var b1 = libres[x]; var b2 = libres[y]
				if Regles.degats(b1, a) + Regles.degats(b2, a) < a.h: continue
				var perte := 999
				for b in [b1, b2]:
					if Regles.degats(a, b) >= b.h: perte = mini(perte, force(b))
				if perte == 999: perte = 0
				if perte < force(a) and perte < prix: prix = perte; mieux = [b1, b2]
		if mieux.size(): res[a] = mieux; pris.append_array(mieux)
	return res
