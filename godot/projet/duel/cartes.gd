extends RefCounted

const AVANTAGE := {"eau":"feu","feu":"air","air":"terre","terre":"eau"}
const CARTES = preload("catalogue.gd").CARTES
const FORMES = ["pes","pel","mur","ele","esp","col","drg","tmp"]
const COMMUNES = {"pes":2,"pel":3,"mur":2,"ele":2,"esp":2,"col":1,"drg":1,"tmp":1,
	"prospecteur":1,"parchemin":1,"cristal":1}

const PAIRES = preload("catalogue.gd").PAIRES
const ORDRE = ["feu","eau","terre","air"]

static func elements(el:String) -> Array:
	return PAIRES.get(el,[el])

static func fusion(a:String,b:String) -> String:
	for t in PAIRES:
		if a!=b and a in PAIRES[t] and b in PAIRES[t]:return t
	return ""

static func deck(el:String) -> Dictionary:
	var d=COMMUNES.duplicate()
	if el in PAIRES:
		# 14 neutres, trois sorts de chaque école, deux sorts de fusion.
		d.pes=1
		d.pel=2
		d.esp=1
		for e in PAIRES[el]:
			d["energie_"+e]=9
			for k in {"eau":["pluie","tourbillon","sve"],"air":["ven","bou","sva"],"feu":["fou","boule","svf"],"terre":["car","sei","ebo"]}[e]:
				d[k]=1
		for k in CARTES:
			if CARTES[k].el==el and CARTES[k].id in ["gel","bro","eru","ecl","ren","tem"]:d[k]=2
		return d
	d["energie_"+el]=18
	for k in CARTES:
		var c=CARTES[k]
		if c.type=="sort" and c.el==el and not c.id in ["tmp","sag"]:d[k]=1
	return d

static func texte(cle:String) -> String:
	var m=CARTES[cle]
	if m.type=="energie":return "Une fois par tour, pose une énergie pour payer tes cartes ou recycle-la pour piocher une carte."
	return m.texte
