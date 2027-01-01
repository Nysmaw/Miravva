extends SceneTree
var h
var mur
var erreurs=0
func _initialize():run.call_deferred()

func erreur(message):
	erreurs+=1
	print("Échec : ",message)

func suivre(nom,points):
	h.position=points[0]+Vector3.UP*.09
	for i in 12:
		h.velocity=Vector3.DOWN*4
		h.move_and_slide()
	for but in points:
		for i in 600:
			var dir=(but-h.position).slide(Vector3.UP)
			if dir.length()<.10 and absf(h.position.y-but.y)<.22:break
			if i==599 or absf(h.position.y-but.y)>3.:
				erreur([nom,h.position,but])
				return
			h.velocity=dir.normalized()*5.3+Vector3.DOWN*.4
			h.move_and_slide()
	print(nom," OK ",h.position)

func run():
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	h=v.get_node("Socle/Heros")
	mur=v.get_node("Muraille")
	v.get_node("Socle").set_physics_process(false)
	v.get_node("Socle").set_process(false)
	await physics_frame
	await physics_frame
	print(mur.triangles," triangles")
	if mur.triangles>20000:erreur("budget")
	print(mur.paysage," triangles de paysage")
	if mur.paysage<=0 or mur.paysage>2000:erreur("budget paysage")
	for groupe in [mur.plan.tours_portes,mur.plan.tours_eau]:
		for tour in groupe.values():
			var p=mur.point(tour.centre)+Vector3.UP*7.6
			var cible=p+Vector3.UP*1.36
			for zoom in [4.1,9.5]:
				for k in 24:
					var bras=Vector3(0,2.,4.).normalized().rotated(Vector3.UP,k*PI/12.)*zoom
					var oeil=v.get_node("Socle").passage.cadre(p,cible+bras,cible,.016)[0]
					var rayon=PhysicsRayQueryParameters3D.create(cible,oeil,4)
					if h.get_world_3d().direct_space_state.intersect_ray(rayon):
						erreur(["caméra tour",p,oeil])
	for i in mur.montees.size():
		var trajet=mur.montees[i].duplicate()
		var zone=v.get_node("Socle").passage
		for p in trajet:
			for k in 12:
				var bras=Vector3(0,2.,4.).rotated(Vector3.UP,k*PI/6.)
				var cible=p+Vector3.UP*1.36
				var oeil=zone.cadre(p,cible+bras,cible,.016)[0]
				var rayon=PhysicsRayQueryParameters3D.create(cible,oeil,4)
				if h.get_world_3d().direct_space_state.intersect_ray(rayon):
					erreur(["caméra",p,oeil])
		suivre("montée "+str(i),trajet)
		trajet.reverse()
		suivre("descente "+str(i),trajet)
	var chemin=[mur.point(mur.plan.tours_portes.ouest_nord.centre)]
	for ligne in mur.traces:chemin.append_array(ligne)
	chemin.append(mur.point(mur.plan.tours_portes.est_nord.centre))
	for i in chemin.size():chemin[i]+=Vector3.UP*7.6
	suivre("ouest-est",chemin)
	chemin.reverse()
	suivre("est-ouest",chemin)
	var espace=h.get_world_3d().direct_space_state
	var vus={}
	for i in range(1,chemin.size()):
		var a=chemin[i-1]
		var b=chemin[i]
		var dist=a.distance_to(b)
		if dist<.1:continue
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=BoxShape3D.new()
		q.shape.size=Vector3(2.58,3.7,dist)
		q.transform=Transform3D(Basis.looking_at(b-a), (a+b)*.5-Vector3.UP*3.1)
		q.exclude=[mur.corps.get_rid(),mur.gardes.get_rid(),h.get_rid(),v.get_node("Place/Ouvrages").get_rid()]
		q.collision_mask=1
		for e in espace.intersect_shape(q):
			var cle=str(e.collider.get_path())+str(e.shape)
			if not vus.has(cle):erreur([cle,a,b])
			vus[cle]=1
		var n=ceili(dist/.6)
		for j in n:
			for s in [-1,1]:
				var p=a.lerp(b,float(j)/n)
				h.position=p+Vector3.UP*.02
				for f in 46:
					h.velocity=a.direction_to(b).cross(Vector3.UP)*s*5.3+Vector3.DOWN
					h.move_and_slide()
					if h.position.y<7.32 and not h.is_on_floor():
						erreur(["chute",p,h.position])
						break
	for nom in mur.plan.tours_eau:
		var tour=mur.plan.tours_eau[nom]
		var d=mur.point(tour.sens_barque).normalized()
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=BoxShape3D.new()
		q.shape.size=Vector3(2.598,3.19,.12)
		q.transform=Transform3D(Basis(Vector3.UP,atan2(d.x,d.z)),mur.point(tour.centre)+Vector3.UP*.60-d*4.4)
		q.motion=d*8.8
		q.collision_mask=1
		var taux=espace.cast_motion(q)[0]
		if taux<1. or espace.intersect_shape(q).size():erreur([nom,taux])
		else:print(nom," OK")
	quit(1 if erreurs else 0)
