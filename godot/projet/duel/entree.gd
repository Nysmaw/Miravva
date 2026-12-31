extends Node

func _ready():
	var libre="--duel" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		libre=JavaScriptBridge.eval("new URLSearchParams(location.search).has('duel')")
	var scene="res://duel/libre.tscn" if libre else "res://histoire/ouverture.tscn"
	if not libre:
		var cfg=ConfigFile.new()
		if cfg.load("user://histoire.cfg")==OK and cfg.get_value("ouverture","etape","") in ["route_fort","fourche","hameau","duel_esprit","gain_esprit","suite_fort"]:
			scene="res://route3d/voyage.tscn"
	get_tree().change_scene_to_file.call_deferred(scene)
