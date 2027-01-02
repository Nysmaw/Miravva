extends SceneTree

func _initialize():
	tester.call_deferred()

func tester():
	var ui=load("res://histoire/interface.gd").new()
	ui.textes=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json"))
	root.add_child(ui)
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for taille in [Vector2(320,568),Vector2(390,844),Vector2(844,390),Vector2(568,240)]:
		ui.size=taille
		ui.affiche("saisie")
		var champ=ui.champ.get_rect()
		assert(champ.size.x==minf(taille.x-32,448) and champ.size.y>=64)
		assert(not champ.intersects(ui.message.get_rect()))
		assert(not champ.intersects(ui.bouton.get_rect()))
		assert(Rect2(Vector2.ZERO,taille).encloses(ui.bouton.get_rect()))
		print(taille," ",champ)
	quit()
