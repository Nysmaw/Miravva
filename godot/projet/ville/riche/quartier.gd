extends Node3D
## Contours orientés dans le sens horaire du repère X,Z vu par dessous.
const F=preload("res://ville/jardin/facades.gd")
const M=F.M
const Y=Vector3.UP
const TEINTES=[2,1,3,5,0,4,6,0]
const PORTES=[1,1,1,3,0,1,0,-1]
const AVEUGLES=[[0],[0,2],[2],[0,1],[4],[3],[1,3],[]]
const FICHIER="res://ville/riche/quartier_riche.json"
var plan=JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
var triangles=[0,0]

func _ready():
	for numero in range(1,9):
		var donnees=plan.maisons[str(numero)]
		var pol=PackedVector2Array()
		for q in donnees.contour:pol.append(Vector2(q[0],q[1]))
		# Une demi-jointure par voisin sur les trois fentes de 20 cm.
		match numero:
			1:
				pol[0].y=32.7
				pol[1].y=32.7
			2:
				pol[2].y=32.7
				pol[3].y=32.7
				pol[0].y=38.1
				pol[1].y=38.1
			3:
				pol[2].y=38.1
				pol[3].y=38.1
			4:
				pol[1].x=20.8
				pol[2].x=20.8
			5:
				pol[0].x=20.8
				pol[4].x=20.8
			8:
				# Donner un appui au jambage ouest sans empiéter sur le passage.
				pol[1].x=axe(pol[1].y)-rayon()-.36
		construire(numero-1,pol,donnees.hauteur_y)
	# Retour maçonné entre le décroché de MaisonEst et le Patio.
	var jonction=StaticBody3D.new()
	jonction.name="Cloture"
	add_child(jonction)
	jonction.collision_layer=7
	var p=Vector3(17.65,0,58.16)
	var q=Vector3(19.25,0,58.18)
	var m=M.new(false)
	m.poutre(p+Y*1.35,q+Y*1.35,.32,M.SABLE,2.7,M.PIERRE)
	m.poutre(p+Y*2.7,q+Y*2.7,.45,M.CRAIE,.16,M.PIERRE)
	solide(jonction,PackedVector2Array([Vector2(p.x,58),Vector2(q.x,58),Vector2(q.x,58.34),Vector2(p.x,58.34)]),0.,2.8)
	lot(jonction,m.finir(),"Mur")

func lot(parent,mesh,nom):
	var dessin=MeshInstance3D.new()
	dessin.name=nom
	dessin.mesh=mesh
	dessin.material_override=F.MAT
	parent.add_child(dessin)
	return dessin

func v(p:Vector2,h:=0.):
	return Vector3(p.x,h,p.y)

func solide(parent,points,bas,h):
	var forme=ConvexPolygonShape3D.new()
	var pts=PackedVector3Array()
	for q in points:
		pts.append(v(q,bas))
		pts.append(v(q,h))
	forme.points=pts
	var c=CollisionShape3D.new()
	c.shape=forme
	parent.add_child(c)

func construire(i,pol,hauteur):
	var corps=StaticBody3D.new()
	corps.name="Maison%d"%(i+1)
	corps.collision_layer=7
	add_child(corps)
	var centre=Vector3.ZERO
	for q in pol:centre+=v(q)/pol.size()
	var base=4.5 if i==7 else 0.
	var corniche=hauteur-1.24
	solide(corps,pol,base,corniche)
	var m=M.new(false)
	if i==7:porche(corps,m,pol,base)
	var lots=SurfaceTool.new()
	var simple=SurfaceTool.new()
	var couleur=TEINTES[i]
	for k in pol.size():
		var a=v(pol[k])
		var b=v(pol[(k+1)%pol.size()])
		var u=(b-a).normalized()
		var haut=Y*corniche
		var crete=centre+Y*hauteur
		m.bouchon(a+haut,b+haut,crete,M.COBALT,1 if absf(u.x)>.7 else 6)
		m.poutre(a+haut,crete,.095,M.BLEU)
		if k in AVEUGLES[i] or a.distance_to(b)<1.86:
			m.face(a,b,b+haut,a+haut,Color(F.MURS[couleur]),4)
			continue
		var pose=Transform3D(Basis(u,Y,u.cross(Y)),(a+b)*.5+Y*base)
		if i==7:
			# Un seul étage habitable au-dessus de la voûte.
			var longueur=a.distance_to(b)
			m.face(a+Y*base,b+Y*base,b+haut,a+haut,Color(F.MURS[couleur]),4)
			for y in [base+.12,corniche-.13]:
				m.poutre(a+Y*y,b+Y*y,.25,M.CRAIE,.22,2)
			var n=3 if longueur>6. else 2 if longueur>4.5 else 1
			for j in n:
				var p=pose*Vector3(longueur*((j+.5)/n-.5),1.85,0.)
				m.fenetre(p,pose.basis,.435,true,Color(F.VOLETS[couleur]))
				if j==n/2:
					var z=pose.basis.z
					m.bloc(p+z*.3-Y*.9,Vector3(1.75,.15,.78),M.CRAIE,pose.basis,2)
					m.bloc(p+z*.65,Vector3(1.7,.09,.08),M.BRUN,pose.basis)
					for d in 9:
						m.bloc(p+z*.65-Y*.42+u*(d-4)*.20,Vector3(.048,.86,.05),M.FER,pose.basis)
					for d in [-1,1]:m.bloc(p+z*.34+u*d*.81,Vector3(.08,.09,.67),M.BRUN,pose.basis)
			continue
		var balcon=k!=PORTES[i]
		lots.append_from(F.mur(couleur,k,a.distance_to(b),corniche-base,base>0,balcon,k==PORTES[i]),0,pose)
		simple.append_from(F.mur(couleur,k,a.distance_to(b),corniche-base,base>0,balcon,k==PORTES[i],true),0,pose)
	var structure=m.finir()
	for niveau in 2:
		var outil=[lots,simple][niveau]
		outil.append_from(structure,0,Transform3D.IDENTITY)
		var dessin=lot(corps,outil.commit(),"Proche" if niveau==0 else "DeLoin")
		triangles[niveau]+=dessin.mesh.surface_get_array_index_len(0)/3
		# Même volume pour que les seuils soient franchis ensemble.
		dessin.custom_aabb=corps.get_node("Proche").mesh.get_aabb()
		if niveau==0:dessin.visibility_range_end=30.
		else:dessin.visibility_range_begin=30.

# Coupe perpendiculaire à la rue, projetée sur les deux façades à Z constant.
func pente():
	var a=plan.arche.axe_rue
	return (a[1][0]-a[0][0])/(a[1][1]-a[0][1])

func axe(z):
	var p=plan.arche.axe_rue[0]
	return p[0]+(z-p[1])*pente()

func rayon():
	return plan.arche.passage_largeur*.5*sqrt(1.+pente()*pente())

func porche(corps,m,pol,base):
	var r=rayon()
	var sommet=plan.arche.passage_haut_y
	var pied=sommet-1.2
	var nord=Vector3(axe(pol[0].y),0,pol[0].y)
	var sud=Vector3(axe(pol[1].y),0,pol[1].y)
	var x=Vector3.RIGHT
	var z=Vector3.BACK
	for s in [-1,1]:
		var cote=PackedVector2Array([pol[0 if s<0 else 3],pol[1 if s<0 else 2],Vector2(sud.x+r*s,sud.z),Vector2(nord.x+r*s,nord.z)])
		if s>0:cote.reverse()
		solide(corps,cote,0.,base)
		for j in 4:
			var a=v(cote[j])
			var b=v(cote[(j+1)%4])
			m.face(a,b,b+Y*base,a+Y*base,M.SABLE,M.PIERRE)
		for p in [nord,sud]:
			var pilier=p+x*(r+.16)*s
			m.bloc(pilier+Y*pied*.5,Vector3(.32,pied,.32),M.CRAIE,Basis.IDENTITY,2)
			for y in [.18,pied-.08]:
				m.bloc(pilier+Y*y,Vector3(.39,.21,.45),M.CRAIE,Basis.IDENTITY,2)
	for p in [sud+z*.11,nord-z*.11]:
		m.bloc(p+Y*(sommet+.21),Vector3(.42,.52,.33),M.CRAIE,Basis.IDENTITY,2)
	for j in 16:
		var t=PI*j/16
		var t2=PI*(j+1)/16
		var a=x*r*cos(t)+Y*(pied+1.2*sin(t))
		var b=x*r*cos(t2)+Y*(pied+1.2*sin(t2))
		var c=Vector3(b.x,base,0)
		var d=Vector3(a.x,base,0)
		m.face(nord+a,sud+a,sud+b,nord+b,M.CRAIE,2)
		m.face(nord+a,nord+b,nord+c,nord+d,M.SABLE,2)
		m.face(sud+b,sud+a,sud+d,sud+c,M.SABLE,2)
		for p in [sud+z*.06,nord-z*.06]:
			var decalage=x*.15*cos((t+t2)*.5)+Y*.15*sin((t+t2)*.5)
			m.poutre(p+a+decalage,p+b+decalage,.19,M.CRAIE,.31,2)
		var forme=ConvexPolygonShape3D.new()
		forme.points=PackedVector3Array([nord+a,nord+b,nord+c,nord+d,sud+a,sud+b,sud+c,sud+d])
		var collision=CollisionShape3D.new()
		collision.shape=forme
		corps.add_child(collision)
