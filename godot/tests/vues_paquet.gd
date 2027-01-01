extends SceneTree
# À lancer avec --main-pack <jeu.pck> --script <ce fichier> -- <dossier>
const ARCHIVES=[
	["villa",Vector3(4.95,4,56),Vector3(9.58,5.25,71.33)],
	["halle",Vector3(37.8,3.7,21.6),Vector3(58.4,3.95,24.2)],
	["patio",Vector3(24.5,2.1,48.55),Vector3(22.45,3.15,52.4)],
]
const VUES=[
	["rue",Vector3(14.5,3.55,48.1),Vector3(4.15,5.05,48.4),56.],
	["canal",Vector3(-4.15,11.9,40.5),Vector3(.3,5.8,47.5),66.],
	["cinq",Vector3(5.65,3.8,31.4),Vector3(13.45,4.7,30.9),70.],
	["ruelle",Vector3(22.5,15,48.2),Vector3(36,3.4,57.4),57.],
	["marche",Vector3(36.5,20.8,24.8),Vector3(59,4.2,24.5),54.],
]
func _initialize():run.call_deferred()

func run():
	var dossier=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dossier)
	var ville=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(ville)
	ville.set_process(false)
	ville.get_node("Marche").set_process(false)
	var s=ville.get_node("Socle")
	s.set_process(false)
	s.set_physics_process(false)
	for n in root.find_children("*","CanvasLayer",true,false):n.visible=false
	s.cmd.visible=true
	s.cam.make_current()
	root.scaling_3d_scale=1.
	print("Villa ",ville.get_node("Luxe/Villa").position," table ",ville.get_node("Masquage").table.size())
	for vue in (ARCHIVES if OS.has_environment("VUES_V50") else VUES):
		if OS.has_environment("VUE") and not vue[0] in OS.get_environment("VUE").split(","):continue
		var oeil=vue[1]
		s.cam.look_at_from_position(oeil,vue[2])
		s.get_node("Ciel").position=oeil
		s.heros.position=Vector3(7,0,47.5) if vue[0]=="canal" else oeil
		s.heros.position.y=0.
		s.cible=vue[2]
		s.cam.fov=vue[3] if vue.size()>3 else (60. if vue[0]=="villa" else 45.)
		s.corps3d.visible=false
		s.heros.reset_physics_interpolation()
		s.cam.reset_physics_interpolation()
		for i in 4:await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		print(vue[0]," ",image.get_size())
		if image.save_jpg(dossier+"/"+vue[0]+".jpg",.96)!=OK:
			quit(1)
			return
	quit()
