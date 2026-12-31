extends SceneTree
func _initialize():run.call_deferred()
func run():
	var h=load("res://route.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	var points=[]
	var longueurs=[0.,0.,0.]
	var precedent=Vector2.ZERO
	for i in 3:
		for j in 500:
			var u=float(j+1)/500.
			var s=[90.*u,90.+(h.FOURCHE-90.)*u,0.][i]
			var x=lerpf(-7.5,h.ENTREE,u)
			var p=Vector2(h.axe(s),s) if i<2 else Vector2(x,h.rails(x))
			longueurs[i]+=p.distance_to(precedent)
			precedent=p
			points.append(p)
	print("Axes en plan ",longueurs)
	var dt=1./60.
	var rep=0
	var collisions=0
	var tests=0
	var separation=0.
	var dernier=false
	for sens in 2:
		var frames=0
		for but in points:
			while h.distance_sol(h.amie.position).distance_to(but)>.101:
				var p=h.distance_sol(h.amie.position)
				var q=h.distance_sol(h.corps3d.position)
				var d=(but-p).normalized()
				h.cmd.dir=Vector2(d.x,-d.y)
				h.cmd.yaw=0.
				h.cmd._repos=1.
				h._process(dt)
				frames+=1
				var a=h.distance_sol(h.amie.position)
				var b=h.distance_sol(h.corps3d.position)
				if not h.libre(p,a) or not h.libre(q,b):collisions+=1
				separation=maxf(separation,a.distance_to(b))
				tests+=2
				if h.prolongement.dialogue.visible and not dernier:rep+=1
				dernier=h.prolongement.dialogue.visible
				if frames>3400:
					print("BLOQUE ",p," ",q," but ",but)
					quit(1)
					return
		print("Durée ",frames*dt," s, arrivée ",h.amie.position," écart max ",separation)
		points.reverse()
	print("Déclenchements ",rep," collisions ",collisions," contrôles ",tests)
	quit(1 if rep!=1 or collisions>0 else 0)
