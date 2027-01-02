extends SceneTree
# Profil temporaire vierge obligatoire.
const A=preload("res://duel/livre/aspect.gd")
func _initialize():run.call_deferred()

func run():
	if DisplayServer.get_name()=="headless":
		print("Ce contrôle requiert un affichage pour vérifier les boutons.")
		quit(2)
		return
	if OS.get_environment("TEST_ILES")=="" or not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/") or FileAccess.file_exists(A.PREFS):
		quit(2)
		return
	var menu=root.get_node("AccesLivre").options
	var ville=Node.new()
	root.add_child(ville)
	ville.add_to_group("masquage_ville")
	menu.exploration=true
	assert(not A.afficher_fps)
	for dimension in [Vector2i(844,390),Vector2i(390,844),Vector2i(667,375),Vector2i(320,568)]:
		root.size=dimension
		menu.disposer()
		menu.page="menu"
		menu.vue.visible=true
		menu.vue.queue_redraw()
		await RenderingServer.frame_post_draw
		assert(menu.boutons.has("fps") and menu.boutons.has("masquage"))
		assert(not menu.boutons.has("vitesse"))
		for k in menu.boutons:
			assert(menu.aire.encloses(menu.boutons[k]))
			for j in menu.boutons:
				if k!=j:assert(not menu.boutons[k].intersects(menu.boutons[j]))
		var e=InputEventScreenTouch.new()
		e.pressed=true
		e.position=menu.vue.to_global(menu.boutons.fps.get_center())
		menu._input(e)
		assert(A.afficher_fps)
		A.afficher_fps=false
		A.lire()
		assert(A.afficher_fps and A.masquage)
		menu.fermer()
		menu._process(0.)
		assert(menu.ips>=0 and menu.resolution>0)
		menu.agir("fps")
		assert(not A.afficher_fps)
		print("Compteur OK ",menu.aire.size)
	quit()
