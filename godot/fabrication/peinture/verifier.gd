extends SceneTree
var scene
func _initialize():
	test.call_deferred()
func photo(n):
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(OS.get_environment("R")+"/Pont-"+n+".jpg",.97)
func bouger(d:Vector2,n:int):
	var e := InputEventScreenTouch.new()
	e.position = Vector2(150,300)
	e.pressed = true
	scene.cmd._input(e)
	var drag := InputEventScreenDrag.new()
	drag.position = e.position + d
	scene.cmd._input(drag)
	for i in n:
		if scene.fini: break
		scene.avancer(1./60.)
		assert(scene.amie.position.x-scene.corps3d.position.x>.62)
		for a in [scene.amie,scene.corps3d]:
			var q:Vector2 = (scene.cam.unproject_position(a.position)-scene.pont.position)*941./scene.pont.size.y
			var t := (q.y-330.)/570.
			assert(q.y >= 359.99 and q.y < 900. and q.x>lerpf(791.,390.,t) and q.x<lerpf(891.,1284.,t))
			assert(absf(q.x-836.)<scene.largeur*.5)
	e.pressed=false
	scene.cmd._input(e)
	print(d," y ",scene.ligne(scene.corps3d.position.z))
func test():
	scene = load("res://pont.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	for i in 2:
		if i:
			root.size = Vector2i(530,1148)
			for j in 4: await process_frame
		scene.depart()
		print(scene.largeur)
		if not i: await photo("Depart")
		bouger(Vector2.UP*52,54)
		await photo("Milieu" if not i else "Portrait")
		bouger(Vector2.DOWN*90,80)
		assert(absf(scene.ligne(scene.corps3d.position.z)-880.)<.1)
		bouger(Vector2.LEFT*90,60)
		bouger(Vector2.RIGHT*90,60)
		bouger(Vector2.UP*90,250)
		assert(scene.fini)
		await create_timer(.9).timeout
		var e:=InputEventScreenTouch.new()
		e.position = scene.bouton.get_global_rect().get_center()
		scene._input(e)
		assert(not scene.fini)
	print("TEST OK")
	quit()
