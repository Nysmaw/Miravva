extends SceneTree
func _initialize():run.call_deferred()
func run():
	var h=load("res://route3d/voyage.tscn").instantiate()
	root.add_child(h)
	h.exploration=true
	h.set_process(false)
	h.prolongement.dit=true
	var t=h.terre
	var points=[]
	var phase=[]
	for p in t.chemins.sud:
		points.append(p)
		phase.append("Pont" if p.y<110 else ("Fourche" if p.y<200 else ("Bois" if p.y<272 else "Fort")))
		if p.y>317:break
		if absf(p.y-131.4)<2 or absf(p.y-161.1)<2:
			var nom="hameau" if p.y<140 else "carriere"
			var boucle=Array(t.chemins[nom])
			if nom=="carriere":boucle.append(Vector2(68.,183.))
			var retour=boucle.duplicate()
			retour.reverse()
			for q in boucle+retour+[p]:
				points.append(q)
				phase.append(nom)
	var retour=points.duplicate()
	retour.reverse()
	var demi=points.size()
	points+=retour
	var noms=phase.duplicate()
	noms.reverse()
	phase+=noms
	var f=FileAccess.open(OS.get_environment("TRACE"),FileAccess.WRITE)
	f.store_line("i,sens,lieu,X,Z,us,terrain,collisions,jeu,rendu,triangles,appels")
	for i in 12:await RenderingServer.frame_post_draw
	var last=Time.get_ticks_usec()
	var k=0
	var dt=1./15.
	var pos=h.distance_sol(h.amie.position)
	for j in points.size():
		var q=points[j]
		var timeout=0
		while q.distance_to(pos)>.29:
			var dir=q-pos
			h.cmd.yaw=atan2(-dir.x,dir.y)
			h.cmd.dir=Vector2.UP
			h.perf_sol=0
			h.perf_col=0
			var debut=Time.get_ticks_usec()
			h._process(dt)
			var fin=Time.get_ticks_usec()
			pos=h.distance_sol(h.amie.position)
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			f.store_line("%d,%s,%s,%.2f,%.2f,%d,%d,%d,%d,%d,%d,%d"%[k,"A" if j<demi else "R",phase[j],-2.-pos.x,96.+pos.y,now-last,h.perf_sol,h.perf_col,fin-debut,now-fin,root.get_render_info(0,1),root.get_render_info(0,2)])
			last=now
			k+=1
			timeout+=1
			if k%100==0:f.flush()
			if timeout>500:
				print("Blocage ",pos," -> ",q)
				quit(1)
				return
	print("OK ",k," images")
	f.close()
	quit()
