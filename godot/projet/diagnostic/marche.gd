extends RefCounted

# Coordonnées au sol. On marche avec le contrôleur normal, collisions incluses.
const ROUTE=[Vector2(-20,42),Vector2(-13,44),Vector2(-6,47.5),Vector2(1,48),
	Vector2(5.5,48),Vector2(6.6,46),Vector2(7,42),Vector2(8,36),Vector2(6,24.4),Vector2(5,19),
	Vector2(4,15.8),Vector2(3.6,8),Vector2(8,-5),Vector2(0,-6),Vector2(-3,-6),
	Vector2(-5,0),Vector2(-9,2),Vector2(-17,3),Vector2(-25,8.2),Vector2(-33.2,9.6)]
var index=1
var pas=0
var tours=[]
var pires=[]
var mesures=[]
var dernier=0
var tour=0
var fini=false
var bloque=false

func debut(s,j):
	tour=j
	pas=0
	index=1
	fini=false
	dernier=0
	mesures.clear()
	s.heros.position=Vector3(ROUTE[0].x,.02,ROUTE[0].y)
	s.heros.velocity=Vector3.ZERO
	s.heros.reset_physics_interpolation()
	s.pas=s.heros.position
	s.sur=s.pas
	s.demande=0.
	s.vitesse=0.
	s.vitesse_depart=0.
	s.sprint=false
	s.cmd.dir=Vector2.ZERO
	s.cmd.yaw=-PI/2.-.28
	s.passage.actif=-1
	s._process(.016)
	s.cam.reset_physics_interpolation()

func avancer(s,dt):
	var p=Vector2(s.heros.position.x,s.heros.position.z)
	var d=ROUTE[index]-p
	if d.length()<.14:
		index+=1
		if index==ROUTE.size():
			s.cmd.dir=Vector2.ZERO
			fini=true
			return
		d=ROUTE[index]-p
	pas+=1
	if pas>70*Engine.physics_ticks_per_second:
		bloque=true
		fini=true
		push_error("Parcours bloqué en %s vers %s"%[p,ROUTE[index]])
		return
	var angle=atan2(-d.x,-d.y)
	s.cmd.yaw=rotate_toward(s.cmd.yaw,angle,dt*1.65)
	s.cmd._repos=1.
	# Allure de marche dans les virages et sous l’arche. Course sur les lignes droites.
	var force=1. if index in [1,2,7,8,9,10,16,17,18,19] else .69
	s.cmd.dir=d.normalized().rotated(s.cmd.yaw)*force

func image(p):
	var t=Time.get_ticks_usec()
	if dernier:
		var us=t-dernier
		mesures.append(us)
		if pires.size()<5 or us>pires.back()[0]:
			pires.append([us,tour+1,p.x,p.z])
			pires.sort_custom(func(a,b):return a[0]>b[0])
			if pires.size()>5:pires.pop_back()
	dernier=t

func bilan():
	var n25=0
	var n50=0
	var pire=0
	var duree=0
	for us in mesures:
		if us>25000:n25+=1
		if us>50000:n50+=1
		pire=maxi(pire,us)
		duree+=us
	tours.append([n25,n50,pire/1000.,duree/1000000.])
	print("Marche ",tour+1," (>25, >50, max ms, s) ",tours.back()," images ",mesures.size())
