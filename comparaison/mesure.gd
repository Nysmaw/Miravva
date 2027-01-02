extends Node
func _ready():
	lancer.call_deferred()
func lancer():
	var web=OS.has_feature("web")
	var champ=JavaScriptBridge.eval("!location.search.includes('rue')") if web else OS.get_environment("LIEU")!="rue"
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var j
	var perso
	if champ:
		j=load("res://route3d/sol_pays/sud.gd").new()
		add_child(j)
		j.placer(54.)
		var route=JavaScriptBridge.eval("location.search.includes('route')") if web else OS.get_environment("LIEU")=="route"
		j.cmd.yaw=-.255 if route else 0.
		j.cmd.pitch=.275
		j.cadrer()
		perso=j.amie
	else:
		var v=load("res://ville/port_ecume.tscn").instantiate()
		add_child(v)
		j=v.get_node("Socle")
		var p=Vector3(-32.,.10,36.25)
		j.heros.position=p
		j.pas=p
		j.sur=p
		j.heros.reset_physics_interpolation()
		j.cmd.yaw=atan2(-1.,-.445)
		j.tourne=j.cmd.yaw+PI
		j.cmd.pitch=.30
		j.attente=10000.
		perso=j.heros
	j.cam.make_current()
	j.cmd.libre(true)
	for c in j.cmd.get_children():
		if c is CanvasItem:c.hide()
	for i in 15:await RenderingServer.frame_post_draw
	print("DEBUT ",perso.position," ",get_viewport().get_visible_rect()," ",j.cam.fov)
	var t=Time.get_ticks_usec()
	for i in (38 if web else 150):
		j.cmd.dir=Vector2.UP if web or (i>=12 and i<117) else Vector2.ZERO
		await RenderingServer.frame_post_draw
		if i%15==0:print("CADRE ",i," ",perso.position," ",j.cam.fov)
		if not web:get_viewport().get_texture().get_image().save_jpg("/tmp/frames/%04d.jpg"%i,.96)
	print("FIN ",perso.position," ",j.cam.fov)
	if web:JavaScriptBridge.eval("window.mesure="+str(38000000./(Time.get_ticks_usec()-t)),true)
	else:get_tree().quit()
