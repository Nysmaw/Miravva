extends SceneTree
# Lancer en Compatibility avec --fixed-fps 60 --resolution 422x195.
# Même instant, même cadrage calculé par Socle, deux masques uniquement.
const POINTS=[[-22,40],[-32,54],[-42,60],[-45,64],[-54,53],[-50,62]]
const TEMOIN=1<<10

func _initialize():run.call_deferred()

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s=ville.get_node("Socle")
	var m=ville.get_node("Masquage")
	s.cam.make_current()
	s.cmd.visible=true
	s.get_node("Ecran").visible=false
	await physics_frame
	await physics_frame
	paused=true
	assert(m.actif)
	var vues=[]
	for i in 2:
		var vp=SubViewport.new()
		vp.size=Vector2i(422,195)
		vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		vp.add_child(Camera3D.new())
		vues.append(vp)
	var pire=0
	var tours=24
	for p in POINTS:
		var h=Vector3(p[0],0.,p[1])
		s.heros.position=h
		s.heros.reset_physics_interpolation()
		await process_frame
		var maximum=0
		for k in tours:
			s.cmd.yaw=TAU*k/tours
			s.passage.actif=-1
			maximum=maxi(await comparer(s,m,vues),maximum)
		print("POINT ",p," max pixels ",maximum)
		pire=maxi(pire,maximum)
	var chemin=[[-22,40],[-32,54],[-42,60],[-45,64],[-50,62],[-54,53],[-46,50],[-38,44],[-30,41]]
	s.heros.position=Vector3(-22,0,40)
	s.heros.reset_physics_interpolation()
	for sens in 2:
		var controles=0
		for point in chemin.slice(1):
			for i in 900:
				var d=Vector3(point[0],0,point[1])-s.heros.position
				d.y=0
				if d.length()<.15:break
				if i==899:
					push_error("Blocage vers "+str(point))
					quit(1)
					return
				s.cmd.yaw=atan2(-d.x,-d.z)
				s.cmd.dir=Vector2(0,-.8)
				s._physics_process(1./60.)
				s.heros.reset_physics_interpolation()
				var avant=s.cam.cull_mask
				s._process(1./60.)
				s.passage.actualiser(s.heros.position)
				if i%30==0 or avant!=s.cam.cull_mask:
					pire=maxi(await comparer(s,m,vues),pire)
					controles+=1
		print("Trajet ",sens," vues ",controles," pire ",pire)
		chemin.reverse()
	quit(1 if pire else 0)

func comparer(s,m,vues):
	s._process(1./60.)
	s.cam.reset_physics_interpolation()
	s.passage.actualiser(s.heros.position)
	m._process(.016)
	var exclus=[]
	for j in m.lots.size():
		if m.cache & (1<<j):
			for lot in m.lots[j]:
				exclus.append(lot)
				lot.layers=TEMOIN
	for i in 2:
		var cam=vues[i].get_child(0)
		cam.fov=s.cam.fov
		cam.near=s.cam.near
		cam.far=s.cam.far
		cam.transform=s.cam.global_transform
		cam.reset_physics_interpolation()
		cam.cull_mask=(s.cam.cull_mask&~TEMOIN) if i==0 else (s.passage.normal|TEMOIN)
	await RenderingServer.frame_post_draw
	await process_frame
	for lot in exclus:lot.layers=0
	var a=vues[0].get_texture().get_image().get_data()
	var b=vues[1].get_texture().get_image().get_data()
	if a==b:return 0
	var n=0
	for j in range(0,a.size(),4):
		if a.decode_u32(j)!=b.decode_u32(j):n+=1
	if n:print("DIFF ",s.heros.position," ",s.cmd.yaw," ",n," ",s.cam.position)
	return n
