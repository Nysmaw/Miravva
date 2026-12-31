extends RefCounted

const AVANTAGE := {"eau":"feu","feu":"air","air":"terre","terre":"eau"}
const CARTES = preload("catalogue.gd").CARTES
const FORMES = ["pes","pel","mur","ele","esp","col","drg","tmp"]
const COMMUNES = {"pes":2,"pel":3,"mur":2,"ele":2,"esp":2,"col":1,"drg":1,"tmp":1,
	"prospecteur":1,"parchemin":1,"cristal":1}

static func deck(el:String) -> Dictionary:
	var d=COMMUNES.duplicate()
	d["energie_"+el]=18
	for k in CARTES:
		var c=CARTES[k]
		if c.type=="sort" and c.el==el and not c.id in ["tmp","sag"]:d[k]=1
	return d

static func texte(cle:String) -> String:
	var m=CARTES[cle]
	if m.type=="energie":return "Pose une énergie par tour. Elle paie tes cartes et revient à chaque tour."
	return m.texte
