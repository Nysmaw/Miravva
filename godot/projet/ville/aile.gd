extends StaticBody3D
## Aile de la Taverne. Les deux bouches du passage sont décalées dans le plan.
const F=preload("res://ville/jardin/facades.gd")
const M=F.M
const Y=Vector3.UP
const H=5.65
const VIDE=3.3
const CREPI=Color("f5bb82")
const VOLETS=Color("297787")
const A=Vector3(-52.7,0,21)
const B=Vector3(-48.2,0,20.5)
const C=Vector3(-44.9,0,28.5)
const D=Vector3(-48.1,0,30)
const E=Vector3(-49.18,0,28.17)
const R=Vector3(-47.1,0,23.2)
const S=Vector3(-46,0,25.9)
const J=Vector3(-51.5,0,23.45)
const K=Vector3(-50.15,0,26.2)

func volume(pol,bas,haut):
	var points=PackedVector3Array()
	for p in pol:
		points.append(p+Y*bas)
		points.append(p+Y*haut)
	var c=CollisionShape3D.new()
	var forme=ConvexPolygonShape3D.new()
	forme.points=points
	c.shape=forme
	add_child(c)

func cadre(a,b):
	var x=a.direction_to(b)
	return Basis(x,Y,x.cross(Y))

func travee(m,t,a,b):
	var r=cadre(a,b)
	var p=(a+b)*.5
	m.face(a,b,b+Y*H,a+Y*H,CREPI,4)
	m.poutre(a+Y*.18,b+Y*.18,.19,M.CRAIE,.36,2)
	m.fenetre(p+Y*1.52,r,.4,false,VOLETS)
	m.fenetre(p+Y*4.38,r,.42,true,VOLETS)
	t.jardiniere(p+Y*3.54,r,false)

func enseigne(m):
	var r=cadre(S,R)
	var p=(R+S)*.5+Y*4.31
	m.bloc(p+r.z*.16,Vector3(3.13,.77,.23),M.BRUN,r)
	for s in [-1,1]:
		m.bloc(p+Y*s*.316+r.z*.285,Vector3(3.03,.04,.04),M.MIEL,r)
		m.bloc(p+r.x*s*1.48+r.z*.285,Vector3(.04,.64,.04),M.MIEL,r)
	var texte=Label3D.new()
	texte.text="Au Bateau en Retard"
	texte.font_size=64
	texte.pixel_size=.00445
	texte.outline_size=3
	texte.modulate=Color("ffe5a1")
	texte.double_sided=false
	texte.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	texte.transform=Transform3D(r,p+r.z*.302)
	add_child(texte)

func _ready():
	collision_layer=7
	volume([A,B,R,J],0,H)
	volume([S,C,D,E,K],0,H)
	volume([J,R,S,K],VIDE,H)
	var m=M.new(true)
	var t=preload("res://ville/angles/modele.gd").new(true)
	for paire in [[R,B],[C,S],[A,J],[K,E]]:
		travee(m,t,paire[0],paire[1])
	for paire in [[B,A],[D,C],[E,D]]:
		var a=paire[0]
		var b=paire[1]
		m.face(a,b,b+Y*H,a+Y*H,CREPI,4)
	for paire in [[S,R],[J,K]]:
		var a=paire[0]
		var b=paire[1]
		m.face(a+Y*VIDE,b+Y*VIDE,b+Y*H,a+Y*H,CREPI,4)
		m.poutre(a+Y*3.41,b+Y*3.41,.25,M.CRAIE,.22,2)
		for p in paire:
			m.bloc(p+Y*1.65,Vector3(.21,3.3,.24),M.CRAIE,cadre(a,b),2)
	m.fenetre((J+K)*.5+Y*4.38,cadre(J,K),.43,true,VOLETS)
	for paire in [[J,R],[S,K]]:
		var a=paire[0]
		var b=paire[1]
		m.face(a,b,b+Y*VIDE,a+Y*VIDE,M.CRAIE,2)
	m.face(R+Y*VIDE,S+Y*VIDE,K+Y*VIDE,J+Y*VIDE,M.CHENE)
	enseigne(m)
	for s in [-1,1]:
		t.lanterne((R+S)*.5+Y*4.31+cadre(S,R).x*s*1.84,cadre(S,R))
	var sommet=Vector3(-48.92,6.5,24.83)
	var contour=[A,B,C,D,E,A]
	for i in 5:
		var a=contour[i]+Y*H
		var b=contour[i+1]+Y*H
		m.bouchon(b,a,sommet,M.COBALT,1 if i%2 else 6)
		m.poutre(a,sommet,.103,M.BLEU)
		m.poutre(a,b,.24,M.CRAIE,.17,2)
		m.poutre(a-Y*.17,b-Y*.17,.19,M.BRUN,.1)
	var lot=SurfaceTool.new()
	lot.append_from(m.finir(),0,Transform3D.IDENTITY)
	lot.append_from(t.finir(),0,Transform3D.IDENTITY)
	var dessin=MeshInstance3D.new()
	dessin.name="Proche"
	dessin.mesh=lot.commit()
	dessin.material_override=F.MAT
	add_child(dessin)
