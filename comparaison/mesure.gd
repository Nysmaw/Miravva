extends Node
func _ready():
	lancer.call_deferred()
func lancer():
	var web=OS.has_feature("web")
	var champ=JavaScriptBridge.eval("location.search.includes('champ')") if web else OS.get_environment("LIEU")=="champ"
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var j
	var perso
	if champ:
		j=load("res://route3d/sol_pays/sud.gd").new()
		add_child(j)
		j.placer(54.)
		var fait=false
		for debut in [57.,53.,47.,36.,25.,19.,105.,115.]:
			if fait:break
			for dx in [-9.,10.,-14.,15.,-20.,21.,-26.,27.,-32.,33.,-37.,38.,-43.,44.,-6.,7.,-4.,5.]:
				var x=j.axe(debut)+dx
				var ok=true
				for i in range(-20,83):
					var s=debut+i*.25
					var a=j.pos(x,s)
					if not j.permis(Vector2(x,s)) or abs(x-j.axe(s))<3. or j.borne(a,j.pos(x,s+.25)).distance_to(j.pos(x,s+.25))>.01:
						ok=false
						break
				if ok:
					j.amie.position=j.pos(x,debut)
					j.corps3d.position=j.pos(x+1.,debut)
					fait=true
					break
		j.cmd.yaw=0.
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
