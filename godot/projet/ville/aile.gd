extends StaticBody3D
## Aile de la Taverne. Passage droit, perpendiculaire à la rue, sous une voûte en pierre.
const F=preload("res://ville/jardin/facades.gd")
const M=F.M
const Y=Vector3.UP
const H=5.65
const VIDE=3.55
const PIED=2.0
const MONTEE=1.5
const CREPI=Color("f5bb82")
const VOLETS=Color("297787")
const A=Vector3(-52.7,0,21)
const B=Vector3(-48.2,0,20.5)
const C=Vector3(-44.9,0,28.5)
const D=Vector3(-48.1,0,30)
const E=Vector3(-48.81,0,27.96)
const R=Vector3(-47.506,0,22.183)
const S=Vector3(-46.286,0,25.141)
const J=Vector3(-51.342,0,23.767)
const K=Vector3(-49.929,0,26.645)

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
	m.poutre(a.lerp(b,.03)+Y*.18,b.lerp(a,.03)+Y*.18,.16,M.CRAIE,.36,2)
	m.fenetre(p+Y*1.52,r,.4,false,VOLETS)
	m.fenetre(p+Y*4.38,r,.42,true,VOLETS)
	t.jardiniere(p+Y*3.54,r,false)

func enseigne(m):
	var r=cadre(S,R)
	var p=(R+S)*.5+Y*4.55
	m.bloc(p+r.z*.16,Vector3(3.13,.77,.23),M.BRUN,r)
	for s in [-1,1]:
		m.bloc(p+Y*s*.316+r.z*.285,Vector3(3.03,.04,.04),M.MIEL,r)
		m.bloc(p+r.x*s*1.48+r.z*.285,Vector3(.04,.64,.04),M.MIEL,r)
	var texte=Label3D.new()
	texte.text="Jardin de la Taverne"
	texte.font_size=64
	texte.pixel_size=.00445
	texte.outline_size=3
	texte.modulate=Color("ffe5a1")
	texte.double_sided=false
	texte.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	texte.transform=Transform3D(r,p+r.z*.302)
	add_child(texte)

# Point du berceau, t de 0 (jambage gauche) à 1 (jambage droit).
func arc(a,b,k,n):
	var q=PI*k/n
	return a.lerp(b,.5-.5*cos(q))+Y*(PIED+MONTEE*sin(q))

func voute(m):
	var n=14
	for paire in [[S,R],[J,K]]:
		var a=paire[0]
		var b=paire[1]
		var r=cadre(a,b)
		var c=(a+b)*.5+Y*PIED
		for k in n:
			var u=arc(a,b,k,n)
			var v=arc(a,b,k+1,n)
			m.face(u,v,Vector3(v.x,H,v.z),Vector3(u.x,H,u.z),CREPI,4)
			# Claveaux en légère saillie.
			var e=r.z*.07
			var uu=u+(u-c).normalized()*.3
			var vv=v+(v-c).normalized()*.3
			m.face(u+e,v+e,vv+e,uu+e,M.CRAIE if k%2 else M.CRAIE.darkened(.09),2)
			m.face(uu,uu+e,vv+e,vv,M.CRAIE,2)
			m.face(u,v,v+e,u+e,M.CRAIE,2)
		for s in [-1,1]:
			var p=(a if s<0 else b)+r.x*s*.13
			m.bloc(p+Y*PIED*.5,Vector3(.3,PIED,.26),M.CRAIE,r,2)
			if a==J: m.bloc(p+Y*PIED,Vector3(.42,.15,.36),M.CRAIE,r,2)
	# Berceau et joues en pierre, de la rue au jardin.
	m.face(J,R,R+Y*PIED,J+Y*PIED,M.CRAIE,2)
	m.face(S,K,K+Y*PIED,S+Y*PIED,M.CRAIE,2)
	for k in n:
		var u=arc(R,S,k,n)
		var v=arc(R,S,k+1,n)
		var w=arc(J,K,k+1,n)
		var x=arc(J,K,k,n)
		m.face(u,v,w,x,M.CRAIE.darkened(.06),2)

func _ready():
	collision_layer=7
	volume([A,B,R,J],0,H)
	volume([S,C,D,E,K],0,H)
	volume([J,R,S,K],VIDE,H)
	var m=M.new(true)
	var t=preload("res://ville/angles/modele.gd").new(true)
	for paire in [[R,B],[C,S],[A,J]]:
		travee(m,t,paire[0],paire[1])
	m.poutre(K+Y*.18,E+Y*.18,.19,M.CRAIE,.36,2)
	for paire in [[B,A],[D,C],[E,D],[K,E]]:
		var a=paire[0]
		var b=paire[1]
		m.face(a,b,b+Y*H,a+Y*H,CREPI,4)
	voute(m)
	m.fenetre((J+K)*.5+Y*4.55,cadre(J,K),.43,true,VOLETS)
	enseigne(m)
	for s in [-1,1]:
		t.lanterne((R+S)*.5+Y*3.15+cadre(S,R).x*s*1.86,cadre(S,R))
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
