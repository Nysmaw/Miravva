extends StaticBody3D
# Repère de ChezToi. +Z donne sur la ruelle, +X sur le rempart.
const M=preload("res://ville/palais/modele.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const VERT=Color("246b66")

func obstacle(p,t):
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=t
	c.position=p
	add_child(c)

func muret(m,a,b):
	var t=(b-a).abs()
	var p=(a+b)*.5
	var ep=Vector3(.23,0,.23)
	m.bloc(p+Y*.29,t+ep+Y*.58,M.SABLE,Basis.IDENTITY,M.PIERRE)
	m.bloc(p+Y*.63,t+ep*1.35+Y*.1,M.CRAIE,Basis.IDENTITY,M.PIERRE)
	obstacle(p+Y*.34,t+ep*1.35+Y*.68)

func _ready():
	collision_layer=3
	var m=M.new(true)
	var a=Vector3(-4.83,0,1.52)
	var b=Vector3(-1.96,0,1.52)
	muret(m,a,b)
	muret(m,Vector3(-4.83,0,-1.63),Vector3(-4.83,0,-3.82))
	muret(m,Vector3(-4.83,0,-3.82),Vector3(5.25,0,-3.82))
	muret(m,Vector3(5.25,0,-3.82),Vector3(5.25,0,1.52))
	muret(m,Vector3(5.25,0,1.52),Vector3(4.79,0,1.52))
	muret(m,Vector3(1.96,0,1.52),Vector3(3.05,0,1.52))
	# Portillon ouvert contre le retour, sans battant dans le chemin.
	for x in [3.05,4.79]:
		var p=Vector3(x,0,1.52)
		m.bloc(p+Y*.53,Vector3(.3,1.06,.3),M.CRAIE,Basis.IDENTITY,M.PIERRE)
		m.bloc(p+Y*1.1,Vector3(.38,.09,.38),M.SABLE,Basis.IDENTITY,M.PIERRE)
		obstacle(p+Y*.56,Vector3(.32,1.12,.32))
	for i in 10:
		var h=.79+.16*sin(PI*i/9.)
		m.bloc(Vector3(4.79,.09+h/2.,1.26-.14*i),Vector3(.08,h,.116),VERT)
	for y in [.28,.74]:m.bloc(Vector3(4.74,y,.63),Vector3(.058,.09,1.4),M.BRUN)
	obstacle(Vector3(4.79,.52,.63),Vector3(.14,1.04,1.4))
	var banc=Vector3(3.43,0,-3.14)
	for s in [-1,1]:
		m.bloc(banc+X*.76*s+Y*.2,Vector3(.15,.4,.48),M.CRAIE,Basis.IDENTITY,M.PIERRE)
		m.bloc(banc+X*.76*s-Z*.23+Y*.63,Vector3(.08,.64,.08),M.BRUN)
	for i in 3:
		m.bloc(banc+Y*.45+Z*(i-1)*.18,Vector3(1.97,.09,.166),M.TECK)
		m.bloc(banc+Y*(.63+i*.13)-Z*.21,Vector3(1.97,.11,.07),M.CHENE)
	obstacle(banc+Y*.47,Vector3(1.97,.94,.55))
	for i in 10:m.bouquet(a.lerp(b,(i+.5)/10.)+Y*.79,i,i%3!=0)
	for p in [Vector3(-3.23,0,-3.41),Vector3(.45,0,-3.41),Vector3(2.46,0,1.52)]:
		var haut=.68 if p.z>0 else 0.
		m.bloc(p+Y*(haut+.14),Vector3(1.02,.28,.34),M.TECK)
		for i in 4:m.bouquet(p+Y*(haut+.4)+X*(i-1.5)*.24,i,p.x<1.)
		if haut==0.:obstacle(p+Y*.14,Vector3(1.02,.28,.34))
	var lot=MeshInstance3D.new()
	lot.mesh=m.finir()
	lot.material_override=preload("res://ville/palais/chaux.tres")
	add_child(lot)
	var gazon=M.new(false)
	for bande in [[-4.68,5.1,-3.66,-1.86],[1.86,5.1,-1.86,1.36],[-4.68,-1.86,-1.86,1.36]]:
		var x=bande[0]
		var z=bande[2]
		gazon.face(Vector3(x,.015,z),Vector3(x,.015,bande[3]),Vector3(bande[1],.015,bande[3]),Vector3(bande[1],.015,z),M.CRAIE)
	var herbe=MeshInstance3D.new()
	herbe.mesh=gazon.finir()
	var mat=$"../../Place".pavage.duplicate()
	mat.set_shader_parameter("prairie",true)
	mat.set_shader_parameter("chemins",null)
	herbe.material_override=mat
	herbe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(herbe)
