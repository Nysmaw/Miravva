extends SceneTree
# Profil temporaire obligatoire, pour ne jamais écraser le zoom du joueur.
var erreurs:=0
var cmd

func verifier(ok:bool,nom:String):
	if not ok:
		erreurs+=1
		push_error(nom)

func doigt(index:int,x:float,action:String):
	var e
	if action=="glisser":e=InputEventScreenDrag.new()
	else:
		e=InputEventScreenTouch.new()
		e.pressed=action=="poser"
	e.index=index
	e.position=Vector2(x*cmd.size.x,100)
	cmd._input(e)

func _initialize():run.call_deferred()

func run():
	if OS.get_environment("TEST_ILES").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")):
		quit(2)
		return
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s=ville.get_node("Socle")
	s.set_process(false)
	s.set_physics_process(false)
	s.cam.make_current()
	cmd=s.cmd
	cmd.libre(true)
	await physics_frame
	await physics_frame
	var yaw=cmd.yaw
	verifier(is_equal_approx(cmd.zoom_ville,4.1),"distance initiale")
	doigt(0,.1,"poser")
	doigt(1,.55,"poser")
	doigt(2,.8,"poser")
	doigt(2,.98,"glisser")
	verifier(cmd.zoom_ville==3.,"rapprocher")
	doigt(1,.92,"glisser")
	doigt(0,.24,"glisser")
	cmd.suivre(.1,Vector3.RIGHT)
	verifier(cmd.zoom_ville==9.5 and cmd.dir.length()>.1 and cmd.yaw==yaw,"pincer en marchant")
	doigt(1,.92,"lever")
	doigt(2,.98,"glisser")
	verifier(cmd.yaw==yaw,"aucun saut")
	doigt(2,.98,"lever")
	doigt(0,.24,"lever")
	cmd.zoom_ville=4.1
	cmd.activer_zoom(s.cam)
	verifier(cmd.zoom_ville==9.5,"relecture")
	var zone=s.passage
	for i in [3,4,5]:
		var pont=zone.portiques[i]
		var axe=pont[0].direction_to(pont[1])
		cmd.yaw=atan2(axe.x,axe.z)
		var lieu=pont[0].lerp(pont[1],.5)
		var pivot=lieu+Vector3.UP*1.28
		zone.actif=-1
		var distance=(zone.cadre_quartier(lieu,pivot,pivot,.016,9.5)[0]-pivot).slide(Vector3.UP).length()
		print("Pont ",i," recul ",distance)
		verifier(distance<=4.101 and distance>2.,"plafond pont")
	var nord=ville.get_node("MaisonNord/Facade")
	for p in [Vector3(-15,0,31),Vector3(-3,0,3)]:
		zone.actualiser(p)
		verifier(bool(s.cam.cull_mask&nord.layers)==(p.z<10),"voisine depuis "+str(p))
	var config=JSON.parse_string(FileAccess.get_file_as_string("res://ville/corrections_v52.json"))
	for chemin in config.deplacements:
		var obj=ville.get_node(chemin)
		var plan=config.deplacements[chemin]
		print(chemin," ",obj.position," ",obj.rotation_degrees.y)
		verifier(obj.position.is_equal_approx(Vector3(plan.position[0],0,plan.position[1])) and absf(obj.rotation_degrees.y-plan.rotation_y_deg)<.001,chemin)
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
