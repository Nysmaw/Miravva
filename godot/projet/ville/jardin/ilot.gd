extends Node3D
const F=preload("res://ville/jardin/facades.gd")
const M=F.M
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var socle:Node3D
const Plan=preload("res://ville/jardin/plan.gd")
const Zone=preload("res://ville/jardin/zone.gd")
var passages=[]
var seuils=[]
var zone
var plans=F.PLANS+Plan.SUD
var hauteurs=F.H+Plan.HAUTEURS
# Regrouper les décors par tronçon de quai, sans modifier la géométrie.
var lots={}
var amovible=Node3D.new()

func _ready():
	socle=$"../Socle"
	adosser($"../Populaires/Volets",7.72,-2.25)
	amovible.name="MaisonA"
	add_child(amovible)
	for i in plans.size():maison(i)
	for cle in lots:
		var parent=amovible if cle.y==99 else self
		lot(parent,lots[cle].commit(),F.MAT).layers=cle.x
	lots.clear()
	preau()
	grand_jardin()
	var port=preload("res://ville/jardin/port.gd").new()
	port.name="Port"
	get_parent().get_node("Place").add_child(port)
	port.construire(self)
	zone=Zone.new()
	add_child(zone)
	zone.installer(self,passages)
	socle.passage=zone

func boite(parent:Node,p:Vector3,t:Vector3):
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=t
	c.position=p
	parent.add_child(c)

func lot(parent:Node,mesh:Mesh,mat:Material)->MeshInstance3D:
	var piece=MeshInstance3D.new()
	piece.mesh=mesh
	piece.material_override=mat
	parent.add_child(piece)
	return piece

func preau():
	# Pignon de Volets côté place. Laisser le pavage de l'île devant les portes.
	var volets=$"../Populaires/Volets"
	var pignon=lot(self,F.mur(2,0,6.,8.25),F.MAT)
	pignon.transform=volets.transform*Transform3D(Basis(Y,PI*.5),X*2.25)
	var m=M.new(true)
	var corps=StaticBody3D.new()
	add_child(corps)
	var rng=RandomNumberGenerator.new()
	rng.seed=1804
	var centre=Vector3(-19.1,0,32.85)
	var gazon=M.new(false)
	for k in 24:
		var r=Basis(Y,TAU*k/24)
		gazon.bouchon(centre+Y*.018,centre+Y*.018+r.z*2.05,centre+Y*.018+Basis(Y,TAU*(k+1)/24).z*2.05,M.CRAIE,0)
		m.bloc(centre+r.z*2.04+Y*.043,Vector3(.533,.086,.2),M.CRAIE if k%4 else M.SABLE,r,2)
	var mat=$"../Place".pavage.duplicate()
	mat.set_shader_parameter("prairie",true)
	mat.set_shader_parameter("chemins",null)
	lot(self,gazon.finir(),mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var banc=centre+Z*1.35
	boite(corps,banc+Y*.44,Vector3(1.95,.88,.57))
	for s in [-1,1]:
		m.bloc(banc+X*.76*s+Y*.2,Vector3(.18,.4,.52),M.SABLE,Basis.IDENTITY,M.PIERRE)
		m.bloc(banc+X*.76*s+Y*.63-Z*.22,Vector3(.095,.66,.095),M.BRUN)
	for i in 3:
		m.bloc(banc+Y*.44+Z*(i-1)*.178,Vector3(1.98,.09,.16),M.TECK)
		m.bloc(banc+Y*(.64+.14*i)-Z*.164,Vector3(1.98,.12,.065),M.CHENE)
	for a in [[centre.x,centre.z]]:
		var p=F.point(a)
		boite(corps,p+Y,Vector3(.34,2,.34))
		var sommet=p+Vector3(.077,rng.randf_range(2.15,2.77),0)
		m.rond(p,sommet,.145,M.BRUN,8,M.BOIS)
		for i in 7:
			var dir=X.rotated(Y,TAU*i/7)
			var q=sommet+dir*.85+Y*rng.randf_range(-.04,.59)
			m.rond(p+Y*1.23,q,.068,M.CHENE,6,M.BOIS)
			for j in 4:
				var pos=q+X.rotated(Y,j*2.)*.21+Y*rng.randf_range(-.22,.47)
				feuilles(m,pos,rng.randf_range(.52,.79),rng)
		feuilles(m,sommet+Y*.82,.64,rng)
		for i in 14:m.bouquet(p+X.rotated(Y,i*2.4)*rng.randf_range(.3,.57)+Y*.21,i,i%4==0)
	lot(self,m.finir(),F.MAT).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func feuilles(m:RefCounted,p:Vector3,r:float,rng:RandomNumberGenerator):
	var c=Color("397849").lerp(Color("acbe38"),rng.randf_range(.05,.81))
	var haut=p+Y*r
	var bas=p-Y*r
	for k in 7:
		var a=X.rotated(Y,k*TAU/7)*r
		var b=X.rotated(Y,(k+1)*TAU/7)*r
		var u=p+a+Y*r*sin(4*k)*.21
		var v=p+b+Y*r*sin(4*((k+1)%7))*.21
		var q=p+(a+b)*.4+Y*r*.63
		m.bouchon(u,v,q,c.lightened(.08),M.METAL)
		m.bouchon(v,haut,q,c.lightened(.16),M.METAL)
		m.bouchon(haut,u,q,c.lightened(.19),M.METAL)
		m.bouchon(v,u,bas,c.darkened(.16),M.METAL)

# Ne retirer que les ornements arrière noyés dans le mur voisin.
# Les copies de la rue de la Taverne conservent le maillage complet.
func adosser(maison:Node3D,h:float,limite:float):
	for nom in ["Proche"]:
		var lot_maison=maison.get_node(nom)
		var a=lot_maison.mesh.surface_get_arrays(0)
		var f=a[Mesh.ARRAY_INDEX]
		var v=a[Mesh.ARRAY_VERTEX]
		var indices=PackedInt32Array()
		for k in range(0,f.size(),3):
			var p=(v[f[k]]+v[f[k+1]]+v[f[k+2]])/3.
			if p.z < -3.001 and p.y<h and p.x>limite:continue
			for j in 3:indices.append(f[k+j])
		a[Mesh.ARRAY_INDEX]=indices
		lot_maison.mesh=ArrayMesh.new()
		lot_maison.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)

func trace(plan):
	var t=PackedVector2Array()
	for q in plan:t.append(Vector2(q[0],q[1]))
	return t

func v(p:Vector2,h:=0.):
	return Vector3(p.x,h,p.y)

func solide(parent,points,bas,h):
	for pol in Geometry2D.decompose_polygon_in_convex(points):
		var sommets=PackedVector3Array()
		for q in pol:
			sommets.append(v(q,bas))
			sommets.append(v(q,h))
		var forme=ConvexPolygonShape3D.new()
		forme.points=sommets
		var c=CollisionShape3D.new()
		c.shape=forme
		parent.add_child(c)

func voisin(i,a,b):
	if i<7:return F.VOISINS[i][a]
	var p=trace(plans[i])[a]
	for j in range(7,plans.size()):
		if j==i:continue
		var t=trace(plans[j])
		for k in t.size():
			if t[k].distance_to(b)<.01 and t[(k+1)%t.size()].distance_to(p)<.01:return j
	return -1

func maison(i):
	var corps=StaticBody3D.new()
	corps.name="Maison%d"%(i+1)
	corps.collision_layer=3
	(amovible if i==7 else self).add_child(corps)
	var pol=trace(plans[i])
	var h:float=hauteurs[i]
	var m=M.new(false)
	var base=0.
	if i in [7,22,23]:
		base=3.12 if i==7 else 4.65
		var a:Vector3
		var b:Vector3
		if i==7:
			var u=(pol[1]-pol[0]).normalized()
			a=v(pol[0]+u*3.9)
			b=a+Vector3(-u.y,0,u.x)*5.4
		elif i==22:
			a=Vector3(-33.58,0,35.59)
			b=Vector3(-28.8,0,37.58)
		else:
			a=Vector3(-5.99,0,47.33)
			b=Vector3(-13.03,0,44.485)
		var r=1.2 if i==7 else 1.9
		var dir=(b-a).normalized()
		var cote=Y.cross(dir)*r
		var trou=PackedVector2Array()
		for p in [a-dir*3+cote,b+dir*3+cote,b+dir*3-cote,a-dir*3-cote]:trou.append(Vector2(p.x,p.z))
		for partie in Geometry2D.clip_polygons(pol,trou):
			solide(corps,partie,0.,base)
			for k in partie.size():
				var p=v(partie[k-1])
				var q=v(partie[k])
				m.face(p,q,q+Y*base,p+Y*base,M.SABLE,4)
				m.face(q,p,p+Y*base,q+Y*base,M.SABLE,4)
		voute(m,a,b,r,base)
		passages.append([a,b,r])
	solide(corps,pol,base,h)
	var centre=Vector3.ZERO
	for q in pol:centre+=v(q)/pol.size()
	var couleur=(i*3+2)%7 if i>=7 else i
	var crete=centre+Y*(h+1.36)
	if i==20:crete=Vector3(-36.36,h+1.24,42.1)
	for k in pol.size():
		var a:Vector3=v(pol[k])
		var b:Vector3=v(pol[(k+1)%pol.size()])
		var l=a.distance_to(b)
		var u=(a-b)/l
		var r=Basis(u,Y,u.cross(Y))
		var haut=Y*h
		m.bouchon(b+haut,a+haut,crete,M.COBALT,1 if absf(u.x)>.7 else 6)
		m.poutre(a+haut,crete,.095,M.BLEU)
		var j=voisin(i,k,pol[(k+1)%pol.size()])
		var bas=hauteurs[j] if j>=0 else base
		if j==-2:continue
		var porte=Plan.PORTES.get(i,-1)==k
		if j>=0 or (l<1.8 and not porte) or (i==21 and k==1) or (i==7 and k==3):
			if bas<h:m.face(b+Y*bas,a+Y*bas,a+haut,b+haut,Color(F.MURS[couleur]),4)
			continue
		var t=Transform3D(r,(a+b)*.5+Y*base)
		var canal=k in Plan.CANAL[i]
		var couche=Zone.CANAL if canal else 1
		var cle=Vector2i(couche,99 if i==7 else i/3)
		if not lots.has(cle):lots[cle]=SurfaceTool.new()
		if porte:
			var decalage=(couleur%2-.5)*l*.5 if l>3.78 else 0.
			seuils.append(t*Vector3(decalage,0,.8))
		lots[cle].append_from(F.mur(couleur,k,l,h-base,base>0,canal,porte),0,t)

	var toit=Vector2i(1,99 if i==7 else i/3)
	if not lots.has(toit):lots[toit]=SurfaceTool.new()
	lots[toit].append_from(m.finir(),0,Transform3D.IDENTITY)

func voute(m,a,b,r,base):
	var axe=(b-a).normalized()
	var x=Y.cross(axe)
	var fleche=.96 if r<1.5 else 1.23
	var pied=base-.32-fleche
	# Fermer le dessous du plancher, y compris au raccord des façades obliques.
	var plancher=(a+b)*.5+Y*(base-.08)
	m.bloc(plancher,Vector3(2*r+.14,.16,a.distance_to(b)+.26),M.SABLE,Basis(x,Y,axe),2)
	for s in [-1,1]:
		var p=a+x*r*s
		var q=b+x*r*s
		m.face(p,q,q+Y*base,p+Y*base,M.CRAIE,2)
		m.face(q,p,p+Y*base,q+Y*base,M.CRAIE,2)
	for k in 16:
		var u=x*r*cos(PI*k/16)+Y*(pied+fleche*sin(PI*k/16))
		var w=x*r*cos(PI*(k+1)/16)+Y*(pied+fleche*sin(PI*(k+1)/16))
		m.face(b+u,b+w,a+w,a+u,M.CRAIE,2)
		for p in [a,b]:
			var g=p+u
			var d=p+w
			var l=g+Y*(base-g.y)
			var t=d+Y*(base-d.y)
			m.face(g,d,t,l,M.SABLE,4)
			m.face(d,g,l,t,M.SABLE,4)
			m.poutre(g,d,.182,M.CRAIE,0.,2)
	for p in [a,b]:
		for s in [-1,1]:
			var q=p+x*s*r
			m.poutre(q,q+Y*pied,.2,M.CRAIE,0.,2)
	var lanterne=(a+b)*.5+Y*(base-.74)
	m.rond(lanterne,lanterne+Y*.49,.025,M.FER)
	m.rond(lanterne-Y*.14,lanterne+Y*.14,.143,Color("ffdc73"))
	for s in [-1,1]:m.rond(lanterne+Y*.14*s,lanterne+Y*.19*s,.169,M.FER)

func grand_jardin():
	var terre=M.new(false)
	var mat=$"../Place".pavage.duplicate()
	mat.set_shader_parameter("prairie",true)
	mat.set_shader_parameter("chemins",null)
	var bord=trace(Plan.JARDIN)
	var indices=Geometry2D.triangulate_polygon(bord)
	for k in range(0,indices.size(),3):
		terre.bouchon(v(bord[indices[k]],.014),v(bord[indices[k+2]],.014),v(bord[indices[k+1]],.014),M.CRAIE,0)
	lot(self,terre.finir(),mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var corps=StaticBody3D.new()
	add_child(corps)
	var m=M.new(false)
	var rng=RandomNumberGenerator.new()
	rng.seed=177
	var chemin=PackedVector2Array([Vector2(-23.74,49.35),Vector2(-24.6,50.4),Vector2(-28.5,51.25),Vector2(-31,53.01),Vector2(-37,54.76),Vector2(-42.45,55.55)])
	for i in range(1,chemin.size()):
		var a=v(chemin[i-1])
		var b=v(chemin[i])
		var n=ceili(a.distance_to(b)/.59)
		var axe=(b-a).normalized()
		var r=Basis(Y.cross(axe),Y,axe)
		for j in n:
			for s in [-1,1]:
				m.bloc(a.lerp(b,(j+.5)/n)+r.x*.29*s+Y*.021,Vector3(.56,.032,a.distance_to(b)/n-.032),M.CRAIE if j%3 else M.SABLE,r,2)
	var centre=Vector3(-30.4,0,51.03)
	boite(corps,centre+Y*.42,Vector3(1.46,.84,1.46))
	for j in 4:
		for i in 16:
			var r=Basis(Y,(i+j*.5)*TAU/16.)
			m.bloc(centre+r.z*.734+Y*(.105+j*.206),Vector3(.293,.20,.31 if j==3 else .235),M.CRAIE if (i+j)%3 else M.SABLE,r,2)
	m.rond(centre,centre+Y*.54,.64,Color("247584"),20)
	for s in [-1,1]:
		m.bloc(centre+X*.74*s+Y*1.41,Vector3(.11,1.96,.14),M.CHENE)
		m.bloc(centre+Y*2.39+Z*.46*s,Vector3(2.27,.13,1.09),M.COBALT,Basis(X,.48*s),1)
	m.rond(centre-X*.87+Y*1.76,centre+X*.87+Y*1.76,.09,M.TECK)
	m.rond(centre+Y*.57,centre+Y*1.76,.024,M.CABLE)
	for q in [[-31,48],[-35.8,49.2],[-39.5,51.9],[-44.15,52.95],[-36.5,52.3],[-32.5,50]]:
		var p=F.point(q)
		boite(corps,p+Y,Vector3(.4,2,.4))
		var sommet=p+Y*rng.randf_range(2.65,3.8)
		m.rond(p,sommet,.192,M.BRUN,8,0)
		for j in 9:
			var t=sommet+X.rotated(Y,j*2.4)*.84+Y*rng.randf_range(-.44,.65)
			m.rond(p+Y*1.28,t,.083,M.CHENE,5,0)
			feuilles(m,t,.87,rng)
			feuilles(m,t+Y*.56,.69,rng)
		feuilles(m,sommet+Y*1.12,1.,rng)
		for k in 10:m.bouquet(p+Y*.2+X.rotated(Y,k*.63)*.48,k,k%3==0)
	lot(self,m.finir(),F.MAT).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
