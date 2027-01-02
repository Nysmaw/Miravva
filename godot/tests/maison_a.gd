extends SceneTree
# Hameau des Écluses : tour de chaque maison, treille, murs pleins, route libre et caméra dehors.
var h
var m
var erreurs=0
func _initialize():run.call_deferred()
func verifie(ok,texte):
	if ok:return
	erreurs+=1
	print("ÉCHEC ",texte)
func sol(q):
	var p=m.to_global(q)
	return Vector2(p.x,-p.z)
# Avance par pas de 10 cm comme le joueur. Rend le dernier point atteint.
func marcher(a,b):
	var p=h.pos(a.x,a.y)
	for i in 900:
		var d=b-h.distance_sol(p)
		if d.length()<.12:break
		var q=h.distance_sol(p)+d.normalized()*minf(.1,d.length())
		var suivant=h.borne(h.pos(q.x,q.y),p)
		if suivant.distance_to(p)<.002:break
		p=suivant
	return h.distance_sol(p)
func trajet(nom,points):
	for i in range(1,points.size()):
		var fin=marcher(points[i-1],points[i])
		verifie(fin.distance_to(points[i])<.2,nom+" étape "+str(i)+" arrêt "+str(fin)+" au lieu de "+str(points[i]))
func run():
	h=load("res://route3d/voyage.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	for d in h.find_child("MaisonEclusier",true,false).get_parent().MAISONS:
		m=h.find_child(d.nom,true,false)
		var mur=m.obstacles[0]
		var cadre=Rect2(mur[0].x,mur[0].z,0,0)
		for o in m.obstacles:cadre=cadre.merge(Rect2(o[0].x-o[1].x*.5,o[0].z-o[1].z*.5,o[1].x,o[1].z))
		cadre=cadre.grow(.75)
		var tour=[]
		for q in [Vector2(0,1),Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
			var p=cadre.position+cadre.size*q
			tour.append(sol(Vector3(p.x,0,p.y)))
		trajet(d.nom+" tour",tour)
		tour.reverse()
		trajet(d.nom+" tour inverse",tour)
		for q in [Vector3(0,0,6),Vector3(0,0,-6),Vector3(7,0,0),Vector3(-7,0,0)]:
			var fin=marcher(sol(mur[0]*Vector3(1,0,1)+q),sol(mur[0]*Vector3(1,0,1)))
			var l=m.to_local(Vector3(fin.x,m.position.y,-fin.y))-mur[0]
			verifie(absf(l.x)>mur[1].x*.5 or absf(l.z)>mur[1].z*.5,d.nom+" mur traversé "+str(l))
		for a in 12:
			var q=sol(Vector3(m.obstacles[1][0].x,0,3.))
			h.amie.position=h.pos(q.x,q.y)
			h.cmd.yaw=a*TAU/12
			h.cadrer()
			var l=m.to_local(h.cam.position)-mur[0]
			verifie(l.y>1.8 or absf(l.x)>mur[1].x*.5 or absf(l.z)>mur[1].z*.5-.05,d.nom+" caméra dans la maison "+str(l))
	m=h.find_child("MaisonEclusier",true,false)
	trajet("sous la treille",[sol(Vector3(-3,0,4)),sol(Vector3(-3,0,2.9)),sol(Vector3(-3.85,0,2.6)),sol(Vector3(-3.9,0,1.9)),sol(Vector3(-4.9,0,2.1))])
	var route=[]
	for p in h.terre.plan.routes.ouest:
		if Vector2(p[0]+309,p[1]+115).length()<45:route.append(h.terre.local(p))
	trajet("route",route)
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
