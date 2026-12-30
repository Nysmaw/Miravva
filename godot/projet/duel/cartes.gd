extends RefCounted
# Les cartes du petit duel. Mêmes valeurs et mêmes textes que cartes.js, le jeu web.

const AVANTAGE := {"eau": "feu", "feu": "air", "air": "terre", "terre": "eau"}

const MOTS := {
	"vdv": ["Lien de vie", "Après les dégâts, si elle survit, elle regagne autant de PV qu’elle a infligé de dégâts, sans dépasser son maximum."],
	"cha": ["Charge", "Peut attaquer le tour où elle arrive."],
	"def": ["Défenseur", "Ne peut pas attaquer."],
	"por": ["Portée", "Peut bloquer les créatures qui volent."],
	"dra": ["Pioche 1", "Pioche 1 carte à l’invocation."],
}

# cible : "" = sans cible, "ech" = une créature ou le héros adverse.
const CARTES := {
	"prospecteur": {"type":"sort", "nom":"Prospecteur", "el":"eau", "cout":1, "cible":"",
		"court":"Pioche une énergie", "texte":"Pioche une énergie de ton deck."},
	"cristal": {"type":"sort", "nom":"Cristal d'appel", "el":"eau", "cout":1, "cible":"",
		"court":"Pioche une créature de coût 1 ou 2", "texte":"Pioche une créature de coût 1 ou 2 de ton deck."},
	"parchemin": {"type":"sort", "nom":"Parchemin", "el":"eau", "cout":2, "cible":"",
		"court":"Pioche 2 cartes", "texte":"Pioche 2 cartes."},
	"energie_eau": {"type": "energie", "nom": "Énergie eau", "el": "eau", "cout": 0},
	"pel_eau": {"type": "creature", "nom": "Petit élémentaire d’eau", "el": "eau", "cout": 1, "a": 1, "h": 3, "mots": []},
	"pes_eau": {"type": "creature", "nom": "Petit esprit de l’eau", "el": "eau", "cout": 1, "a": 1, "h": 2, "mots": ["dra"]},
	"mur_eau": {"type": "creature", "nom": "Mur d’eau", "el": "eau", "cout": 2, "a": 1, "h": 5, "mots": ["def", "por"]},
	"ele_eau": {"type": "creature", "nom": "Élémentaire d’eau", "el": "eau", "cout": 3, "a": 3, "h": 3, "mots": ["vdv"]},
	"esp_eau": {"type": "creature", "nom": "Esprit de l’eau", "el": "eau", "cout": 3, "a": 3, "h": 3, "mots": ["dra"]},
	"pluie": {"type": "sort", "nom": "Pluie", "el": "eau", "cout": 2, "cible": "", "court": "1 dégât aux ennemis, soigne 1 PV aux alliés",
		"texte": "1 dégât à toutes les créatures adverses et soigne 1 PV à toutes tes créatures."},
	"tourbillon": {"type": "sort", "nom": "Tourbillon", "el": "eau", "cout": 3, "cible": "ech", "court": "3 dégâts à une cible",
		"texte": "3 dégâts à une créature ou au héros adverse."},
	"energie_feu": {"type": "energie", "nom": "Énergie feu", "el": "feu", "cout": 0},
	"pel_feu": {"type": "creature", "nom": "Petit élémentaire de feu", "el": "feu", "cout": 1, "a": 2, "h": 1, "mots": []},
	"pes_feu": {"type": "creature", "nom": "Petit esprit du feu", "el": "feu", "cout": 1, "a": 1, "h": 1, "mots": ["dra"]},
	"mur_feu": {"type": "creature", "nom": "Mur de feu", "el": "feu", "cout": 2, "a": 1, "h": 5, "mots": ["def", "por"]},
	"ele_feu": {"type": "creature", "nom": "Élémentaire de feu", "el": "feu", "cout": 3, "a": 3, "h": 3, "mots": ["cha"]},
	"esp_feu": {"type": "creature", "nom": "Esprit du feu", "el": "feu", "cout": 3, "a": 3, "h": 3, "mots": ["dra"]},
	"boule": {"type": "sort", "nom": "Boule de feu", "el": "feu", "cout": 2, "cible": "ech", "court": "3 dégâts à une cible",
		"texte": "3 dégâts à une créature ou au héros adverse."},
	"pluie_feu": {"type": "sort", "nom": "Pluie de feu", "el": "feu", "cout": 3, "cible": "", "court": "2 dégâts aux ennemis",
		"texte": "2 dégâts à toutes les créatures adverses."},
}

const DECKS := {
	"eau": {"energie_eau": 13, "pel_eau": 3, "pes_eau": 3, "mur_eau": 2, "ele_eau": 3, "esp_eau": 2, "pluie": 2, "tourbillon": 2},
	"feu": {"energie_feu": 12, "pel_feu": 3, "pes_feu": 1, "mur_feu": 1, "ele_feu": 4, "esp_feu": 3, "boule": 4, "pluie_feu": 2},
}

static func texte(cle: String) -> String:
	var m: Dictionary = CARTES[cle]
	match m.type:
		"energie": return "Pose une énergie par tour. Elle paie tes cartes et revient à chaque tour."
		"sort": return m.texte
	var t := PackedStringArray()
	for k in m.mots: t.append(MOTS[k][0] + " : " + MOTS[k][1] if k != "dra" else MOTS[k][1])
	return "\n".join(t)
