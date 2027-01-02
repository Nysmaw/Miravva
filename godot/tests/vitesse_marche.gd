extends SceneTree
# -- --test-vitesse --preparer-ville, avec rendu et profil vierge.
func _initialize():run.call_deferred()
func run():
	var debut=Time.get_ticks_msec()
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	current_scene=v
	var s=v.get_node("Socle")
	var opt=root.get_node("AccesLivre").options
	opt.exploration=true
	s.cam.make_current()
	s.cmd.visible=true
	await process_frame
	while paused:await RenderingServer.frame_post_draw
	await physics_frame
	await physics_frame
	print("Prêt ",Time.get_ticks_msec()-debut," ms")
	var initial=s.heros.position
	paused=true
	opt.page="menu"
	opt.agir("vitesse")
	await RenderingServer.frame_post_draw
	opt.agir("marche")
	var test=opt.mesure
	while not test.termine:
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	print("Retour ",initial," ",s.heros.position)
	if OS.get_environment("CAP")!="":root.get_texture().get_image().save_png(OS.get_environment("CAP")+"/table.png")
	test.quitter()
	quit(int(test.interrompu or test.marche.tours.size()!=2 or test.marche.pires.size()!=5 or not initial.is_equal_approx(s.heros.position)))
