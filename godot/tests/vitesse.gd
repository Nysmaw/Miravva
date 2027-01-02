extends SceneTree
# Avec rendu, profil vierge et -- --test-vitesse. Les captures sont privées.
const V=preload("res://diagnostic/vitesse.gd")
func _initialize():run.call_deferred()

func run():
	var dossier=OS.get_environment("CAP")
	if dossier=="" or not OS.get_cmdline_user_args().has("--test-vitesse"):quit(2);return
	var valeurs=PackedInt64Array()
	for i in 38:valeurs.append(10000)
	valeurs.append_array(PackedInt64Array([20000,30000]))
	assert(V.bilan(valeurs)[1]==40.)
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	current_scene=ville
	var s=ville.get_node("Socle")
	s.cam.make_current()
	s.cmd.visible=true
	var opt=root.get_node("AccesLivre").options
	opt.exploration=true
	await physics_frame
	await physics_frame
	await RenderingServer.frame_post_draw
	var etat=[s.heros.position,s.cmd.yaw,s.cmd.zoom_ville,root.scaling_3d_scale,root.msaa_3d]
	assert(opt.test_disponible())
	paused=true
	opt.page="menu"
	opt.vue.queue_redraw()
	await RenderingServer.frame_post_draw
	assert(opt.boutons.has("vitesse"))
	root.get_texture().get_image().save_png(dossier+"/menu.png")
	opt.agir("vitesse")
	opt.agir("fixe")
	var test=opt.mesure
	var precedent=""
	var duree=Time.get_ticks_msec()
	var journal={}
	var cour
	while not test.termine:
		await RenderingServer.frame_post_draw
		if test.termine:break
		if Time.get_ticks_msec()-duree>300000:quit(1);return
		if test.lieu<0 or test.statut.begins_with("Préparation"):continue
		var cle=str(test.lieu,"_",test.cas)
		if cle==precedent:continue
		precedent=cle
		var k=test.cas
		for i in 3:await RenderingServer.frame_post_draw
		assert(test.maisons.has(ville.get_node("Quartier/Maison12/Detail")))
		assert(s.heros.position.is_equal_approx(Vector3(3,0,13) if test.lieu==0 else Vector3(-30,0,45)))
		print(cle," ",s.heros.position," ",s.cmd.yaw," ",s.cam.position," ",root.msaa_3d," ",root.scaling_3d_scale," ",test.maisons.size()," ",test.sol.size()," ",paused)
		assert(paused==(k==9))
		assert(root.msaa_3d==(1 if k==1 else (0 if k==2 else 2)))
		assert(is_equal_approx(root.scaling_3d_scale,.7 if k==3 else (.5 if k==4 else .8)))
		assert(test.sol.size()>0 and test.maisons.size()>0)
		for a in test.sol:assert(a[0].material_override==a[2 if k==5 else 1])
		for a in test.eau:assert(a[0].material_override==a[2 if k==6 else 1])
		if k==7:
			for n in test.maisons:assert(n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
		else:assert(test.masques.is_empty())
		for c in test.couches:assert(c.visible==(k!=8))
		var image=root.get_texture().get_image()
		image.save_png(dossier+"/"+cle+".png")
		if test.lieu==1:
			var zone=image.get_region(Rect2i(40,100,260,220))
			if k==0:cour=zone
			if k in [7,10]:
				var diff=cour.compute_image_metrics(zone,false)
				print("Écart façade ",k," ",diff)
				assert(diff["mean"]>20. if k==7 else diff["mean"]<0.01)
		journal[cle]=true
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dossier+"/resultat.png")
	assert(not test.interrompu and journal.size()==22)
	assert(etat==[s.heros.position,s.cmd.yaw,s.cmd.zoom_ville,root.scaling_3d_scale,root.msaa_3d])
	assert(not s.mesure_iphone)
	for a in test.sol+test.eau:assert(a[0].material_override==a[1])
	assert(test.masques.is_empty())
	for c in test.couches:assert(c.visible)
	test.quitter()
	assert(not paused)
	print("VITESSE_OK ",Time.get_ticks_msec()-duree)
	quit()
