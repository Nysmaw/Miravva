extends SceneTree
# Godot --path projet --resolution 2532x1170 --script ../tests/vues_riche.gd
const VUES=[
	["arche",Vector3(1.25,2.55,65.3),Vector3(5.5,4.4,52.7)],
	["prospecteur",Vector3(8.7,1.95,39.6),Vector3(13.6,2.55,30.2)],
	["ruelle",Vector3(25.5,2.1,50.22),Vector3(33.05,2.45,55.25)],
	["muraille",Vector3(33.9,14.2,74.5),Vector3(23.0,4.0,47.0)]
]
func _initialize():run.call_deferred()
func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var socle=ville.get_node("Socle")
	socle.set_process(false)
	socle.set_physics_process(false)
	socle.get_node("Ecran").visible=false
	socle.cam.make_current()
	root.scaling_3d_scale=1.
	var dossier=ProjectSettings.globalize_path("res://../tests/captures/v47")
	DirAccess.make_dir_recursive_absolute(dossier)
	for vue in VUES:
		if OS.has_environment("VUE") and OS.get_environment("VUE")!=vue[0]:continue
		socle.cam.position=vue[1]
		socle.cam.look_at(vue[2])
		socle.get_node("Ciel").position=vue[1]
		socle.heros.position=vue[1]-socle.cam.global_basis.z*3.1
		socle.heros.position.y=7.6 if vue[0]=="muraille" else 0.
		socle.corps3d.rotation.y=socle.cam.rotation.y+PI
		socle.corps3d.visible=false
		socle.heros.reset_physics_interpolation()
		socle.cam.reset_physics_interpolation()
		for i in 3:await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		print(vue[0]," ",image.get_size())
		image.save_jpg(dossier+"/"+vue[0]+".jpg",.95)
	quit()
