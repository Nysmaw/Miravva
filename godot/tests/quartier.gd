extends SceneTree

const Plan=preload("res://ville/plan.gd")
func _initialize():run.call_deferred()

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var j=ville.get_node("Socle")
	var zone=ville.get_node("Quartier").zone
	var h=j.heros
	j.set_physics_process(false)
	j.set_process(false)
	await physics_frame
	await physics_frame
	var erreurs=0
	var point=PhysicsPointQueryParameters3D.new()
	point.collision_mask=2
	for vitesse in [.8,1.]:
		for k in 2:
			var a=zone.portiques[k][0]
			var b=zone.portiques[k][1]
			var axe=(b-a).normalized()
			var p=zone.portiques[k+2]
			var route=[p[0]-(p[1]-p[0]).normalized()*1.1,a,b+axe*1.1]
			for sens in 2:
				h.position=route[0]+Vector3.UP*.01
				j.cible=h.position+Vector3.UP*1.9
				j.bras=1.
				j.vitesse=0.
				j.demande=0.
				zone.actif=-1
				var prec=Vector3.ZERO
				var saut=0.
				var touche=0
				for dest in route.slice(1):
					for i in 550:
						var d=dest-h.position
						d.y=0
						if d.length()<.1:break
						j.cmd.yaw=atan2(-d.x,-d.z)
						j.cmd.dir=Vector2(0,-vitesse)
						j._physics_process(1./60.)
						h.reset_physics_interpolation()
						j._process(1./60.)
						zone.actualiser(h.position)
						point.position=j.cam.position
						if not j.get_world_3d().direct_space_state.intersect_point(point,1).is_empty():touche+=1
						if prec!=Vector3.ZERO:saut=maxf(saut,j.cam.position.distance_to(prec))
						prec=j.cam.position
					if h.position.distance_to(dest)>.35:
						print("Blocage ",h.position," vers ",dest)
						erreurs+=1
						break
				print(k," ",sens," ",vitesse," camera ",touche," saut ",saut," zone ",zone.dedans)
				if touche or saut>.32 or zone.dedans!=(sens==0):erreurs+=1
				route.reverse()
	# Même en revenant sur ses pas dans le sas, les deux couches doivent rester visibles.
	for k in [0,1]:
		var entree=zone.portiques[k]
		for t in [1.,.75,.5,.25,0.,.25,.5,.75,1.]:
			zone.actualiser(entree[0].lerp(entree[1],t))
			if zone.dedans or not (j.cam.cull_mask & zone.CANAL):erreurs+=1
	# Arrêt et tour complet du pouce droit dans les deux passages et les ponts.
	for ligne in zone.portiques:
		h.position=ligne[0].lerp(ligne[1],.5)+Vector3.UP*.01
		h.reset_physics_interpolation()
		j.cible=h.position+Vector3.UP*1.9
		j.cmd.dir=Vector2.ZERO
		j.vitesse=0.
		zone.actif=-1
		var ancien=Vector3.ZERO
		var ecart=0.
		var bond=0.
		for i in 300:
			j.cmd.yaw=TAU*minf(1.,i/240.)
			j._process(1./60.)
			point.position=j.cam.position
			if not j.get_world_3d().direct_space_state.intersect_point(point,1).is_empty():erreurs+=1
			var axe=j.cam.global_basis.z
			ecart=maxf(ecart,absf(angle_difference(j.cmd.yaw,atan2(axe.x,axe.z))))
			if i>1:bond=maxf(bond,j.cam.position.distance_to(ancien))
			ancien=j.cam.position
		print("Rotation ",h.position," erreur en degrés ",rad_to_deg(ecart)," saut ",bond)
		if ecart>.005 or bond>.35:erreurs+=1
	var ilot=ville.get_node("Quartier")
	if ilot.plans.size()!=16 or ilot.seuils.size()!=14:erreurs+=1
	var contours=[]
	for plan in ilot.plans:
		var contour=ilot.trace(plan)
		for autre in contours:
			for partie in Geometry2D.intersect_polygons(contour,autre):
				var aire=0.
				for i in partie.size():aire+=partie[i-1].cross(partie[i])
				if absf(aire)>.02:
					print("Contact ",contours.size()," ",contours.find(autre)," ",absf(aire)*.5)
					erreurs+=1
		contours.append(contour)
	var grille=load("res://ville/detours.res")
	var ouverts=[Plan.case_de(Vector3(-25.65,0,39.68))]
	var vus={}
	while not ouverts.is_empty():
		var id=ouverts.pop_back()
		if vus.has(id) or grille.get_pixelv(id).r<.5:continue
		var p=Plan.cellule(id)
		if p.distance_to(Vector3(-36.95,0,33.15))<2.6 or p.distance_to(Vector3(-1.85,0,47.95))<2.6:continue
		vus[id]=true
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:ouverts.append(id+d)
	print("Cases accessibles ",vus.size())
	for p in ilot.seuils:
		if not vus.has(Plan.case_de(p)):
			print("Seuil inaccessible ",p)
			erreurs+=1
	print("Seuils ",ilot.seuils.size())
	for p in [Vector3(-32,0,53),Vector3(-15,0,30),Vector3(-43,0,62),Vector3(-50,0,46),Vector3(-37,0,65),Vector3(-3,0,30)]:
		var oui=vus.has(Plan.case_de(p))
		print(p,oui)
		if oui!=(p.z in [53.,30.,62.] and p.x< -10):erreurs+=1
	print("Erreurs ",erreurs)
	quit(int(erreurs>0))
