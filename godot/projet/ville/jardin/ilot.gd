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
	var place=preload("res://ville/corrections_v53.json").data.place_du_heros
	for paire in [[1,place.maison_verte],[3,place.maison_rose],[5,place.maison_bleue]]:
		plans[paire[0]]=paire[1].contour
		hauteurs[paire[0]]=paire[1].hauteur_y
	adosser($"../Populaires/Volets",hauteurs[1],-2.25)
	amovible.name="MaisonA"
	add_child(amovible)
	var remplacement=JSON.parse_string(FileAccess.get_file_as_string("res://ville/corrections_v52.json")).maison_de_remplacement
	remplacement.contour.reverse()
	plans.append(remplacement.contour)
	hauteurs.append(remplacement.hauteur_y-1.36)
	for i in plans.size():
		if not plans[i].is_empty():maison(i)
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
				# La découpe porte déjà les parois de la galerie.
				var lateral=Y.cross(dir)
				var rive=(p-a).dot(lateral)
				var galerie=absf(absf(rive)-r)<.02 and absf((q-a).dot(lateral)-signf(rive)*r)<.02
				var ton=M.CRAIE if galerie else M.SABLE
				var style=2 if galerie else 4
				m.face(p,q,q+Y*base,p+Y*base,ton,style)
				m.face(q,p,p+Y*base,q+Y*base,ton,style)
		voute(m,a,b,r,base)
		passages.append([a,b,r])
	solide(corps,pol,base,h)
	var centre=Vector3.ZERO
	for q in pol:centre+=v(q)/pol.size()
	var couleur=(i*3+2)%7 if i>=7 else i
	var crete=centre+Y*(h+1.36)
	if i==24:crete=Vector3(-32.,7.6,41.55)
	if i==20:crete=Vector3(-36.36,h+1.24,42.1)
	for k in pol.size():
		var a:Vector3=v(pol[k])
		var b:Vector3=v(pol[(k+1)%pol.size()])
		var l=a.distance_to(b)
		var u=(a-b)/l
		var r=Basis(u,Y,u.cross(Y))
		var haut=Y*h
		if i==23 and k==1:
			prolonger(corps,m,a,b,crete,couleur)
			continue
		m.bouchon(b+haut,a+haut,crete,M.COBALT,1 if absf(u.x)>.7 else 6)
		m.poutre(a+haut,crete,.095,M.BLEU)
		var j=voisin(i,k,pol[(k+1)%pol.size()])
		var bas=hauteurs[j] if j>=0 else base
		if j==-2:continue
		# La maison n partage une partie de son dernier côté. L'autre
		# extrémité reste à découvert dans le jardin.
		if i==20 and k==5:
			m.face(b,Vector3(-34.7,0,43.79),Vector3(-34.7,h,43.79),b+haut,Color(F.MURS[couleur]),4)
			m.face(Vector3(-34.7,6.24,43.79),a+Y*6.24,a+haut,Vector3(-34.7,h,43.79),Color(F.MURS[couleur]),4)
			continue
		if i==24 and k!=0 and k!=8:
			if k in [4,9]:
				# Fermer le pignon côté ChezToi, dont le flanc est arasé.
				m.face(b,a,a+haut,b+haut,Color(F.MURS[couleur]),4)
			continue
		var porte=Plan.PORTES.get(i,-1)==k or (i==24 and k==8)
		if j>=0 or (l<1.8 and not porte) or (i==21 and k==1) or (i==7 and k==3):
			if bas<h:m.face(b+Y*bas,a+Y*bas,a+haut,b+haut,Color(F.MURS[couleur]),4)
			continue
		var t=Transform3D(r,(a+b)*.5+Y*base)
		var canal=i<Plan.CANAL.size() and k in Plan.CANAL[i]
		var couche=Zone.CANAL if canal else 1
		var cle=Vector2i(couche,99 if i==7 else i/3)
		if not lots.has(cle):lots[cle]=SurfaceTool.new()
		if porte:
			var decalage=(couleur%2-.5)*l*.5 if l>3.78 else 0.
			seuils.append(t*Vector3(decalage,0,.8))
		var colonnes=0
		if canal and i in [1,3,5] and l>7.:colonnes=4 if i==3 else 3
		lots[cle].append_from(F.mur(couleur,k,l,h-base,base>0,canal,porte,false,colonnes),0,t)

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
	for s in [-1,1]:
		var bord=x*s*r+Y*.2
		m.poutre(a+bord,b+bord,.1,M.SABLE,.4,2)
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

# L'étage et la maison 24 appartiennent au même lot et au même corps.
func prolonger(corps,m,a,b,crete,couleur):
	var etage=preload("res://ville/maison_pont_v54.json").data.etage_bleu
	var pol=trace(etage.contour)
	var h=etage.corniche_y
	var bas=etage.y_bas
	solide(corps,pol,bas,h)
	var nord=v(pol[0])
	var sud=v(pol[3])
	var craie=Color(F.MURS[couleur])
	# Deux retours libres du flanc de la 24 et le seuil du plancher.
	for paire in [[a,nord],[sud,b]]:
		var debut=paire[0]
		var fin=paire[1]
		m.face(fin+Y*4.65,debut+Y*4.65,debut+Y*h,fin+Y*h,craie,4)
		m.poutre(debut+Y*(h-.15),fin+Y*(h-.15),.25,M.CRAIE,.14,2)
	m.face(nord+Y*bas,sud+Y*bas,sud+Y*4.65,nord+Y*4.65,M.CRAIE,2)
	for k in [0,2]:
		var p=v(pol[k])
		var q=v(pol[k+1])
		var u=(p-q).normalized()
		var r=Basis(u,Y,u.cross(Y))
		m.face(q+Y*bas,p+Y*bas,p+Y*h,q+Y*h,craie,4)
		for y in [bas+.19,h-.15]:
			m.bloc((p+q)*.5+Y*y,Vector3(p.distance_to(q),.25,.14),M.CRAIE,r,2)
		m.bloc((p+q)*.5+Y*(h-.035),Vector3(p.distance_to(q),.10,.245),M.BRUN,r)
		for t in [.25,.75]:
			m.fenetre(p.lerp(q,t)+Y*6.69,r,.37,true,Color(F.VOLETS[couleur]))
	# Prolonger le faîtage et le rabattre contre le pignon rose.
	var joint=(nord+sud)*.5+Y*crete.y
	var bout=joint.lerp((v(pol[1])+v(pol[2]))*.5+Y*crete.y,.72)
	var rive=[a,nord,v(pol[1]),v(pol[2]),sud,b]
	for i in [0,4]:
		m.bouchon(rive[i+1]+Y*h,rive[i]+Y*h,crete,M.COBALT,6)
		m.bouchon(rive[i+1]+Y*h if i==0 else joint,crete,joint if i==0 else rive[i]+Y*h,M.COBALT,1)
	for i in [1,3]:
		m.bouchon(rive[i+1]+Y*h,rive[i]+Y*h,joint,M.COBALT,1)
		if i==1:m.bouchon(bout,rive[2]+Y*h,joint,M.COBALT,1)
		else:m.bouchon(rive[3]+Y*h,bout,joint,M.COBALT,1)
	m.bouchon(rive[3]+Y*h,rive[2]+Y*h,bout,M.COBALT,6)
	m.poutre(crete,bout,.11,M.BLEU)
