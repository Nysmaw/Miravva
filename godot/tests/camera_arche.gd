extends SceneTree
func _initialize():run.call_deferred()
func run():
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	var s=v.get_node("Socle")
	await physics_frame
	await physics_frame
	var z=s.passage
	var pire=0.
	var ou
	var err=0
	for angle in 24:
		for sens in [1,-1]:
			z.actif=-1
			s.cmd.yaw=angle*TAU/24
			var prev
			for i in 121:
				var p=Vector3(6.6,0,46)+Vector3(.15,0,-.988)*sens*(i-60)*.035
				var cible=p+Vector3.UP*1.28
				var r=z.cadre_quartier(p,cible,cible,1./60.,4.1)
				if i:
					var d=prev.distance_to(r[0])
					if d>pire:
						pire=d
						ou=[p,angle,prev,r[0]]
					if d>.32:err+=1
				prev=r[0]
	print("Sauts ",err," max ",pire," ",ou)
	quit(int(err>0))
