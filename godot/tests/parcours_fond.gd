extends SceneTree
var s
var m
var erreurs=0
var bascules=0
var cout_max=0
func _initialize():run.call_deferred()

func suivre(nom,points):
	var h=s.heros
	h.position=points[0]+Vector3.UP*.09
	h.reset_physics_interpolation()
	s.cible=Vector3.ZERO
	for i in 12:
		h.velocity=Vector3.DOWN*4
		h.move_and_slide()
	var precedent=-1
	var pas=0
	for but in points:
		for i in 600:
			var dir=(but-h.position).slide(Vector3.UP)
			if dir.length()<.10 and absf(h.position.y-but.y)<.22:break
			if i==599 or absf(h.position.y-but.y)>3.:
				print("Bloqué ",nom,h.position,but)
				erreurs+=1
				return
			h.velocity=dir.normalized()*5.3+Vector3.DOWN*.4
			h.move_and_slide()
			s.cmd.yaw=atan2(-dir.x,-dir.z)
			s._process(1./60.)
			s.passage.actualiser(h.position)
			var debut=Time.get_ticks_usec()
			m._process(1./60.)
			cout_max=maxi(cout_max,Time.get_ticks_usec()-debut)
			if precedent!=m.fond.masque:
				if precedent>=0:
					bascules+=1
					if pas<4:print("Transition rapprochée ",h.position," ",pas)
				pas=0
				precedent=m.fond.masque
				for groupe in m.fond.groupes:
					for lot in m.fond.groupes[groupe]:
						var masque=bool(groupe&precedent or lot[2]&m.cache)
						if lot[0].layers!=(0 if masque else lot[1]):erreurs+=1
			pas+=1
	print(nom," ",h.position)

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	s=ville.get_node("Socle")
	m=ville.get_node("Masquage")
	s.set_process(false)
	s.set_physics_process(false)
	s.cmd.visible=true
	s.cam.make_current()
	physics_interpolation=false
	await physics_frame
	await physics_frame
	var mur=ville.get_node("Muraille")
	var rempart=[mur.point(mur.plan.tours_portes.ouest_nord.centre)]
	for ligne in mur.traces:rempart.append_array(ligne)
	rempart.append(mur.point(mur.plan.tours_portes.est_nord.centre))
	for i in rempart.size():rempart[i]+=Vector3.UP*7.6
	var ruelle=[]
	for p in ville.get_node("Riche").plan.ruelle.axe:ruelle.append(Vector3(p[0],0,p[1]))
	ruelle.reverse()
	ruelle.append_array([Vector3(27.8,0,33),Vector3(33.2,0,29.6),Vector3(43,0,23),Vector3(49.5,0,23)])
	var rue=[Vector3(-2,0,83),Vector3(-1,0,74),Vector3(1.8,0,63),Vector3(4.9,0,55),Vector3(7,0,47.5),Vector3(8,0,36),Vector3(6,0,24.4),Vector3(4,0,15.8),Vector3(1,0,4)]
	# Retrouver la montée de la porte ouest par son pied, indépendamment de l'ordre.
	var ouest=[]
	for montee in mur.montees:
		if montee[0].x< -70.:ouest=montee.duplicate()
	if ouest.is_empty():
		quit(1)
		return
	for trajet in [rue,ruelle,ouest,rempart]:
		suivre("aller",trajet)
		trajet.reverse()
		suivre("retour",trajet)
	s.cmd.visible=false
	m._process(.016)
	if m.fond.masque or m.cache:erreurs+=1
	print(bascules," transitions, coût maximal du filtre (µs) ",cout_max,", erreurs ",erreurs)
	quit(1 if erreurs or bascules==0 else 0)
