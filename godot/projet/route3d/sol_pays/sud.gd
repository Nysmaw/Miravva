extends "res://route3d/route.gd"
const CENTRE=-134.
const NORD=278.
var terre=preload("relief.gd").new()
var trajet=Curve2D.new()
var sources
var volumes=[]
var maison_b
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
# Le masque de terrain s'arrête aux culées du continent. Dans la scène
# du pays, les deux marcheurs doivent pouvoir rejoindre les vrais vantaux.
var seuils={}
var tabliers=[]
func installer_acces(rempart):
	for nom in rempart.plan.portes:
		var pose=rempart.seuil(nom)
		var p=terre.local([pose.origin.x,pose.origin.z])
		var axe=Vector2(-pose.basis.z.x,pose.basis.z.z)
		seuils[nom]=[p,axe]
		var ligne=terre.plan.ponts_ville[nom] if nom!="sud" else [[-2,90.3],[-2,98.]]
		var a=terre.local(ligne[0])
		var b=terre.local(ligne[1])
		tabliers.append([a,a.direction_to(b),a.distance_to(b),p,axe,nom=="sud"])
	# La chaussée déjà livrée dans le décor s'arrête à s=-2.
	var lot=Lot.new()
	var debut=seuils.sud[0].y-.2
	var longueur=-1.98-debut
	boite(lot,Vector3(0,-.39,-debut-longueur*.5),Vector3(4.6,1.,longueur),Color("ffe6bb"))
	for cote in [-1,1]:
		boite(lot,Vector3(2.17*cote,.49,-debut-longueur*.5),Vector3(.36,.76,longueur),Color("dfb582"))
	lot.installer(self,roc)

func sur_pont(q) -> Array:
	if q.y>3.:return []
	for t in tabliers:
		var delta=q-t[0]
		var u=delta.dot(t[1])
		if u<-.25 or u>t[2]+.35 or absf(delta.cross(t[1]))>2.65:continue
		return t
	return []

func hauteur(x:float,s:float)->float:
	var q=Vector2(x,s)
	var t=sur_pont(q)
	if not t.is_empty():
		var u=clampf((q-t[0]).dot(t[1])/t[2],0.,1.)
		return maxf(terre.altitude(x,s),.12 if t[5] else .02+4.2*u*(1.-u))
	var y=terre.altitude(x,s)
	if absf(x)<2.06 and absf(s-90.)<=8.:
		return maxf(y,tablier(clampf(s,83.,97.)))
	if absf(x)<2.3 and s<2. and s>=-8.:return maxf(y,.13)
	return maison_b.hauteur(q,y) if maison_b!=null else y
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
	installer_acces(rempart)
	var b=preload("maison_b.gd").new()
	b.installer(self)
	maison_b=b
	sonde_mur.shape=SphereShape3D.new()
	sonde_mur.shape.radius=.2
	sonde_mur.collision_mask=4
	sources=preload("vapeur.gd").new(self)
	var ecluses=preload("ecluses.gd").new()
	add_child(ecluses)
	ecluses.installer(self)
	for n in paysage.get_children():
		if n.visibility_range_end==0.:n.visibility_range_end=121.
		if n.visibility_range_end>60.:n.visibility_range_end_margin=4.
		elif n.visibility_range_end_margin==0.:
			n.visibility_range_end+=2.
			n.visibility_range_end_margin=2.
func placer(s):
	if s<=0.:s=seuils.sud[0].y+3.1
	super(s)
func libre(a,b):
	return (maison_b==null or maison_b.passage(a,b)) and super(a,b)
func permis(q):
	if maison_b!=null and not maison_b.libre(q):return false
	var t=sur_pont(q)
	if not t.is_empty():
		if (q-t[3]).dot(t[4])<.48:return false
		if (q-t[0]).dot(t[1])<t[2]-.1:
			return absf((q-t[0]).cross(t[1]))<1.6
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

func _sol_appui(p: Vector3) -> Vector2:
	var q=Vector2(p.x,-p.z)
	var y=hauteur(q.x,q.y)
	if not sur_pont(q).is_empty() or (absf(q.x)<2.06 and absf(q.y-90.)<8.):
		return Vector2(Appuis.Sol.AUCUN,y)
	# Même carte de distance et même seuil moyen que terre.gdshader.
	var uv=terre.uv(q.x,q.y)
	var x=clampi(floori(uv.x),0,terre.NX-2)
	var z=clampi(floori(uv.y),0,terre.NZ-2)
	var i=x+z*terre.NX
	var a=lerpf(terre.tex[i],terre.tex[i+1],uv.x-x)
	var b=lerpf(terre.tex[i+terre.NX],terre.tex[i+terre.NX+1],uv.x-x)
	var distance=lerpf(a,b,uv.y-z)*12./255.
	return Vector2(Appuis.Sol.TERRE if distance<2.45 else Appuis.Sol.HERBE,y)
