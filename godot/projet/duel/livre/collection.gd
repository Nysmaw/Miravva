extends RefCounted

const C=preload("../cartes.gd")
const CHAPITRE=["mur","parchemin","prospecteur","cristal","pel","pluie","pes","sve","ele","tourbillon","esp","sou","col","tmp"]
const SEUIL=24
const MAX_DECKS=3
const MAX_CARTES=40
var essai:bool
var fichier:String
var cartes={}
var decks=[]
var erreur=false

func _init(libre=false,dossier="user://"):
	if dossier=="user://":dossier=preload("res://comptes/profil.gd").dossier
	essai=libre
	fichier=dossier+("decks_libres.json" if essai else "livre.json")
	var donnees={}
	if FileAccess.file_exists(fichier):
		var json=JSON.new()
		if json.parse(FileAccess.get_file_as_string(fichier))==OK and json.data is Dictionary:
			donnees=json.data
	if not essai and donnees.get("cartes") is Dictionary:
		for k in donnees.cartes:
			if k in CHAPITRE and typeof(donnees.cartes[k]) in [TYPE_FLOAT,TYPE_INT] and donnees.cartes[k]==2:cartes[k]=2
	if donnees.get("decks") is Array:
		for d in donnees.decks:
			if decks.size()==MAX_DECKS:break
			if not d is Dictionary or not d.get("nom") is String or not d.get("cartes") is Dictionary:continue
			if not d.get("element") is String or not d.element in elements_permis():continue
			var propre={"nom":d.nom.strip_edges().left(20),"element":d.element,"cartes":{}}
			if propre.nom.is_empty():continue
			var valide=true
			for k in d.cartes:
				var n=d.cartes[k]
				if not (n is float or n is int) or n!=int(n) or n<1 or n>limite(k,d.element):
					valide=false
					break
				propre.cartes[k]=int(n)
			if valide and total(propre)<=MAX_CARTES:decks.append(propre)

func sauver():
	var donnees={"decks":decks}
	if not essai:donnees.cartes=cartes
	var tmp=fichier+".tmp"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	erreur=true
	if f==null:return
	f.store_string(JSON.stringify(donnees))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if ok:erreur=DirAccess.rename_absolute(tmp,fichier)!=OK

# Lire les récompenses confirmées, jamais les cartes d'une main de leçon.
func reprendre(cfg:ConfigFile):
	if essai or not cfg.has_section("ouverture"):return
	var avant=cartes.duplicate()
	var etape=cfg.get_value("ouverture","etape","")
	if etape=="parchemin" and not cfg.get_value("ouverture","mur_appris",false):
		if cartes.size() or decks.size():
			cartes.clear()
			decks.clear()
			sauver()
		return
	var victoire=cfg.get_value("ouverture","elementaire_gagne",false)==true or etape in ["rapport","rapport_1","rapport_2","rapport_3","fin","termine"]
	var parchemin=victoire or cfg.get_value("ouverture","parchemin_eaux",false)==true or cfg.get_value("ouverture","carte_avva",false)==true
	if parchemin or cfg.get_value("ouverture","mur_appris",false)==true:cartes.mur=2
	if parchemin:cartes.parchemin=2
	if victoire:
		for k in ["prospecteur","cristal","pel"]:cartes[k]=2
	if cfg.get_value("ouverture","pluie_apprise",false)==true:cartes.pluie=2
	if cfg.get_value("ouverture","petit_esprit_gagne",false)==true:cartes.pes=2
	if cfg.get_value("ouverture","eaux_claires",false)==true:cartes.sve=2
	if avant!=cartes:sauver()

func ouvert():
	return essai or cartes.values().reduce(func(a,b):return a+b,0)>=SEUIL

func elements_permis():
	return C.ORDRE+C.PAIRES.keys() if essai else ["eau"]

static func de_base(k):
	if not k in C.CARTES:return false
	var m=C.CARTES[k]
	return m.el=="" or m.type=="energie" or (m.type=="sort" and not m.id in ["sag","tmp"])

func limite(k,el):
	if not el in elements_permis() or not de_base(k):return 0
	var m=C.CARTES[k]
	if m.el!="" and m.el!=el and not m.el in C.elements(el):return 0
	if m.type=="energie":return MAX_CARTES
	return (1 if k=="drg" else 2) if essai else cartes.get(k,0)

func liste():
	if not essai:return CHAPITRE+["energie_eau"]
	return C.CARTES.keys().filter(de_base)

static func total(d):
	return d.cartes.values().reduce(func(a,b):return a+b,0)

static func energies(d):
	var n=0
	for k in d.cartes:
		if k.begins_with("energie_"):n+=d.cartes[k]
	return n

func jouable(d):
	if not ouvert() or not d.element in elements_permis() or total(d)!=MAX_CARTES:return false
	for k in d.cartes:
		if d.cartes[k]<1 or d.cartes[k]>limite(k,d.element):return false
	return true

func creer(el):
	if not ouvert() or decks.size()>=MAX_DECKS or not el in elements_permis():return -1
	var nom="Deck "+el.capitalize()
	var n=1
	while decks.any(func(d):return d.nom==nom):
		n+=1
		nom="Deck "+el.capitalize()+" "+str(n)
	decks.append({"nom":nom,"element":el,"cartes":{}})
	sauver()
	return decks.size()-1

func copier(i):
	if decks.size()>=MAX_DECKS:return
	var d=decks[i].duplicate(true)
	d.nom=d.nom.left(12)+" · copie"
	decks.append(d)
	sauver()

func renommer(i,nom):
	nom=nom.strip_edges().left(20)
	if not nom.is_empty():
		decks[i].nom=nom
		sauver()

func effacer(i):
	decks.remove_at(i)
	sauver()

func changer(i,k,sens):
	var d=decks[i]
	if not sens in [-1,1] or (sens>0 and total(d)>=MAX_CARTES):return false
	var n=d.cartes.get(k,0)+sens
	if n<0 or n>limite(k,d.element):return false
	if n:d.cartes[k]=n
	else:d.cartes.erase(k)
	sauver()
	return true

func completer(i):
	var d=decks[i]
	var es=C.elements(d.element)
	var choix=[]
	for k in liste():
		if limite(k,d.element) and C.CARTES[k].type!="energie":choix.append(k)
	# Préserver les choix manuels, viser 16 énergies et varier les coûts.
	while total(d)<MAX_CARTES:
		if energies(d)>=16:
			var avant=total(d)
			for k in choix:
				if total(d)==MAX_CARTES:break
				if d.cartes.get(k,0)<limite(k,d.element):d.cartes[k]=d.cartes.get(k,0)+1
			if total(d)>avant:continue
		var cle="energie_"+es[0]
		if es.size()==2 and d.cartes.get(cle,0)>d.cartes.get("energie_"+es[1],0):cle="energie_"+es[1]
		d.cartes[cle]=d.cartes.get(cle,0)+1
	sauver()
