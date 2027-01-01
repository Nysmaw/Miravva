extends "res://route3d/route.gd"
const CENTRE=-134.
const NORD=278.
var terre=preload("relief.gd").new()
var trajet=Curve2D.new()
var sources
var volumes=[]
var zones=[]
var sonde_mur=PhysicsShapeQueryParameters3D.new()
func rive(_s):return 0.
func volume(p,dimensions,angle=0.):
	var base=Transform3D(Basis(Vector3.UP,angle),p)
	volumes.append([p,base.affine_inverse(),AABB(-dimensions*.5,dimensions).grow(.19)])
func bois_xy(u,d):
	var v=trajet.sample_baked(u)
	return v+trajet.sample_baked(u-.2).direction_to(trajet.sample_baked(u+.2)).orthogonal()*d
func sentier(x):
	var ligne=terre.chemins.hameau
	for i in range(1,ligne.size()):
		if x>=ligne[i].x:return lerpf(ligne[i-1].y,ligne[i].y,clampf(inverse_lerp(ligne[i-1].x,ligne[i].x,x),0,1))
	return lerpf(ligne[-1].y,125.,smoothstep(123.,137.,-x))
func hauteur(x:float,s:float)->float:
	var y=terre.altitude(x,s)
	if absf(x)<2.06 and absf(s-90.)<=8.:
		return maxf(y,tablier(clampf(s,83.,97.)))
	if absf(x)<2.3 and s<2. and s>=-8.:return maxf(y,.13)
	return y
func fabriquer():
	rng.seed=21090
	construire()
	jardin()
	prolongement.construire()
	herbage()
	preload("hameau.gd").new(self).installer()
	for f in prolongement.fermes:
		var moulin=f.x==-119.
		var p=pos(f.x,eau(-54.)+10.2 if moulin else f.y)
		var a=0. if moulin else [.48,1.28,-.35,.86][int(absf(f.x+65.))%4]
		volume(p+Vector3.UP*2.35,Vector3(10.6 if moulin else 8.6,5.9,7.65),a)
		volume(p+Vector3.UP*5.7,Vector3(11.9 if moulin else 9.85,4.2,9.),a)
	for q in terre.chemins.sud:
		if q.y>=195. and q.y<=279.:trajet.add_point(q)
	preload("bois.gd").new(self).installer()
	preload("fort.gd").new(self).installer()
	var acces=Lot.new()
	boite(acces,Vector3(0,-.39,3),Vector3(4.6,1.,10.),Color(.78,.68,.53))
	acces.installer(self,roc)
func charger_paysage():
	if not get_tree().has_meta("paysage_sud"):get_tree().set_meta("paysage_sud",load("res://route3d/sol_pays/paysage.scn"))
	super()
	volumes=paysage.get_meta("volumes")
	add_child(terre)
	terre.installer(self)
	var rempart=preload("res://ville/muraille/rempart.gd").new()
	rempart.name="Muraille"
	rempart.pays=true
	# terre.local transforme (x,z) en (-2-x,z-96), puis pos inverse Z.
	rempart.position=Vector3(-2,0,96)
	rempart.rotation.y=PI
	add_child(rempart)
	sonde_mur.shape=SphereShape3D.new()
	sonde_mur.shape.radius=.2
	sonde_mur.collision_mask=4
	sources=preload("vapeur.gd").new(self)
	for n in paysage.get_children():
		if n.visibility_range_end==0.:n.visibility_range_end=121.
		if n.visibility_range_end>60.:n.visibility_range_end_margin=4.
		elif n.visibility_range_end_margin==0.:
			n.visibility_range_end+=2.
			n.visibility_range_end_margin=2.
func placer(s):
	if s<=0.:s=2.2
	super(s)
func permis(q):
	if absf(q.y-90.)<7.7 and absf(q.x)<2.5 and absf(q.x)>=1.54:return false
	return terre.libre(q.x,q.y)
func borne(p,avant):
	var depart=distance_sol(avant)
	var cible_pas=distance_sol(p)
	var n=maxi(1,ceili(depart.distance_to(cible_pas)/.20))
	var delta=(cible_pas-depart)/n
	for j in n:
		depart=pas_sur_sol(depart,depart+delta)
	return pos(depart.x,depart.y)
func pas_sur_sol(a,cible_pas):
	var b=glisser(a,cible_pas)
	if not permis(b):
		var x=Vector2(b.x,a.y)
		var z=Vector2(a.x,b.y)
		if permis(x) and libre(a,x) and x!=a:b=x
		elif permis(z) and libre(a,z):b=z
		else:b=a
	return b
func _process(dt):
	super(dt)
	sources.actualiser(amie.position,dt)
func cadrer():
	super()
	var p=amie.position
	terre.actualiser(distance_sol(p))
	var cible=p+Vector3.UP*1.15
	var distance=cam.position.distance_to(cible)
	for v in volumes:
		if v[0].distance_squared_to(p)>1450.:continue
		var point=v[2].intersects_segment(v[1]*cible,v[1]*cam.position)
		if point!=null:distance=minf(distance,maxf(.16,point.distance_to(v[1]*cible)-.06))
	if p.z> -4.:
		sonde_mur.transform.origin=cible
		sonde_mur.motion=cam.position-cible
		var part=get_world_3d().direct_space_state.cast_motion(sonde_mur)[0]
		distance=minf(distance,sonde_mur.motion.length()*part)
	cam.position=cible.direction_to(cam.position)*distance+cible
