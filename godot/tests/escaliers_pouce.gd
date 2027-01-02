extends SceneTree
func _initialize():run.call_deferred()
func run():
	var v=load("res://ville/port_ecume.tscn").instantiate();root.add_child(v)
	var h=v.get_node("Socle/Heros");var mur=v.get_node("Muraille")
	v.get_node("Socle").set_physics_process(false);v.get_node("Socle").set_process(false)
	await physics_frame
	await physics_frame
	seed(4)
	var total=0
	for n in mur.montees.size():
		var m=mur.montees[n];var rate=0
		var a=m[1];var b=m[5];var x=(b-a).slide(Vector3.UP).normalized();var z=x.cross(Vector3.UP)
		for e in 12:
			h.position=m[0]+z*randf_range(-.5,.5)+Vector3.UP*.09
			h.velocity=Vector3.DOWN*4
			for i in 12:h.move_and_slide()
			var biais=[-.7,-.35,0.,.35,.7,.2][e%6];var ok=false
			for i in 400:
				var d=(x+z*(biais+randf_range(-.4,.4))).normalized()
				h.velocity=d*5.3+Vector3.DOWN*.4;h.move_and_slide()
				if h.position.y>7.4:ok=true;break
			if not ok:rate+=1;print("  F rate ",n," biais ",biais," ",h.position)
		total+=rate
		print("F escalier ",n," rates ",rate,"/12")
	quit(1 if total else 0)
