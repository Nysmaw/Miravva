extends SceneTree
# Godot --path projet --resolution 2532x1170 --script ../tests/vues_placements.gd
const VUES=[
	["caserne",Vector3(5.45,2.4,53.35),Vector3(10,3.8,71)],
	["maisons",Vector3(6.6,3.8,62.35),Vector3(15,4.6,54)],
	["ruelle",Vector3(33.7,2.05,56.95),Vector3(42.4,2.9,54.95)],
	["angle",Vector3(-72.7,14.2,49.8),Vector3(-66.65,5.25,41.4)]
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
	var dossier=ProjectSettings.globalize_path("res://../tests/captures/v48")
	DirAccess.make_dir_recursive_absolute(dossier)
	for vue in VUES:
		if OS.has_environment("VUE") and OS.get_environment("VUE")!=vue[0]:continue
		socle.cam.position=vue[1]
		socle.cam.look_at(vue[2])
		socle.get_node("Ciel").position=vue[1]
		socle.heros.position=vue[1]-socle.cam.global_basis.z*3.1
		socle.heros.position.y=0.
		socle.corps3d.rotation.y=socle.cam.rotation.y+PI
		socle.corps3d.visible=false
		socle.heros.reset_physics_interpolation()
		socle.cam.reset_physics_interpolation()
		for i in 3:await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		print(vue[0]," ",image.get_size())
		image.save_jpg(dossier+"/"+vue[0]+".jpg",.95)
	quit()
