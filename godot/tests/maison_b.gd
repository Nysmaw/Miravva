extends SceneTree
func _initialize():run.call_deferred()
func run():
	var scene=load("res://ville/port_ecume.tscn").get_state()
	for i in scene.get_node_count():
		if scene.get_node_name(i)=="MaisonCyclades":
			quit(1)
			return
	var h=load("res://route3d/voyage.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	var b=h.maison_b
	var points=[Vector2(-1.1,5.75)]
	for i in 21:
		var t=i*.05
		points.append(Vector2((b.gauche(t)+b.droite(t))*.5,5.08-3.85*t))
	points.append_array([Vector2(-3.3,1.04),Vector2(-1.42,1.04),Vector2(.65,1.13)])
	var erreurs=0
	# Vérifier le passage entre les deux maisons et le tour complet de B.
	var a_eclusier=h.find_child("MaisonLongue",true,false)
	if not a_eclusier or a_eclusier.global_position.distance_to(b.global_position)>15.0:erreurs+=1
	var tour=[Vector2(-1.1,5.75),Vector2(4,5.75),Vector2(4,-3.6),Vector2(-5.1,-3.6),Vector2(-5.1,5.75),Vector2(-1.1,5.75)]
	for sens in 2:
		var debut=b.to_global(Vector3(tour[0].x,0,tour[0].y))
		for q in tour:
			var but=b.to_global(Vector3(q.x,0,q.y))
			debut=h.borne(but,debut)
			if Vector2(debut.x-but.x,debut.z-but.z).length()>.15:
				print("Tour bloqué ",q,b.to_local(debut))
				erreurs+=1
				break
		tour.reverse()
	for trajet in ["aller","retour"]:
		var p=b.to_global(Vector3(points[0].x,0,points[0].y))
		for q in points:
			var but=b.to_global(Vector3(q.x,0,q.y))
			p=h.borne(but,p)
			if Vector2(p.x-but.x,p.z-but.z).length()>.14:
				print("Blocage ",trajet,q,b.to_local(p))
				erreurs+=1
				break
		print(trajet,b.to_local(p))
		if absf(b.to_local(p).y-(b.H if trajet=="aller" else .0))>.12:erreurs+=1
		points.reverse()
	var route=h.terre.chemins.ouest
	for i in range(1,route.size()):
		if route[i].distance_to(b.sol)>28:continue
		for sens in [1,-1]:
			var a=route[i] if sens==1 else route[i-1]
			var d=route[i-1] if sens==1 else route[i]
			if h.distance_sol(h.borne(h.pos(d.x,d.y),h.pos(a.x,a.y))).distance_to(d)>.12:
				print("route ",a,d)
				erreurs+=1
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
