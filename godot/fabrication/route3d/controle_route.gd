extends SceneTree
func _initialize():run.call_deferred()
func run():
	var s=load("res://route.tscn").instantiate()
	root.add_child(s)
	s.set_process(false)
	print(s.obstacles.size()-s.arbres.size()," massifs et ",s.arbres.size()," troncs")
	var essais=0
	var erreurs=0
	var max_ecart=0.
	var contact=0
	var rng=RandomNumberGenerator.new()
	rng.seed=21090
	for o in s.obstacles:
		var centre=Vector2(o.x,o.y)
		for j in 8:
			var n=Vector2.from_angle(PI*j/4)
			var p=centre+n*(o.z+.03)
			if p.y<0 or p.y>80 or not s.libre(p,p):continue
			var q=s.glisser(p,p-n*1.35)
			essais+=1
			if not s.libre(p,q):erreurs+=1
	for i in 12:
		s.placer(4.+i*6.)
		s.trace.clear()
		for j in 550:
			var d=Vector3(sin(i+j*.021),0,cos(i+j*.021))
			var a=s.distance_sol(s.amie.position)
			var b=s.distance_sol(s.corps3d.position)
			s.vitesse=5.3
			s.avance(.04,d,true)
			var c=s.distance_sol(s.amie.position)
			var e=s.distance_sol(s.corps3d.position)
			if not s.libre(a,c) or not s.libre(b,e):erreurs+=1
			essais+=2
			max_ecart=maxf(max_ecart,c.distance_to(e))
			if c.distance_to(e)<.39:contact+=1
	print(essais," tests, ",erreurs," pénétrations, écart ",max_ecart," contacts ",contact)
	quit(1 if erreurs else 0)
