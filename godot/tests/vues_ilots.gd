extends SceneTree
# Même séquence et même horloge pour les deux versions (--fixed-fps 60).
const Plan = preload("res://ville/plan.gd")
func _initialize(): run.call_deferred()

func run():
	var dossier := OS.get_environment("VUES_ILOTS")
	if dossier.is_empty():
		push_error("Définir VUES_ILOTS (dossier absolu)")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(dossier)
	var ville = load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s = ville.get_node("Socle")
	var m = ville.get_node("Masquage")
	s.cam.make_current()
	s.cmd.visible = true
	s.get_node("Ecran").visible = false
	physics_interpolation = false
	await physics_frame
	await physics_frame
	paused = true
	var points = [Vector3(-3,0,6), Vector3(-43,0,11), Vector3(-43,0,-18),
		Vector3(43,0,23), Vector3(-20,0,42), Vector3(7,0,47), Vector3(-2,0,78),
		Vector3(44,0,-3), Vector3(-39,0,-58), Vector3(19,0,-62)]
	for a in Plan.PONTS:
		points.append(Vector3((a[0]+a[2])/2.,0,(a[1]+a[3])/2.))
	var mur = ville.get_node("Muraille")
	for ligne in mur.traces:
		points.append(ligne[ligne.size()/2] + Vector3.UP*7.6)
	var reference := OS.get_environment("REFERENCE_ILOTS")
	var fichier = FileAccess.open(dossier+"/stats.csv",FileAccess.WRITE)
	fichier.store_line("point,angle,hauteur,triangles,appels,us")
	for i in points.size():
		var h = points[i]
		s.heros.position = h
		s.heros.reset_physics_interpolation()
		var tours = 12 if h.y>2 else 6
		for k in tours:
			s.cmd.yaw = TAU*k/tours
			s.cible = Vector3.ZERO
			s.bras = 1.
			s.passage.actif = -1
			s._process(.05)
			s.cam.reset_physics_interpolation()
			s.passage.actualiser(h)
			m._process(.016)
			await RenderingServer.frame_post_draw
			var debut = Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			var duree = Time.get_ticks_usec()-debut
			var img = root.get_texture().get_image()
			var nom = "/%02d_%02d.png"%[i,k]
			if img.save_png(dossier+nom) != OK:
				quit(1)
				return
			fichier.store_line("%d,%d,%.1f,%d,%d,%d"%[i,k,h.y,root.get_render_info(0,1),root.get_render_info(0,2),duree])
			if h.y>2 and not reference.is_empty():
				var original := Image.load_from_file(reference+nom)
				if original==null or original.get_data()!=img.get_data():
					push_error("Écart sur le rempart à %d / %d"%[i,k])
					quit(1)
					return
		print(i," ",h)
	quit()
