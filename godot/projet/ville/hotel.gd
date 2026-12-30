@tool
extends Node3D
# Repère de façade : +Z vers la fontaine, +X vers le nord.
const Lots=preload("res://ville/academie_lots.gd")
const IVOIRE=Color("ffebc8")
const PIERRE=Color("ecc18e")
const SABLE=Color("c68a59")
const OMBRE=Color("74453c")
const MER=Color("0956bb")
const NUIT=Color("123459")
const OR=Color("ffbd51")
const CUIVRE=Color("d36c3d")
var m:=Lots.new()

func _ready():
	if has_node("Pierre"): return
	m.arches(20)
	m.tour("Pavillon",[Vector2(.707,0),Vector2(.34,.84),Vector2(.29,1)],4)
	m.tour("Disque",[Vector2(.5,0),Vector2(.5,.94),Vector2(.48,1),Vector2(0,1)],40)
	# Deux ailes en retrait.
	for s in [-1,1]:
		var x:float=s*3.59
		bloc(x,2.95,-.91,3.16,5.9,4.84,PIERRE)
		solide(Vector3(x,2.94,-.91),Vector3(3.16,5.9,4.84))
		for y in [.24,.61,2.97,5.47,5.84]:
			bloc(x,y,-.91,3.36,.18,5.06,IVOIRE)
			bloc(x,y-.13,-.91,3.32,.08,4.99,SABLE)
		for y in [2.05,4.53]:
			for dx in [-.69,.69]:
				baie(x+dx,y,1.52,.46)
		for t in [-1.34,1.34]:
			bloc(x+t,2.98,1.535,.23,5.26,.24,IVOIRE)
		m.origine=Vector3(x+s*1.59,0,-.91)
		m.rotation=Basis(Vector3.UP,s*PI/2)
		for y in [2.05,4.53]:
			for dx in [-1.46,0,1.46]: baie(dx,y,0,.47)
		m.rotation=Basis.IDENTITY
		m.origine=Vector3.ZERO
		bloc(x,6,-.91,3.58,.18,5.35,NUIT)
		m.pose(Vector3(x,6.08,-.91),Vector3.ONE,MER,"Pavillon",Basis(Vector3.UP,PI/4).scaled(Vector3(3.62,1.89,5.35)))
		bloc(x,7.99,-.91,1.53,.1,2.22,MER)
		bloc(x,8.06,-.91,1.42,.09,2.14,OR)
	bloc(0,3.66,-.59,4.32,7.32,5.56,IVOIRE)
	solide(Vector3(0,3.66,-.59),Vector3(4.32,7.32,5.56))
	for y in [.41,4.48,6.76,7.18]:
		bloc(0,y,-.59,4.61,.21,5.85,PIERRE)
		bloc(0,y-.14,-.59,4.48,.08,5.75,SABLE)
	bloc(0,7.38,-.59,4.72,.21,5.96,MER)
	portail()
	coupole()
	m.termine(self)

func bloc(x,y,z,w,h,d,c):
	m.pose(Vector3(x,y,z),Vector3(w,h,d),c)

func solide(p:Vector3,taille:Vector3,angle:=0.):
	var corps:=StaticBody3D.new()
	corps.collision_layer=3
	add_child(corps)
	var forme:=CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=taille
	forme.position=p
	forme.rotation.x=angle
	corps.add_child(forme)

func baie(x,y,z,r):
	m.pose(Vector3(x,y,z+.03),Vector3(r,r*1.22,.11),NUIT,"Baie")
	m.pose(Vector3(x,y,z+.1),Vector3(r,r*1.22,.15),IVOIRE,"Moulure")
	for s in [-1,1]:
		bloc(x+s*r*1.06,y-r*1.13,z+.103,.097,r*2.35,.17,IVOIRE)
		bloc(x+s*r*.47,y-r*.87,z+.092,.35,r*1.52,.02,Color("3b829c"))
	bloc(x,y-r*.62,z+.121,.058,r*3.1,.05,PIERRE)
	bloc(x,y,z+.125,2*r,.07,.07,OR)
	bloc(x,y-r*2.34,z+.09,r*2.58,.14,.34,IVOIRE)

func portail():
	# Le palier et la pente épousent la largeur des trois marches.
	bloc(0,.24,2.62,4.52,.48,1.04,PIERRE)
	solide(Vector3(0,.24,2.62),Vector3(4.52,.48,1.04))
	for j in 3:
		bloc(0,.08*(3-j),3.29+j*.31,4.52,.16*(3-j),.31,IVOIRE)
		bloc(0,.16*(3-j)-.095,3.45+j*.31,4.52,.083,.012,SABLE)
	solide(Vector3(0,.194,3.585),Vector3(4.52,.10,1.09),atan2(.48,.93))
	m.pose(Vector3(0,2.83,2.22),Vector3(1.23,1.24,.14),OMBRE,"Baie")
	m.pose(Vector3(0,2.83,2.33),Vector3(1.23,1.24,.24),PIERRE,"Moulure")
	solide(Vector3(0,1.9,2.27),Vector3(2.4,3.8,.17))
	for i in 12:
		var x:float=(i-5.5)*.199
		var h:=2.35+sqrt(1.43-x*x)
		bloc(x,.48+h/2,2.31,.193,h,.09,Color("98442a") if i%2 else Color("ad5934"))
	for s in [-1,1]:
		for y in [1.01,2.46]:
			bloc(.61*s,y,2.38,1.17,.102,.069,NUIT)
		bloc(.16*s,1.78,2.41,.092,.35,.08,OR)
		solide(Vector3(1.84*s,2.41,2.27),Vector3(.46,3.78,.47))
		for j in 7:
			bloc(1.84*s,.81+.54*j,2.27,.46,.526,.47,PIERRE)
		for y in [.67,4.18]:
			bloc(1.84*s,y,2.28,.6,.28,.59,IVOIRE)
		bloc(s*1.84,5.53,2.24,.26,2.1,.24,PIERRE)
		bloc(s*1.84,2.48,2.62,.24,.46,.24,OR)
		for y in [2.19,2.77]:
			bloc(s*1.84,y,2.62,.33,.13,.33,NUIT)
	# Médaillon émaillé et goutte en relief.
	for anneau in [[2.24,1.98,SABLE],[2.30,1.84,OR],[2.35,1.69,NUIT],[2.38,1.53,MER]]:
		m.pose(Vector3(0,5.62,anneau[0]),Vector3(anneau[1],.085,anneau[1]),anneau[2],"Disque",Basis(Vector3.RIGHT,PI/2))
	var goutte:=PackedVector2Array([Vector2(0,.66),Vector2(-.34,.08)])
	for i in 21:
		goutte.append(Vector2(0,-.126)+Vector2.from_angle(PI*.84+i*1.32*PI/20)*.4)
	m.prisme("Embleme",goutte)
	m.pose(Vector3(0,5.62,2.51),Vector3(.99,.99,.09),IVOIRE,"Embleme")

func coupole():
	var centre:=Vector3(0,7.48,-.48)
	m.pose(centre,Vector3(4.24,.81,4.24),PIERRE,"Disque")
	for j in 20:
		var r:=Basis(Vector3.UP,TAU*j/20)
		m.pose(centre+r.z*2.11+Vector3.UP*.39,Vector3(.32,.54,.07),NUIT,"Pierre",r)
	var profil:=[Vector2(2.26,0),Vector2(2.26,.17)]
	for j in 15:
		var t:=j*PI/32
		profil.append(Vector2(2.17*cos(t),.18+2.35*sin(t)))
	m.tour("Cuivre",profil,56)
	centre.y=8.24
	m.pose(centre,Vector3.ONE,CUIVRE,"Cuivre")
	for j in 16:
		var d:=Vector3.BACK.rotated(Vector3.UP,j*TAU/16)
		for k in range(1,profil.size()-1):
			var a:Vector2=profil[k]
			var b:Vector2=profil[k+1]
			m.tige(centre+d*a.x+Vector3.UP*a.y,centre+d*b.x+Vector3.UP*b.y,.064,OR)
	m.pose(centre+Vector3.UP*2.45,Vector3(1.02,.16,1.02),OR,"Disque")
	m.pose(centre+Vector3.UP*2.59,Vector3(.74,.67,.74),NUIT,"Disque")
	for j in 8:
		var p:=centre+Vector3.BACK.rotated(Vector3.UP,j*PI/4)*.38
		m.tige(p+Vector3.UP*2.56,p+Vector3.UP*3.26,.088,IVOIRE)
	m.tour("Fleche",[Vector2(.59,0),Vector2(.45,.22),Vector2(.063,.65),Vector2(0,.95)],16)
	m.pose(centre+Vector3.UP*3.24,Vector3.ONE,CUIVRE,"Fleche")
