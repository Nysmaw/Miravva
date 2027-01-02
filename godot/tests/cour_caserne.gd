extends "../tests/iles.gd"
func run():
	ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var socle=ville.get_node("Socle")
	socle.set_physics_process(false)
	h=socle.heros
	await physics_frame
	await physics_frame
	for trajet in [
		[[1.8,63],[.1,70],[-1,74],[-2,85]],
		[[1.1,72],[7,73],[10,73.6],[12,74],[14.5,74.9],[15,77.7],[12.4,79],[7,77.8],[5.5,74]],
		[[5,65],[7,66],[9,66.8],[11.3,69.2],[11.7,71.3],[11.8,73.6],[9.1,74.4],[6,74]],
		[[9,72],[11.8,73.5],[14.8,75.1],[15.4,73.3],[15,71],[16.4,70.2]]]:
		var points=[]
		for p in trajet:points.append(Vector3(p[0],0,p[1]))
		marche("aller",points)
		points.reverse()
		marche("retour",points)
	print("Cour et accès, erreurs ",erreurs)
	quit(int(erreurs>0))
