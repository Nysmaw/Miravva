extends SceneTree
# Depuis godot/projet, avec un affichage réel :
# godot --resolution 384x180 --fixed-fps 60 --audio-driver Dummy --script ../tests/profil_ponts.gd
# Deux passages dans le même processus, sans préchargement. P = image mesurée.
func _initialize():
	run.call_deferred()

func run():
	var scene = load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(scene)
	var j = scene.get_node("Socle")
	j.get_node("Ecran").hide()
	j.set_physics_process(false)
	var ponts = load("res://ville/plan.gd").PONTS
	var espace = scene.get_world_3d().direct_space_state
	var donnees := PackedStringArray()
	await physics_frame
	for tour in [1,2]:
		var num = 0
		for pont in ponts:
			num += 1
			var a = Vector3(pont[0],0,pont[1])
			var b = Vector3(pont[2],0,pont[3])
			var dir = a.direction_to(b)
			var n = ceili(a.distance_to(b)/.265)
			var debut = 0
			j.tourne = atan2(dir.x,dir.z)
			# Deux images de placement hors mesure, puis un mètre de chaque côté.
			for i in range(-6,n+5):
				var p = a.lerp(b,float(i)/n)
				var rayon = PhysicsRayQueryParameters3D.create(p+Vector3.UP*2.,p-Vector3.UP,1,[j.heros.get_rid()])
				var sol = espace.intersect_ray(rayon)
				j.heros.position = sol.get("position",p)
				j.heros.reset_physics_interpolation()
				j.cible = Vector3.ZERO
				j.cmd.pitch = .30
				j.cmd.yaw = atan2(-dir.x,-dir.z)
				j.bras = 1.
				j.lent = 0. # Comparer à résolution fixe, même sur un pilote logiciel.
				await process_frame
				await RenderingServer.frame_post_draw
				var t = Time.get_ticks_usec()
				if i>=-4:
					donnees.append("P,%d,%d,%d,%.3f,%d,%d,%d,%d" % [tour,num,i,(t-debut)/1000.,
						RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
						RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
						RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
						RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)])
				debut = t
			print("\n".join(donnees))
			donnees.clear()
	quit()
