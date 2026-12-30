extends SceneTree

var v
var camera:=Camera3D.new()

func _initialize():
	if OS.get_environment("MIRAVVA_TEST")!=OS.get_user_data_dir():
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	photographier.call_deferred()

func photographier():
	v=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(v)
	current_scene=v
	for i in 6: await process_frame
	assert(v.etape=="rapport")
	var hotel=v.get_node("HotelDeVille")
	v.get_node("Socle/Ecran").hide()
	v.add_child(camera)
	camera.make_current()
	v.placer(hotel.to_global(Vector3(1.68,0,4.76)),hotel.rotation.y)
	await vue("Facade",hotel.to_global(Vector3(0,4,18.3)),hotel.to_global(Vector3(0,5.27,0)),46)
	v.placer(Vector3(3.2,0,3.8),1.2)
	await vue("Fontaine",Vector3(5,3.8,5),Vector3(-15,4,-4.8),41)
	v.placer(Vector3(1.5,0,10.5),.5)
	await vue("Pont-sud",Vector3(5.5,3.54,22),Vector3(-10,3,-4),42)
	await verifier_passage(hotel)
	v.queue_free()
	await process_frame
	quit()

func vue(nom:String,oeil:Vector3,cible:Vector3,angle:float):
	camera.global_position=oeil
	camera.look_at(cible)
	camera.fov=angle
	for i in 5: await process_frame
	RenderingServer.force_draw()
	var dessins=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var triangles=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print(nom," ",dessins," ",triangles)
	assert(dessins<150 and triangles<1000000)
	root.get_texture().get_image().save_jpg(OS.get_environment("SUD")+"/"+nom+".jpg",.97)

func verifier_passage(hotel):
	v.set_process(false)
	v.get_node("Socle").set_physics_process(false)
	var h=v.heros
	# Traverser vers le futur pont, entre les façades et les jardinières.
	h.position=Vector3(-10,0,1.7)
	for i in 145:
		await physics_frame
		h.velocity=Vector3(-5.3,-1,0)
		h.move_and_slide()
		assert(h.position.y>-.05)
	print("Vers l'ouest ",h.position)
	assert(h.position.x<-22.)
	# Monter jusqu'à la porte, à côté du Conseil, puis redescendre.
	h.position=hotel.to_global(Vector3(1.8,0,5))
	for sens in [-1,1]:
		for i in 38:
			await physics_frame
			h.velocity=hotel.global_basis.z*(sens*5.3)+Vector3.DOWN
			h.move_and_slide()
			assert(h.position.y>-.05)
		var p=hotel.to_local(h.position)
		print("Escalier ",p)
		if sens==-1: assert(p.y>.44 and p.z>2.5 and p.z<2.85)
		else: assert(p.y<.05 and p.z>4.5)
	print("PASSAGE OK")
