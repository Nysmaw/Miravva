extends Node

func _ready():
	var libre="--duel" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		libre=JavaScriptBridge.eval("new URLSearchParams(location.search).has('duel')")
	var scene="res://duel/libre.tscn" if libre else "res://histoire/ouverture.tscn"
	get_tree().change_scene_to_file.call_deferred(scene)
