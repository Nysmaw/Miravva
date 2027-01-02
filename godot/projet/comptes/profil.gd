extends RefCounted

# Le profil invité conserve les chemins de la v67. Chaque restauration utilise
# un dossier neuf, activé seulement après écriture de tous les fichiers.
static var dossier := "user://"
const FICHIERS=["histoire.cfg","livre.json","decks_libres.json","preferences.cfg"]

static func id_valide(id:String) -> bool:
	return RegEx.create_from_string("^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$").search(id)!=null

static func ecrire(path:String,texte:String) -> bool:
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(texte)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(path+".tmp",path)==OK

static func lire(path:String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

static func repertoire(id:String) -> String:
	if not id_valide(id):return ""
	var base="user://comptes/"+id+"/"
	var lot=lire(base+"actif")
	if lot.length()!=32 or not lot.is_valid_hex_number():return ""
	return base+lot+"/"

static func contenu(path:String) -> Dictionary:
	var data={}
	for nom in FICHIERS:
		if FileAccess.file_exists(path+nom):
			var texte=lire(path+nom)
			if texte.is_empty():return {}
			data[nom]=texte
	return {"format":1,"fichiers":data}

static func valide(data) -> bool:
	if not data is Dictionary or data.get("format")!=1 or not data.get("fichiers") is Dictionary:return false
	if JSON.stringify(data).to_utf8_buffer().size()>131072:return false
	for nom in data.fichiers:
		var s=data.fichiers[nom]
		if not nom in FICHIERS or not s is String or s.is_empty():return false
		if nom.ends_with(".json"):
			var j=JSON.parse_string(s)
			if not j is Dictionary or not j.get("decks") is Array:return false
		else:
			# ConfigFile ne doit jamais recevoir une ressource ou un objet distant.
			for ligne in s.split("\n"):
				var l=ligne.strip_edges()
				if l.is_empty():continue
				if l in ["[options]","[ouverture]","[excursion]","[retour]"]:continue
				var cle=l.get_slice("=",0)
				if not cle.is_valid_identifier() or not "=" in l:return false
				var v=JSON.parse_string(l.substr(cle.length()+1))
				if cle in ["etape","prenom","binome","porte","dos"]:
					if not v is String or v.length()>100:return false
				elif not v is bool:return false
			if ConfigFile.new().parse(s)!=OK:return false
	return true

static func etat(path:String) -> Dictionary:
	var m=JSON.parse_string(lire(path+"revision.json"))
	if not m is Dictionary or not m.has("revision") or not m.has("empreinte"):return {}
	return m

static func noter(path:String,revision:int,data:Dictionary) -> bool:
	return ecrire(path+"revision.json",JSON.stringify({"revision":revision,"empreinte":JSON.stringify(data).sha256_text()}))

static func installer(id:String,data:Dictionary,revision:int) -> String:
	if not id_valide(id) or not valide(data):return ""
	var base="user://comptes/"+id+"/"
	var lot=Crypto.new().generate_random_bytes(16).hex_encode()
	var path=base+lot+"/"
	if DirAccess.make_dir_recursive_absolute(path)!=OK:return ""
	for nom in data.fichiers:
		if not ecrire(path+nom,data.fichiers[nom]):return ""
	if not noter(path,revision,data) or not ecrire(base+"actif",lot):return ""
	return path

static func effacer(id:String):
	if not id_valide(id):return
	var base="user://comptes/"+id+"/"
	if DirAccess.dir_exists_absolute(base):
		for lot in DirAccess.get_directories_at(base):
			if lot.length()!=32 or not lot.is_valid_hex_number():continue
			for nom in DirAccess.get_files_at(base+lot):
				DirAccess.remove_absolute(base+lot+"/"+nom)
			DirAccess.remove_absolute(base+lot)
		DirAccess.remove_absolute(base+"actif")
		DirAccess.remove_absolute(base)
	if lire("user://dernier_compte")==id:DirAccess.remove_absolute("user://dernier_compte")
