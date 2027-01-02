extends SceneTree
const UI=preload("res://histoire/interface.gd")

func _initialize():
	tester.call_deferred()

func tester():
	var ui=UI.new()
	ui.textes=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json"))
	root.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	for taille in [Vector2(390,844),Vector2(844,390),Vector2(320,568),Vector2(568,320),Vector2(1179,2556),Vector2(2556,1179)]:
		var u:=3. if taille.x>1000 else 1.
		var paysage:bool=taille.x>taille.y
		var zone:=Rect2(Vector2.ZERO,taille).grow_individual(-59*u,0,-59*u,-21*u) if paysage else Rect2(Vector2.ZERO,taille).grow_individual(0,-59*u,0,-34*u)
		var menus:=Rect2(zone.end.x-146*u,zone.position.y+26*u,146*u,46*u)
		ui.size=taille
		for mode in UI.OBJECTIFS+UI.INDICATIONS:
			ui.affiche(mode)
			ui.placer_indication(zone,u)
			var r=ui.message.get_rect().grow(10)
			assert(zone.encloses(r) and not menus.intersects(r),mode+str(r))
			if ui.bouton.visible:assert(not r.intersects(ui.bouton.get_rect()),mode+str(r))
			assert(ui.message.get_visible_line_count()==ui.message.get_line_count(),mode)
			if paysage:assert(ui.message.get_theme_font_size("font_size")>=36)
			if mode in UI.OBJECTIFS:
				var rond=Rect2(ui.centre_fleche,Vector2.ZERO).grow(ui.rayon_fleche)
				assert(zone.encloses(rond) and not menus.intersects(rond) and not r.intersects(rond))
				if paysage:assert(ui.rayon_fleche>=36)
				if mode=="binome":print(taille," texte ",r," flèche ",rond)
		if paysage:
			for mode in ["salle","decouverte","enveloppe"]:
				ui.affiche(mode)
				assert(not ui.message.get_rect().grow(10).intersects(ui.bouton.get_rect()),mode+str(taille)+str(ui.message.get_rect()))
	quit()
