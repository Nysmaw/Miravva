extends "res://route3d/essai/sud.gd"

var FICHIER=preload("res://comptes/profil.gd").dossier+"histoire.cfg"
var cfg=ConfigFile.new()
var etape=""

func _ready():
	cfg.load(FICHIER)
	etape=cfg.get_value("ouverture","etape","suite_fort")
	fort=etape in ["clairiere","fort_sud"]
	super()
	if OS.has_feature("web"):
		ambiance=JavaScriptBridge.get_interface("paysageSonore")
		if ambiance:ambiance.pause(false)

func etape_mission(nom):
	if nom==etape:return
	# Relire les réglages et le livre avant de changer le point de reprise.
	cfg.load(FICHIER)
	cfg.set_value("ouverture","etape",nom)
	if cfg.save(FICHIER)!=OK:push_error("Sauvegarde de la route impossible")
	etape=nom

func menu():
	if get_tree().has_meta("passage"):
		super()
		return
	add_child(accueil)
	depart(2 if fort else 0)
	match etape:
		"fort_sud":placer(389.)
		"clairiere":placer(254.)
		"foret_sud":
			placer(246.)
			cmd.yaw=PI
			for a in [amie,corps3d]:a.rotation.y=0.
		_:placer(133.)
	cadrer()

func passage(direct):
	if en_transit:return
	etape_mission("foret_sud" if fort else "clairiere")
	super(direct)

func _process(dt):
	super(dt)
	if not actif:return
	var s=-amie.position.z
	if fort:
		if s>386.:etape_mission("fort_sud")
		elif s<378.:etape_mission("clairiere")
	elif s<131. or (amie.position.x< -6. and absf(s-sentier(amie.position.x))<4.):
		actif=false
		cmd.libre(false)
		etape_mission("fourche")
		get_tree().change_scene_to_file.call_deferred("res://route3d/voyage.tscn")

# Le sélecteur des trois départs appartient uniquement à la page d'essai.
func _input(_event):
	pass
