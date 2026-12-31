extends SceneTree
func _initialize():run.call_deferred()
func run():
	var h=load("res://route.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	var essais=0
	var erreurs=0
	var traverses=0
	for o in h.obstacles:
		if o.y<97.:continue
		var c=Vector2(o.x,o.y)
		for j in 16:
			var d=Vector2.from_angle(PI*j/8)
			var p=c+d*(o.z+.09)
			if not h.libre(p,p): continue
			var a=h.pos(p.x,p.y)
			var b=h.borne(h.pos(c.x-d.x*.78,c.y-d.y*.78),a)
			var q=h.distance_sol(b)
			essais+=1
			if not h.libre(p,q) or q.distance_to(c)<o.z-.001:
				erreurs+=1
				print(o,p,q)
	for k in range(0,5):
		var s=h.sentier(-12.)+k-2.
		var p=h.pos(-9.,s)
		for i in 100:p=h.borne(p+Vector3.LEFT*.1,p)
		if p.x< -12.:traverses+=1
		p=h.pos(-7.7+k-2.,165.)
		for i in 100:p=h.borne(p+Vector3.FORWARD*.1,p)
		if -p.z>168.:traverses+=1
	print("Approches ",essais," erreurs ",erreurs," barrières traversées ",traverses)
	quit()
