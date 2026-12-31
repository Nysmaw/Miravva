extends SceneTree
var scene

func _initialize():
	test.call_deferred()

func photo(n):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(OS.get_environment("R")+"/Trajet-"+n+".jpg",.96)

func trajet(mode:String,course:bool,passer:bool):
	var e := InputEventScreenTouch.new()
	e.position = Vector2(90,240)
	e.pressed = true
	scene.cmd._input(e)
	var drag := InputEventScreenDrag.new()
	drag.position = e.position + Vector2.UP*(90 if course else 64)
	scene.cmd._input(drag)
	for i in 3:
		assert(scene.numero==i and scene.cmd.dir.y<-.7)
		var duree:=0.
		var photo_prise:=false
		while not scene.transition_en_cours:
			scene.avancer(1./60.)
			duree += 1./60.
			assert(duree<9.)
			assert(scene.amie.position.x-scene.corps3d.position.x>.62)
			for a in [scene.amie,scene.corps3d]:
				var q:Vector2 = (scene.cam.unproject_position(a.position)-scene.pont.position)*941./scene.pont.size.y
				var tete:Vector2 = (scene.cam.unproject_position(a.position+Vector3.UP*1.3)-scene.pont.position)*941./scene.pont.size.y
				assert(absf(q.y-tete.y-320.*(q.y-scene.fuite)/(880.-scene.fuite))<.1)
				assert(absf(q.x-836.)<scene.largeur*.5)
				var b:Array = scene.bords
				for j in range(1,b.size()):
					if q.y>=b[j][0]-.01 and q.y<=b[j-1][0]+.01:
						var t:=inverse_lerp(b[j-1][0],b[j][0],q.y)
						assert(q.x>=lerpf(b[j-1][1],b[j][1],t) and q.x<=lerpf(b[j-1][2],b[j][2],t))
			if not photo_prise and scene.ligne(scene.corps3d.position.z)<640:
				photo_prise = true
				await photo(mode+str(i+1))
		print(mode," ",i+1," ",duree," s, sortie ",scene.ligne(scene.corps3d.position.z))
		assert(absf(duree-(3. if course else 7.3))<.4)
		await create_timer(.62).timeout
		if i<2:
			assert(scene.vitesse>2. and not scene.transition_en_cours)
	assert(scene.film and scene.film.video.is_playing())
	await create_timer(1.).timeout
	await photo(mode+"-film")
	assert(scene.film.video.stream_position>0.)
	if passer:
		e.position = scene.film.passer.get_global_rect().get_center()
		scene.film._input(e)
	else:
		var dernier:=0.
		while not scene.fini:
			dernier=scene.film.video.stream_position
			await process_frame
		print("Film lu ",dernier)
		assert(dernier>20.)
	await photo(mode+"-fin")
	assert(scene.fini and scene.boite.visible)
	e.pressed=false
	e.position=scene.bouton.get_global_rect().get_center()
	scene._input(e)
	assert(not scene.fini and scene.numero==0 and scene.visible and scene.pont.visible)
	print(mode," OK")

func test():
	scene=load("res://pont.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	for i in 3: await process_frame
	await trajet("Paysage",false,false)
	root.size=Vector2i(390,844)
	for i in 4: await process_frame
	await trajet("Portrait",true,true)
	print("TEST OK")
	quit()
