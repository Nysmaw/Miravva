extends Node

func _ready():
	var libre="--duel" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		libre=JavaScriptBridge.eval("new URLSearchParams(location.search).has('duel')")
	var scene="res://duel/libre.tscn" if libre else "res://histoire/ouverture.tscn"
	if not libre:
		var cfg=ConfigFile.new()
		if not FileAccess.file_exists("user://histoire.cfg"):
			for k in {"etape":"passage","prenom":"Pierre","binome":"Lou","mur_appris":true,"parchemin_eaux":true}:
				cfg.set_value("ouverture",k,{"etape":"passage","prenom":"Pierre","binome":"Lou","mur_appris":true,"parchemin_eaux":true}[k])
			cfg.save("user://histoire.cfg")
		if cfg.load("user://histoire.cfg")==OK:
			match cfg.get_value("ouverture","etape",""):
				"route_fort","fourche","hameau","duel_esprit","gain_esprit":scene="res://route3d/voyage.tscn"
				"suite_fort","foret_sud","clairiere","fort_sud":scene="res://route3d/voyage.tscn"
	get_tree().change_scene_to_file.call_deferred(scene)
