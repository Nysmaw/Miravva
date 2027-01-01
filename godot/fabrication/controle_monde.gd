extends SceneTree
# Script externe au projet. La référence et le paquet sont lus par deux
# processus distincts pour ne partager ni res://, ni cache de ressources.
func _initialize():
	verifier.call_deferred()

func verifier():
	var args=OS.get_cmdline_user_args()
	var ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	var positions={}
	# Inclure les bâtiments générés dans _ready (Rues, Riche...) ainsi que
	# les bâtiments hérités. Ignorer les noms automatiques instables.
	for n in ville.find_children("*","Node3D",true,false):
		var chemin=str(ville.get_path_to(n))
		if "@" in chemin or chemin.begins_with("Socle/"):continue
		positions[chemin]=n.global_transform
	var erreurs=0
	if args[0]=="source":
		var sortie=FileAccess.open(args[1],FileAccess.WRITE)
		sortie.store_var(positions)
		sortie.close()
	else:
		var reference=FileAccess.open(args[1],FileAccess.READ).get_var()
		for chemin in reference:
			if positions.get(chemin)!=reference[chemin]:
				printerr(chemin," attendu ",reference[chemin]," obtenu ",positions.get(chemin))
				erreurs+=1
		for chemin in positions:
			if not reference.has(chemin):
				printerr("Nœud inattendu ",chemin)
				erreurs+=1
	var m=ville.get_node("Masquage")
	var villa=ville.get_node("Luxe/Villa").global_position
	print(args[0]," — ",positions.size()," transformations, Villa ",villa,", masquage ",m.actif,", table ",m.table.size())
	if not m.actif or m.table.is_empty() or erreurs:
		printerr("Publication refusée. Écarts de placement : ",erreurs)
		quit(1)
		return
	print("CONTROLE_MONDE_OK")
	quit()
