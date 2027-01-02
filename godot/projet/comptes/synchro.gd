extends Node
const P=preload("profil.gd")
var api=preload("service.gd").new()
var distant={}
var mail=""
var chemin=""
var etat=""
var occupe=false
var actif=false
var delai=0.

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(api)

func _process(dt):
	if not actif or occupe or api.id=="" or etat=="conflit":return
	delai-=dt
	if delai<=0:
		delai=5.
		sauver()

func lire():
	occupe=true
	distant=await api.partie({})
	occupe=false
	if not distant.has("revision") or (distant.revision!=0 and not P.valide(distant.get("partie"))):
		return "erreur"
	chemin=P.repertoire(api.id)
	if chemin=="":
		if distant.revision==0:return "nouveau"
		return restaurer()
	var local=P.contenu(chemin)
	var meta=P.etat(chemin)
	if not P.valide(local) or meta.is_empty():return "erreur"
	if distant.revision==meta.revision:return "pret"
	if distant.revision==0:return "conflit"
	if meta.empreinte==JSON.stringify(local).sha256_text() or JSON.stringify(local)==JSON.stringify(distant.partie):
		return restaurer()
	return "conflit"

func restaurer():
	chemin=P.installer(api.id,distant.partie,int(distant.revision))
	return "pret" if chemin!="" else "erreur"

func sauver(force=false):
	if occupe or api.id=="" or chemin=="" or P.repertoire(api.id)!=chemin:return false
	var data=P.contenu(chemin)
	var meta=P.etat(chemin)
	if not P.valide(data) or meta.is_empty():
		etat="erreur"
		return false
	if not force and meta.empreinte==JSON.stringify(data).sha256_text() and meta.revision>0:
		etat="pret"
		return true
	var rev=int(distant.revision if force else meta.revision)
	occupe=true
	var retour=await api.partie({"attendu":rev,"copie":data})
	occupe=false
	if retour.get("conflit",false):
		etat="conflit"
		return false
	if retour.get("revision")!=rev+1 or not P.noter(chemin,rev+1,data):
		etat="erreur"
		delai=30.
		return false
	etat="pret"
	return true
