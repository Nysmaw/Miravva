extends SceneTree
# Même script pour l'ancienne version et la nouvelle. Toujours dans un profil jetable.
var fps := int(OS.get_environment("CADENCE"))
var p := Vector2(98,200)

func _initialize():
	if fps not in [30,60] or OS.get_environment("MIRAVVA_TEST")!=OS.get_user_data_dir():
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	essai.call_deferred()

func geste(pos,etat=-1,id=0):
	var e=InputEventScreenDrag.new() if etat==-1 else InputEventScreenTouch.new()
	if etat!=-1: e.pressed=etat==1
	e.index=id
	e.position=root.get_final_transform()*pos
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func attendre(n):
	for i in n: await process_frame

func essai():
	var s=load("res://socle.tscn").instantiate()
	root.add_child(s)
	var sol=StaticBody3D.new()
	var forme=CollisionShape3D.new()
	forme.shape=WorldBoundaryShape3D.new()
	sol.add_child(forme)
	s.add_child(sol)
	var nouveau=s.cmd.has_method("suivre")
	for nom in ["gauche","droite","demi","cercle","droit"]:
		s.heros.position=Vector3.ZERO
		s.cmd.yaw=0.
		await attendre(fps/2)
		geste(p,1)
		geste(p+Vector2.UP*88)
		await attendre(fps)
		var depart=s.heros.position
		var cap={"gauche":Vector2.LEFT,"droite":Vector2.RIGHT,"demi":Vector2.DOWN,"cercle":Vector2.RIGHT,"droit":Vector2.UP}[nom]
		var trajet=-1
		var corps=-1
		geste(p+cap*88)
		for i in 4*fps:
			if nom=="droit": geste(p+Vector2(7*sin(i*1.6),-88))
			await process_frame
			var d=s.vise.rotated(Vector3.UP,-s.cmd.yaw)
			if trajet<0 and absf(Vector2(d.x,d.z).angle_to(cap))<deg_to_rad(5): trajet=i+1
			var b=Vector3.BACK.rotated(Vector3.UP,s.corps3d.rotation.y-s.cmd.yaw)
			if corps<0 and absf(Vector2(b.x,b.z).angle_to(cap))<deg_to_rad(5): corps=i+1
			var delta_p=s.heros.position-depart
			print("TRACE ",nom," ",i," ",delta_p.x," ",delta_p.z)
			if nouveau and nom=="droit": assert(absf(delta_p.x)<.001)
		print("MESURE ",nom," ",trajet*1000./fps," ",corps*1000./fps," ",s.cmd.yaw)
		if nouveau:
			assert(trajet>0 and corps>0 and maxi(trajet,corps)<=.12*fps)
			if nom=="cercle": assert(s.heros.position.distance_to(depart)<.1)
			if nom in ["demi","droit"]: assert(s.cmd.yaw==0.)
		geste(p,0)
		await attendre(fps/3)
	s.free()
	if not nouveau:
		print("AVANT OK")
		quit()
		return
	var v=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(v)
	current_scene=v
	v.passer("camera")
	await attendre(4)
	var c=v.commandes
	var a=c.yaw
	geste(p,1)
	geste(p+Vector2.RIGHT*88)
	await attendre(fps/3)
	assert(absf(c.yaw-a)>.2 and v.etape=="camera")
	var q=Vector2(root.size.x-40,160)
	geste(q,1,1)
	geste(q-Vector2(70,0),-1,1)
	a=c.yaw
	await attendre(5)
	assert(v.etape=="objectif" and c.yaw==a)
	geste(p,0)
	geste(p,1)
	geste(p+Vector2.LEFT*88)
	geste(q,0,1)
	await attendre(fps-2)
	assert(c.yaw==a)
	await attendre(fps/2)
	assert(c.yaw>a)
	c.libre(false)
	assert(c.dir==Vector2.ZERO)
	geste(p,0)
	await attendre(15)
	v.placer(v.get_node("Socle").depart,-.62)
	c.libre(true)
	geste(p,1)
	var parcours=[Vector3(3.2,0,3.8),Vector3(6,0,-3)]
	for z in [32,20,10,-3.4]: parcours.append(v.academie.to_global(Vector3(0,0,z)))
	for cible in parcours:
		for i in 12*fps:
			if v.etape=="question": break
			var d=(cible-v.heros.global_position).rotated(Vector3.UP,-c.yaw)
			if Vector2(d.x,d.z).length()<.4:break
			geste(p+Vector2(d.x,d.z).normalized()*88)
			await process_frame
		print("PARCOURS ",v.heros.position," vers ",cible," ",v.etape)
	assert(v.etape=="question" and c.dir==Vector2.ZERO and not c.visible)
	geste(p,0)
	v.academie.sonnerie.stop()
	OS.delay_msec(150)
	v.queue_free()
	await attendre(3)
	print("VIRAGES OK ",root.size," ",fps)
	quit()
