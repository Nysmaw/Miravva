extends SceneTree
# Rendu réel, temps arrêté (linge, eau et ciel). Comparer la même façade
# avant et après le passage des lots proches et lointains.
func _initialize():run.call_deferred()

func inventaire(v):
	var etat={}
	for n in v.find_children("*","GeometryInstance3D",true,false):
		var m=n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
		etat[n]=[n.visible,n.layers,n.material_override,n.cast_shadow,m]
	return etat

func run():
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	current_scene=v
	var s=v.get_node("Socle")
	s.heros.position=Vector3(-30,0,45)
	s.heros.reset_physics_interpolation()
	s.cmd.yaw=deg_to_rad(-60.)
	s.cam.make_current()
	await physics_frame
	await physics_frame
	paused=true
	Engine.time_scale=0.
	for i in 4:await RenderingServer.frame_post_draw
	var etat=inventaire(v)
	var avant=root.get_texture().get_image()
	var prep=load("res://diagnostic/preparation.gd").new()
	await prep.charger(v)
	for i in 3:await RenderingServer.frame_post_draw
	var apres=root.get_texture().get_image()
	var ecart=avant.compute_image_metrics(apres,false)
	print("Lots ",etat.size()," ; écart ",ecart)
	quit(int(not s.cam.is_current() or etat!=inventaire(v) or ecart.mean>.01))
