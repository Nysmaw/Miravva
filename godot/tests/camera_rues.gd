extends SceneTree
# Tour complet à 24 angles pour chaque mètre de rue, bras initialement déployé.
func _initialize():
	run.call_deferred()

func run():
	var ville = load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var j=ville.get_node("Socle")
	j.set_process(false)
	j.set_physics_process(false)
	await physics_frame
	await physics_frame
	var vues:=0
	var erreurs:=0
	var query:=PhysicsPointQueryParameters3D.new()
	query.collision_mask=3
	var rues:=[
		[Vector3(-34,0,35.3),Vector3(-20,0,42),Vector3(-5,0,47.7)],
		[Vector3(-46,0,10.8),Vector3(-60,0,12),Vector3(-74,0,15.5)],
		[Vector3(7,0,47.5),Vector3(20,0,42.8),Vector3(27.8,0,33)]]
	for rue in rues:
		for i in range(1,rue.size()):
			var n:=ceili(rue[i-1].distance_to(rue[i]))
			for k in n:
				var p:Vector3=rue[i-1].lerp(rue[i],float(k)/n)
				j.heros.position=p
				j.heros.reset_physics_interpolation()
				for a in 24:
					j.cmd.yaw=a*TAU/24
					j.bras=1.
					j.cible=p+Vector3.UP*1.9
					j._process(1./60.)
					query.position=j.cam.global_position
					for hit in j.get_world_3d().direct_space_state.intersect_point(query):
						if hit.collider.get_parent().is_in_group("maisons_rues"):
							erreurs+=1
							if erreurs<5: print(p," ",query.position," ",hit.collider.get_parent().name)
					vues+=1
	print(vues," vues, ",erreurs," pénétrations")
	quit(int(erreurs>0))
