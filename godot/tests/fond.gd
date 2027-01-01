extends SceneTree
# Deux rendus simultanés du même monde. Une couche témoin restitue les lots
# écartés par le filtre sud mais autorisés par la table et le quartier.
const TEMOIN=1<<10
const POINTS=[[-2,78],[24,76],[-20,88],[-20,80],[10,64],[4.9,56],[29,53],[46,62.5],[37,58],[52,60],[-58,61],[0,90],[8,89],[20,84.5],[62,57]]
func _initialize():run.call_deferred()
func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var s=ville.get_node("Socle")
	var m=ville.get_node("Masquage")
	s.cam.make_current()
	s.cmd.visible=true
	if OS.has_environment("ZOOM_TEST"):s.cmd.zoom_ville=float(OS.get_environment("ZOOM_TEST"))
	s.get_node("Ecran").visible=false
	await physics_frame
	await physics_frame
	paused=true
	print("Table ",m.table.size()," objets ",m.fond.secteurs.size())
	assert(m.actif)
	var vues=[]
	for i in 2:
		var vp=SubViewport.new()
		vp.size=Vector2i(422,195)
		vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		vp.add_child(Camera3D.new())
		vues.append(vp)
	var pire=0.
	var tours=24
	for p in POINTS:
		var h=Vector3(p[0],7.6 if POINTS.find(p)>=10 or p[1]==88 else 0.,p[1])
		s.heros.position=h
		s.heros.reset_physics_interpolation()
		await process_frame
		m.fond.appliquer(0,m.cache)
		var max_diff=0.
		var total=[0,0]
		for k in tours:
			s.cmd.yaw=TAU*k/tours
			s.cible=Vector3.ZERO
			s.bras=1.
			s.passage.actif=-1
			s._process(.05)
			s.cam.reset_physics_interpolation()
			s.passage.actualiser(h)
			m._process(0.)
			var temoins=[]
			for secteur in m.fond.groupes:
				if m.fond.masque&secteur:
					for e in m.fond.groupes[secteur]:
						if not (e[2]&m.cache) and e[1]&s.cam.cull_mask:
							e[0].layers=TEMOIN
							temoins.append(e[0])
			for i in 2:
				var cam=vues[i].get_child(0)
				cam.fov=s.cam.fov
				cam.near=s.cam.near
				cam.far=s.cam.far
				cam.transform=s.cam.global_transform
				cam.reset_physics_interpolation()
				cam.cull_mask=s.cam.cull_mask if i==0 else s.cam.cull_mask&~TEMOIN
			await RenderingServer.frame_post_draw
			await process_frame
			var images=[]
			for i in 2:
				total[i]+=vues[i].get_render_info(0,1)
				images.append(vues[i].get_texture().get_image().get_data())
			for objet in temoins:objet.layers=0
			var n=0
			if images[0]!=images[1]:
				for j in range(0,images[0].size(),4):
					if images[0].decode_u32(j)!=images[1].decode_u32(j):n+=1
			var diff=n*100./(422*195)
			if diff>.01:print("diff ",p," ",k," ",m.fond.masque," ",diff)
			max_diff=maxf(max_diff,diff)
		print("POINT ",p," ",total[0]/tours," ",total[1]/tours," max ",max_diff)
		pire=maxf(pire,max_diff)
	quit(1 if pire>=.5 else 0)
