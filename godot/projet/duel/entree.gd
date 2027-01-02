extends Node
@export var afficher_comptes=false

func _ready():
	var libre="--duel" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		libre=JavaScriptBridge.eval("new URLSearchParams(location.search).has('duel')")
	if libre or not afficher_comptes:lancer(libre)
	else:add_child(preload("res://comptes/accueil.gd").new())

func lancer(libre):
	var scene="res://duel/libre.tscn" if libre else "res://histoire/ouverture.tscn"
	if not libre:
		var cfg=ConfigFile.new()
		if cfg.load(preload("res://comptes/profil.gd").dossier+"histoire.cfg")==OK:
			if cfg.has_section_key("excursion","porte"):scene="res://route3d/voyage.tscn"
			if cfg.get_value("ouverture","etape","") in preload("res://route3d/detour.gd").ETAPES:
				scene="res://route3d/voyage.tscn"
	get_tree().change_scene_to_file.call_deferred(scene)
