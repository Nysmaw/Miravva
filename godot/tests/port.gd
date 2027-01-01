extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var j=ville.get_node("Socle")
	var zone=ville.get_node("Quartier").zone
	var h=j.heros
	j.set_physics_process(false)
	j.set_process(false)
	await physics_frame
	await physics_frame
	var erreurs=0
	var point=PhysicsPointQueryParameters3D.new()
	point.collision_mask=2
	for route in [
		[[-44,19],[-43.8,24.3],[-46.55,24.55],[-50.825,24.825],[-56,25]],
		[[-55.5,12],[-57,8],[-57.5,5],[-57.8,2],[-58,1]],
		[[-23,7.86],[-29.1,8.9],[-33.2,9.6],[-43.5,10.5]],
		[[-23,7.86],[-29.1,8.9],[-23,7.86]],
		[[-43.5,10.5],[-29.1,8.9],[-43.5,10.5]],
		[[-43.5,10.5],[-43.5,-15.]],
		[[-50.8,10.5],[-50.8,5.55]],
		[[-46,10.5],[-46,20],[-39.6,31]]]:
		for vitesse in [.72,1.]:
			for sens in 2:
				h.position=Vector3(route[0][0],.05,route[0][1])
				j.cible=h.position+Vector3.UP*1.9
				# Après téléportation, partir avec le bras replié.
				j.bras=.2
				j.vitesse=0.
				j.demande=0.
				zone.actif=-1
				var touche=0
				for dest in route.slice(1):
					var cible=Vector3(dest[0],0,dest[1])
					for i in 950:
						var d=cible-h.position
						d.y=0
						if d.length()<.13:break
						j.cmd.yaw=atan2(-d.x,-d.z)
						j.cmd.dir=Vector2(0,-vitesse)
						j._physics_process(1./60.)
						h.reset_physics_interpolation()
						j._process(1./60.)
						zone.actualiser(h.position)
						point.position=j.cam.position
						if not j.get_world_3d().direct_space_state.intersect_point(point,1).is_empty():touche+=1
					if Vector2(h.position.x,h.position.z).distance_to(Vector2(cible.x,cible.z))>.25 or h.position.y<-.3:
						print("Blocage ",h.position," vers ",dest)
						erreurs+=1
						break
					if dest==[-29.1,8.9]:
						j.cmd.dir=Vector2.ZERO
						for n in 90:
							j._physics_process(1./60.)
							j._process(1./60.)
							zone.actualiser(h.position)
				if touche:
					print("Caméra ",route," ",touche)
					erreurs+=1
				route.reverse()
	for p in [Vector3(-52,0,10),Vector3(-46,0,20)]:
		zone.actualiser(p)
		if j.cam.cull_mask & (zone.CENTRE|zone.EST|zone.FOND):erreurs+=1
	for p in [Vector3(-43.5,0,-13),Vector3(-32.8,0,14)]:
		zone.actualiser(p)
		if j.cam.cull_mask!=zone.normal:erreurs+=1
	print("Port, erreurs ",erreurs)
	quit(int(erreurs>0))
