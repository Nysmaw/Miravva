extends SceneTree
# Maison de l'éclusier : tour complet, passage sous la treille, murs pleins, route libre et caméra dehors.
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
	m=h.find_child("MaisonEclusier",true,false)
	var tour=[]
	for q in [Vector3(-.58,0,2.9),Vector3(-1.1,0,3.6),Vector3(-3,0,3.8),Vector3(-5,0,2.9),Vector3(-4.95,0,0),Vector3(-3.6,0,-2.5),Vector3(0,0,-2.5),Vector3(3.3,0,-2.3),Vector3(3.3,0,2.8),Vector3(-.58,0,2.9)]:tour.append(sol(q))
	trajet("tour",tour)
	tour.reverse()
	trajet("tour inverse",tour)
	trajet("sous la treille",[sol(Vector3(-3,0,4)),sol(Vector3(-3,0,2.9)),sol(Vector3(-3.85,0,2.6)),sol(Vector3(-3.9,0,1.9)),sol(Vector3(-4.9,0,2.1))])
	for q in [[Vector3(.6,0,5),Vector3(0,0,0)],[Vector3(0,0,-5),Vector3(0,0,0)],[Vector3(6,0,0),Vector3(0,0,0)],[Vector3(-6,0,0),Vector3(0,0,0)]]:
		var fin=marcher(sol(q[0]),sol(q[1]))
		var l=m.to_local(Vector3(fin.x,m.position.y,-fin.y))
		verifie(absf(l.x)>2.5 or absf(l.z)>1.6,"mur traversé "+str(l))
	var route=[]
	for p in h.terre.plan.routes.ouest:
		if Vector2(p[0]+309,p[1]+115).length()<45:route.append(h.terre.local(p))
	trajet("route",route)
	for a in 12:
		var q=sol(Vector3(-.5,0,2.9))
		h.amie.position=h.pos(q.x,q.y)
		h.cmd.yaw=a*TAU/12
		h.cadrer()
		var l=m.to_local(h.cam.position)
		verifie(l.y>3.6 or absf(l.x+.12)>2.6 or absf(l.z)>1.55,"caméra dans la maison "+str(l))
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
