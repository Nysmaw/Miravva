extends SceneTree
func _initialize():run.call_deferred()
func run():
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	var s=v.get_node("Socle")
	s.set_process(false)
	s.set_physics_process(false)
	await physics_frame
	await physics_frame
	var m=load("res://diagnostic/marche.gd").new()
	var pire=0.
	var traj=[]
	for j in 2:
		m.debut(s,j)
		var prev=s.cam.position
		var n=0
		while not m.fini:
			m.avancer(s,1./60.)
			s._physics_process(1./60.)
			s.heros.reset_physics_interpolation()
			s._process(1./60.)
			var saut=prev.distance_to(s.cam.position)
			if saut>pire:
				pire=saut
				if saut>.29:print("Saut ",saut," en ",s.heros.position," de ",prev," vers ",s.cam.position)
			if j==0:traj.append(s.heros.position)
			elif n>=traj.size() or traj[n].distance_to(s.heros.position)>.02:quit(1);return
			prev=s.cam.position
			n+=1
		print("Tour ",j+1," en ",n/60.," s ; pire déplacement ",pire)
		if m.bloque or n!=traj.size():quit(1);return
	quit(int(pire>.32))
