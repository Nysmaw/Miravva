extends SceneTree
const P=preload("res://comptes/profil.gd")
const ID="aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"
class Faux:
	extends "res://comptes/service.gd"
	var distant={"revision":0}
	var panne=false
	func partie(args:Dictionary):
		if panne:return {}
		if args.is_empty():return distant.duplicate(true)
		if args.attendu!=distant.revision:return {"conflit":true}
		distant={"revision":args.attendu+1,"partie":args.copie}
		return {"revision":distant.revision}

func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	test.call_deferred()

func test():
	var s=preload("res://comptes/synchro.gd").new()
	s.api.free()
	s.api=Faux.new()
	s.api.id=ID
	root.add_child(s)
	var c=ConfigFile.new()
	c.set_value("ouverture","etape","promenade")
	c.set_value("ouverture","prenom","Léa")
	c.set_value("ouverture","mur_appris",true)
	c.set_value("excursion","porte","est")
	assert(c.save("user://histoire.cfg")==OK)
	preload("res://duel/livre/collection.gd").new().reprendre(c)
	var invite=P.contenu("user://")
	assert(P.valide(invite))
	assert(not P.valide({"format":1,"fichiers":{"../invalide":"x"}}))
	assert(P.installer("../",invite,0)=="")
	assert(await s.lire()=="nouveau")
	s.chemin=P.installer(ID,invite,0)
	assert(await s.sauver())
	assert(s.api.distant.revision==1)
	assert(await s.sauver())
	assert(s.api.distant.revision==1)
	s.api.panne=true
	c.set_value("ouverture","prenom","Zoé")
	assert(c.save(s.chemin+"histoire.cfg")==OK)
	assert(not await s.sauver())
	s.api.panne=false
	assert(await s.sauver())
	assert(s.api.distant.revision==2)
	var avant=s.chemin
	s.api.distant={"revision":3,"partie":invite}
	assert(await s.lire()=="pret")
	assert(avant!=s.chemin)
	assert(P.contenu(s.chemin)==invite)
	assert(c.save(s.chemin+"histoire.cfg")==OK)
	s.api.distant.revision=4
	assert(not await s.sauver())
	assert(await s.lire()=="conflit")
	assert(s.api.distant.partie==invite)
	assert(await s.sauver(true))
	assert(s.api.distant.revision==5)
	assert(P.contenu("user://")==invite)
	P.effacer(ID)
	assert(P.repertoire(ID)=="")
	assert(P.contenu("user://")==invite)
	print("OK invité, copie, hors ligne, reprise, conflit, suppression locale")
	quit()
