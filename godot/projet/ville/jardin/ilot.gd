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
var plans=Plan.MAISONS
var hauteurs=Plan.HAUTEURS
var lots={}

func _ready():
	socle=$"../Socle"
	for i in plans.size():maison(i)
	for cle in lots:
		lot(self,lots[cle].commit(),F.MAT).layers=cle.x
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
static func trace(plan):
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
	for j in plans.size():
		if j==i:continue
		var autre=plans[j]
		for k in autre.size():
			if autre[k]==a and autre[k-1]==b:return j
	return -1

func ajouter(cle,mesh,t=Transform3D.IDENTITY):
	if not lots.has(cle):lots[cle]=SurfaceTool.new()
	lots[cle].append_from(mesh,0,t)

func maison(i):
	var corps=StaticBody3D.new()
	corps.name="Maison%d"%(i+1)
	corps.collision_layer=3
	add_child(corps)
	var pol=trace(plans[i])
	var h:float=hauteurs[i]
	var m=M.new(false)
	var base=0.
	if i>=14:
		base=4.65
		passage(i,pol,corps,m,base)
	solide(corps,pol,base,h)
	var centre=Vector3.ZERO
	for q in pol:centre+=v(q)/pol.size()
	var couleur=[1,4,3,2,5,0,1,6,0,5,3,4,5,3,2,0][i]
	var crete=centre+Y*(h+1.36)
	if i==12:crete=Vector3(-14,h+1.36,51.25)
	for k in pol.size():
		var a=v(pol[k])
		var b=v(pol[(k+1)%pol.size()])
		var l=a.distance_to(b)
		var u=(b-a)/l
		var r=Basis(u,Y,u.cross(Y))
		var haut=Y*h
		var canal=k in Plan.CANAL[i+1]
		if canal:
			m.face(a-Y*1.9,b-Y*1.9,b,a,M.CRAIE,2)
			if i==15 and k==0:
				prolonger(corps,m,b,a,crete,couleur)
				continue
		m.bouchon(a+haut,b+haut,crete,M.COBALT,1 if absf(u.x)>.7 else 6)
		m.poutre(a+haut,crete,.095,M.BLEU)
		var j=voisin(i,plans[i][k],plans[i][(k+1)%pol.size()])
		var bas=hauteurs[j] if j>=0 else base
		var porte=Plan.PORTES[i]==k
		if j>=0 or l<1.83:
			if bas<h:m.face(a+Y*bas,b+Y*bas,b+haut,a+haut,Color(F.MURS[couleur]),4)
			continue
		var t=Transform3D(r,(a+b)*.5+Y*base)
		var cle=Vector2i(Zone.CANAL if canal else 1,i/3)
		var cols=maxi(1,int(l/2.06))
		if porte:seuils.append(t*Vector3(l*((couleur%cols+.5)/cols-.5),0,1.05))
		ajouter(cle,F.mur(couleur,k,l,h-base,base>0,canal,porte,false,cols),t)
	ajouter(Vector2i(1,i/3),m.finir())

# Découper les deux piles puis calculer la voûte sur les plans réels des façades.
func passage(i,pol,corps,m,base):
	var axe=trace(Plan.AXES[i-14])
	var dir=(axe[1]-axe[0]).normalized()
	var cote=Vector2(dir.y,-dir.x)
	var r=1.9
	var trou=PackedVector2Array()
	for p in [axe[0]-dir*4+cote*r,axe[1]+dir*4+cote*r,axe[1]+dir*4-cote*r,axe[0]-dir*4-cote*r]:trou.append(p)
	for partie in Geometry2D.clip_polygons(pol,trou):
		solide(corps,partie,0.,base)
		for k in partie.size():
			var p=v(partie[k-1])
			var q=v(partie[k])
			m.face(p,q,q+Y*base,p+Y*base,M.CRAIE,2)
			m.face(q,p,p+Y*base,q+Y*base,M.CRAIE,2)
	var limites=[]
	for k in ([2,0] if i==14 else [0,2]):
		var bord=pol[k+1]-pol[k]
		var point=Geometry2D.line_intersects_line(axe[0],dir,pol[k],bord)
		limites.append([v(point),v(bord/bord.dot(cote))])
	var a=limites[0][0]
	var b=limites[1][0]
	passages.append([a,b,r])
	for j in 16:
		var bandes=[]
		for bout in limites:
			var arc=[]
			for n in [j,j+1]:
				var angle=n*PI/16.
				arc.append(bout[0]+bout[1]*r*cos(angle)+Y*(3.10+1.23*sin(angle)))
			bandes.append(arc)
			var g=arc[0]
			var d=arc[1]
			var l=g+Y*(base-g.y)
			var t=d+Y*(base-d.y)
			m.face(g,d,t,l,M.SABLE,4)
			m.face(d,g,l,t,M.SABLE,4)
			m.poutre(g,d,.18,M.CRAIE,0.,2)
		m.face(bandes[0][0],bandes[0][1],bandes[1][1],bandes[1][0],M.CRAIE,2)
	for s in [-1,1]:
		for bout in limites:
			var p=bout[0]+bout[1]*r*s
			m.poutre(p,p+Y*3.1,.18,M.CRAIE,0.,2)
		m.poutre(a+limites[0][1]*r*s+Y*.22,b+limites[1][1]*r*s+Y*.22,.12,M.SABLE,.42,2)
	var lanterne=(a+b)*.5+Y*3.7
	m.rond(lanterne,lanterne+Y*.72,.025,M.FER)
	m.rond(lanterne-Y*.14,lanterne+Y*.14,.143,Color("ffdc73"))
	for s in [-1,1]:m.rond(lanterne+Y*.14*s,lanterne+Y*.19*s,.169,M.FER)

func grand_jardin():
	var terre=M.new(false)
	var mat=$"../Place".pavage.duplicate()
	mat.set_shader_parameter("prairie",true)
	mat.set_shader_parameter("chemins",null)
	var bord=trace(Plan.JARDIN)
	var maison=$"../Sud/ChezToi"
	var decoupe=PackedVector2Array()
	for p in [Vector3(-2.2,0,-2.4),Vector3(2.2,0,-2.4),Vector3(2.2,0,2.7),Vector3(-2.2,0,2.7)]:
		var q=maison.to_global(p)
		decoupe.append(Vector2(q.x,q.z))
	bord=Geometry2D.clip_polygons(bord,decoupe)[0]
	var indices=Geometry2D.triangulate_polygon(bord)
	for k in range(0,indices.size(),3):
		terre.bouchon(v(bord[indices[k]],.014),v(bord[indices[k+2]],.014),v(bord[indices[k+1]],.014),M.CRAIE,0)
	lot(self,terre.finir(),mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# L'étage et la maison 16 appartiennent au même lot et au même corps.
func prolonger(corps,m,a,b,crete,couleur):
	var etage=preload("res://ville/maison_pont_v54.json").data.etage_bleu
	var pol=trace(etage.contour)
	# Les longs bords de l’étage conservent la pente du pont.
	for k in [0,3]:
		pol[k]=Geometry2D.line_intersects_line(pol[k],Vector2(5.7,.5),Vector2(a.x,a.z),Vector2(b.x-a.x,b.z-a.z))
	var h=etage.corniche_y
	var bas=etage.y_bas
	solide(corps,pol,bas,h)
	var nord=v(pol[0])
	var sud=v(pol[3])
	var craie=Color(F.MURS[couleur])
	# Deux retours libres du flanc de N16 et le seuil du plancher.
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
