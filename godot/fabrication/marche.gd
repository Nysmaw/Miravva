extends SceneTree
# Contrôles sur la scène jouable, sans toucher à une sauvegarde.
var ville
var s
var m
var sortie := OS.get_environment("PHOTOS")
var pouce := Vector2(100,230)

func _initialize():
	RenderingServer.render_loop_enabled=false
	debut.call_deferred()

func attendre(n):
	for i in n: await process_frame

func debut():
	if OS.get_environment("MIRAVVA_TEST")!=OS.get_user_data_dir():
		quit(2)
		return
	ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	current_scene=ville
	ville.passer("termine")
	ville.ui.voile.hide()
	s=ville.get_node("Socle")
	m=ville.get_node("Marche")
	await attendre(6)
	var triangles=0
	for n in m.find_children("*","GeometryInstance3D",true,false):
		if n is MultiMeshInstance3D:
			triangles+=n.multimesh.mesh.get_faces().size()/3*n.multimesh.instance_count
		elif n is MeshInstance3D: triangles+=n.mesh.get_faces().size()/3
	print("MARCHE ",triangles)
	assert(triangles<60000 and m.get_node("EtalsToile").multimesh.instance_count==9)
	assert(not s.get_node("Lumiere").shadow_enabled)
	if sortie!="":
		await photo("place",Vector3(13.3,0,9.33),-1.95,.68)
		await photo("pont",local(-21,0),-2.043,.31)
		await photo("allee",local(-4,3.35),-1.98,.25)
		await photo("academie",local(-4,-8.4),.15,.42)
		await photo("marchande",local(-9.65,0),-2.043,.18)
		await photo("dessus",local(-12,0),0.,.6,true)
	else:
		await circuit()
	print("MARCHE OK ",root.size)
	ville.queue_free()
	await attendre(3)
	quit()

func local(x,z):
	return m.to_global(Vector3(x,0,z))

func photo(n,p,angle,inclinaison,plan=false):
	s.heros.position=p
	s.heros.reset_physics_interpolation()
	s.sur=p
	s.cible=Vector3.ZERO
	s.cmd.yaw=angle
	s.cmd.pitch=inclinaison
	s.tourne=angle+PI
	s.bras=1.
	root.scaling_3d_scale=1.
	await attendre(26)
	if plan:
		s.set_process(false)
		m.set_process(false)
		s.cam.position=Vector3(32,44,19)
		s.cam.rotation=Vector3(-PI/2,0,0)
		s.cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		s.cam.size=45 if root.size.x>root.size.y else 110
		s.cam.reset_physics_interpolation()
		await attendre(4)
	RenderingServer.force_draw()
	var d=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var t=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("VUE ",n," ",d," ",t," ",s.cam.position)
	root.get_texture().get_image().save_jpg(sortie+"/"+n+".jpg",.96)
	assert(d<150 and t<1000000)

func geste(pos,etat=-1):
	var e=InputEventScreenDrag.new() if etat==-1 else InputEventScreenTouch.new()
	e.position=root.get_final_transform()*pos
	if etat!=-1: e.pressed=etat==1
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func clic(pos):
	geste(pos,1)
	geste(pos,0)

func aller(point):
	geste(pouce,1)
	for i in 550:
		var d=(point-s.heros.position).rotated(Vector3.UP,-s.cmd.yaw)
		if Vector2(d.x,d.z).length()<.46:break
		geste(pouce+Vector2(d.x,d.z).normalized()*86)
		await process_frame
		assert(absf(s.heros.position.y)<.06)
	geste(pouce,0)
	await attendre(10)
	print("TRAJET ",s.heros.position," cible ",point)
	assert(s.heros.position.distance_to(point)<.62)

func camera():
	for pitch in [.12,.3,.6,.95]:
		s.cmd.pitch=pitch
		for i in 36:
			s.cmd.yaw=i*TAU/36
			await attendre(2)
			for toit in m.toits:
				assert(toit.grow(.07).intersects_segment(m.to_local(s.cible),m.to_local(s.cam.position))==null)

func circuit():
	var dialogue=s.get_node("Ecran/Dialogue")
	var depart=s.heros.position
	# On mesure la place libre autour du centre du passage à hauteur du héros.
	var test=PhysicsShapeQueryParameters3D.new()
	test.shape=CylinderShape3D.new()
	test.shape.height=1.35
	test.collision_mask=1
	test.exclude=[s.heros.get_rid()]
	var libre=2.
	for i in 41:
		var p=Vector3(10,0,10.1).lerp(local(-32.4,0),i/40.)
		test.transform.origin=p+Vector3.UP*.8
		while libre>.25:
			test.shape.radius=libre
			if s.get_world_3d().direct_space_state.intersect_shape(test,1).is_empty(): break
			libre-=.05
	print("PASSAGE diamètre libre ",libre*2.)
	assert(libre>.5)
	var trajet=[Vector3(5,0,9.8),Vector3(10,0,10.1),local(-32.4,0),local(-15,0)]
	for p in trajet: await aller(p)
	assert(not dialogue.bouton.visible)
	await aller(local(-9.65,0))
	assert(dialogue.bouton.visible and dialogue.bouton.text=="Parler")
	clic(dialogue.bouton.get_global_rect().get_center())
	await attendre(3)
	assert(dialogue.nom.text=="La marchande" and dialogue.mots.text=="Rien de Braiseval, encore une fois. Et plus une pierre de la carrière depuis trois jours.")
	clic(Vector2(50,90))
	await attendre(3)
	clic(Vector2(50,90))
	await attendre(3)
	assert(dialogue.ligne<0 and s.cmd.visible)
	for p in [[-11,0],[-11,-8.6],[11,-8.7],[11,8.65],[-11,8.65],[-11,3.35],[-4,3.35],[-4,-3.35],[4,-3.35],[4,3.35],[-11,3.35],[-11,0]]:
		await aller(local(p[0],p[1]))
		if abs(p[0])==4: await camera()
	assert(not dialogue.bouton.visible)
	trajet.reverse()
	for p in trajet: await aller(p)
	await aller(depart)
	assert(ville.etape=="termine")
