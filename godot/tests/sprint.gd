extends SceneTree
const Cmd=preload("res://commandes.gd")
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	tester.call_deferred()

func touche(c,p,i):
	var e=InputEventScreenTouch.new()
	e.position=p
	e.index=i
	e.pressed=true
	c._input(e)
	e.pressed=false
	c._input(e)

func tester():
	root.size=Vector2i(844,390)
	var cfg=ConfigFile.new()
	cfg.set_value("ouverture","etape","promenade")
	cfg.set_value("ouverture","pluie_apprise",true)
	cfg.save("user://histoire.cfg")
	change_scene_to_file("res://histoire/ouverture.tscn")
	await scene_changed
	var v=current_scene
	v.set_process(false) # Les portes doivent rester fermées pendant l'essai.
	var h=v.heros
	var c=v.commandes
	print("Commandes ",c.size," ",c.centre_course)
	await physics_frame
	await physics_frame
	c.libre(true)
	assert(c.centre_course.x>c.size.x*.5)
	var e=InputEventScreenTouch.new()
	e.pressed=true
	e.position=Vector2(70,220)
	c._input(e)
	var glisse=InputEventScreenDrag.new()
	glisse.position=e.position+Vector2.UP*96
	c._input(glisse)
	e.index=1
	e.position=Vector2(c.size.x*.6,110)
	c._input(e)
	touche(c,c.centre_course,2)
	assert(c._vue==1 and c._second==-1 and c.dir==Vector2.UP and c.multiplicateur()==2.)
	var fin=Cmd.disponible_ms
	assert(fin-Time.get_ticks_msec() in range(3900,4001))
	touche(c,c.centre_course,2)
	assert(fin==Cmd.disponible_ms)
	Cmd.disponible_ms=Time.get_ticks_msec()+3100
	assert(c.multiplicateur()==2.)
	Cmd.disponible_ms=Time.get_ticks_msec()+2900
	touche(c,c.centre_course,2)
	assert(c.multiplicateur()==1. and c.reste_course()<=2900)
	Cmd.disponible_ms=0
	c.libre(false)
	touche(c,c.centre_course,2)
	assert(c.reste_course()==0)
	c.libre(true)
	for boost in [false,true]:
		v.placer(Vector3(0,.05,8),0.)
		c.dir=Vector2.UP
		if boost:touche(c,c.centre_course,1)
		for i in 20:await physics_frame
		var avant=h.position
		for i in 6:await physics_frame
		var vitesse=(avant.z-h.position.z)*10.
		print("Vitesse ",vitesse)
		assert(absf(vitesse-(10.6 if boost else 5.3))<.04)
		for i in 57:await physics_frame
		print("Fontaine ",h.position)
		assert(h.position.z>2.45 and h.position.z<2.95)
	for nom in ["est","ouest","sud"]:
		var t=v.get_node("Muraille").seuil(nom)
		v.placer(t*Vector3(0,.08,-3.),atan2(-t.basis.z.x,-t.basis.z.z))
		c.dir=Vector2.UP
		Cmd.disponible_ms=0
		touche(c,c.centre_course,1)
		for i in 45:await physics_frame
		var local=t.affine_inverse()*h.position
		print("Porte ",nom," ",local)
		assert(local.z<-.28 and local.z>-.85)
	var place=v.get_node("Place")
	for signe in [-1,1]:
		var depart=Vector2(21 if signe==1 else -28,0)
		var axe=Vector2(signe,0)
		var bord=absf(depart.x)+place.coupe(depart,axe,place.rives.Place)
		assert(is_finite(bord))
		print("Rive ",signe," ",bord)
		v.placer(Vector3((bord-3)*signe,.08,0),-signe*PI*.5)
		c.dir=Vector2.UP
		Cmd.disponible_ms=0
		touche(c,c.centre_course,1)
		for i in 48:await physics_frame
		print("Quai ",h.position)
		assert(h.position.x*signe<bord and h.position.y>-.2)
	cfg.set_value("excursion","porte","sud")
	cfg.save("user://histoire.cfg")
	change_scene_to_file("res://route3d/voyage.tscn")
	await scene_changed
	var pays=current_scene
	pays.set_process(false)
	for nom in pays.seuils:
		var seuil=pays.seuils[nom]
		var q=seuil[0]+seuil[1]*3.1
		var p=pays.pos(q.x,q.y)
		for i in 8:
			p=pays.borne(p+Vector3(-seuil[1].x,0,seuil[1].y)*1.06,p)
			assert(pays.permis(pays.distance_sol(p)))
		var marge=(pays.distance_sol(p)-seuil[0]).dot(seuil[1])
		print("Pays ",nom," ",marge)
		assert(marge>=.479 and marge<.70)
	# Dix images par seconde, avec un déplacement de 1,06 m par image.
	pays.placer(12.)
	pays.vitesse=pays.COURSE
	Cmd.disponible_ms=0
	touche(pays.cmd,pays.cmd.centre_course,1)
	var depart=pays.amie.position
	for i in 5:pays.avance(.1,Vector3.FORWARD,true)
	print("Pays 0,5 s ",depart.z-pays.amie.position.z)
	assert(absf(depart.z-pays.amie.position.z-5.3)<.03)
	assert(pays.corps3d.position.distance_to(pays.amie.position)<2.)
	var b=pays.maison_b
	for paire in [[Vector3(0,0,-5),Vector3.BACK],[Vector3(6,0,-1),Vector3.LEFT],[Vector3(1,0,5),Vector3.FORWARD]]:
		var p=b.to_global(paire[0])
		var axe=b.global_basis*paire[1]
		for i in 8:
			p=pays.borne(p+axe*1.06,p)
			assert(pays.permis(pays.distance_sol(p)))
		var distance=(p-b.to_global(paire[0])).dot(axe)
		print("Façade ",b.to_local(p))
		assert(distance>1.5 and distance<3.)
	print("Sprint OK")
	quit()
