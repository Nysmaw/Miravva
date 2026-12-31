extends Node3D
const A="res://assets/"
var corps: ShaderMaterial
var corps3d := Node3D.new()
var amie := preload("res://histoire/binome.gd").new()
var cmd := preload("res://commandes.gd").new()
var cam := Camera3D.new()
var vitesse := 0.
var sprint := false
const COURSE := 5.3


# Longueurs d'appui et correction de phase du socle. Le trajet réellement
# parcouru par chaque modèle pilote la phase de chaque personnage.
class Pas:
	const PAS := 490. * 1.55 / 912.
	const FOULEE := 3.36
	const APPUI := 6. / 30. + 1. - .904
	var decalage := 0.
	var contact := 0
	var precedent := 0.
	var actif := false
	var phase := APPUI
	var elan := 0.
	var transition := 0.
	func avancer(acteur:Node3D, mat:ShaderMaterial, cible:Vector3, dt:float, court:bool, facteur:float):
		var trajet := cible - acteur.position
		var distance := trajet.length()/facteur
		var avant := smoothstep(0.,1.,transition)
		transition = move_toward(transition, 1. if court and distance > .00001 else 0., dt/.2)
		var course := smoothstep(0.,1.,transition)
		elan = move_toward(elan, 1. if distance > .00001 else 0., dt/.16)
		if distance > .00001:
			acteur.rotation.y = lerp_angle(acteur.rotation.y,atan2(trajet.x,trajet.z),1.-exp(-dt*20.))
			var longueur := lerpf(PAS,FOULEE,(avant+course)*.5)
			var ecart := fposmod(phase+.5*distance/longueur-APPUI+.25,.5)-.25
			phase += maxf(0.,distance-(course-avant)*(FOULEE-PAS)*ecart*elan)/longueur
		elif elan == 0.:
			phase = APPUI
		var appui := fposmod(phase-APPUI+.25,.5)-.25
		var correction := (FOULEE/(1560.*1.55/912.)-1.)*clampf(appui,-.10,.10)
		correction *= 1.-smoothstep(.10,.25,absf(appui))
		# Le talon se pose aux images 0 et 15 en marche, 3 et 18 en course.
		var repere=phase+decalage+course*(.904+correction-1.10)
		if actif and distance>.00001 and floori(repere*2.)>floori(precedent*2.):
			contact+=1
		actif=distance>.00001
		precedent=repere
		mat.set_shader_parameter("phase_course",fposmod(phase+decalage+.904+correction,1.))
		mat.set_shader_parameter("course",course)
		mat.set_shader_parameter("pose",fposmod(phase+decalage,1.))
		mat.set_shader_parameter("marche",elan)
		acteur.position = cible

var pas := Pas.new()
var suite := Pas.new()

func charger():
	corps = ShaderMaterial.new()
	corps.shader = load("res://shaders/gouache.gdshader")
	corps.set_shader_parameter("visage", load(A + "visage.png"))
	corps.set_shader_parameter("poses", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(A + "heros_pos.bin"))))
	corps.set_shader_parameter("normales", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(A + "heros_nor.bin"))))
	for type in ["pos", "nor"]:
		var format := Image.FORMAT_RGBAH if type == "pos" else Image.FORMAT_RGBA8
		var data := FileAccess.get_file_as_bytes(A + "heros_course_" + type + ".bin")
		var image := Image.create_from_data(1024, 316, false, format, data)
		corps.set_shader_parameter("course_" + type, ImageTexture.create_from_image(image))
	var s: Node = load(A + "heros.glb").instantiate()
	var i := MeshInstance3D.new()
	i.mesh = s.find_children("*", "MeshInstance3D", true, false)[0].mesh
	s.free()

	i.material_override = corps
	i.custom_aabb = AABB(Vector3(-1, -.2, -1), Vector3(2, 2.2, 2))
	corps3d.add_child(i)

# Sud local = -Z, est = -X. Coordonnées fixes, jamais recentrées sur le joueur.
const PONT=90.
const LARGEUR=1.94
var arbres:Array[Vector3]=[]
var obstacles:Array[Vector3]=[]
var secteurs={}
# Les obstacles se stockent en (x, sud, rayon) et partagent une grille de proximité.
func indexer():
	for o in obstacles:
		var cle=Vector2i(floori(o.x/5.),floori(o.y/5.))
		for i in range(-1,2):
			for j in range(-1,2):
				var case_sol=cle+Vector2i(i,j)
				if not secteurs.has(case_sol):secteurs[case_sol]=[]
				secteurs[case_sol].append(o)
func voisinage(p):
	return secteurs.get(Vector2i(floori(p.x/5.),floori(p.y/5.)),[])
func libre(a,b):
	for o in voisinage(a):
		var pied=Vector2(o.x,o.y)
		if Geometry2D.get_closest_point_to_segment(pied,a,b).distance_squared_to(pied)<o.z*o.z-.00001:return false
	return true
func distance_sol(p):
	return Vector2(p.x,-p.z)
func glisser(a,b):
	# Petits sous-pas pour ne jamais franchir un obstacle pendant une chute de fréquence.
	var p=a
	var n=maxi(1,ceili(a.distance_to(b)/.18))
	for i in n:
		var q=p+(b-a)/n
		for o in voisinage(p):
			var pied=Vector2(o.x,o.y)
			if q.distance_squared_to(pied)<o.z*o.z:
				var v=(p-pied).normalized()
				q+=v*maxf(0.,o.z+.002-(q-pied).dot(v))
		if not libre(p,q):break
		p=q
	return p

const Nature=preload("res://pays_eau.gd")
var nature=Nature.new(self)
var rng=RandomNumberGenerator.new()
func r(a,b):
	return rng.randf_range(a,b)
# Longueurs intégrées en plan des deux courbes cubiques, tablier compris.
const FOURCHE=159.462974
const ENTREE=68.10981
func rails(x):
	return FOURCHE+24.*smoothstep(-7.5,ENTREE,x)
func sentier(x):
	return 132.-7.*smoothstep(5.,68.,-x)+2.6*sin(.091*x)
func axe(s):
	if s>90.:return -7.5*smoothstep(97.,FOURCHE,s)-3.*smoothstep(168.,212.,s)

	return -3.4*smoothstep(3.,19.,s)+3.85*smoothstep(19.,33.,s)-6.7*smoothstep(33.,51.,s)+6.25*smoothstep(51.,73.,s)
func trouee(x,s):
	# Cône vers le sud-est. Le rivage reste à sa place.
	return x<axe(s)-2.5 and absf(s-(43.-.39*x))<8.5-.27*x
func eau(x):
	return PONT+2.*sin(x*.14)*smoothstep(3.,16.,absf(x))
func hauteur(x:float,s:float)->float:
	if s<=97.:return origine(x,s)
	var cote=x+99.+2.5*sin(s*.09)
	var prairie=.53+smoothstep(-89.,-6.,x)*1.48+.38*sin(.103*s+.052*x)+.27*cos(x*.138-.05*s)
	var pente=smoothstep(4.,33.,x)*(.88+1.23*sin(.153*s)+.58*cos(.2*x))
	var y=prairie+pente+smoothstep(117.,159.,s)*smoothstep(-57.,-8.,x)*1.67
	var d=absf(s-rails(x))
	y=lerpf(y,3.54+.014*x+.24*sin(.13*x),smoothstep(-3.,12.,x)*(1.-smoothstep(2.,11.,d)))
	y=lerpf(y,4.7,smoothstep(46.,68.,x)*(1.-smoothstep(4.,20.,d)))
	y+=smoothstep(198.,264.,s)*(8.+3.*sin(x*.09))+smoothstep(95.,175.,x)*9.
	if s<110.:y=lerpf(origine(x,s),y,smoothstep(97.,110.,s))
	if s<103. and absf(x)<3.:y=lerpf(y,.62,(1.-smoothstep(97.,103.,s))*(1.-smoothstep(1.95,3.,absf(x))))
	return minf(y,-1.+.21*cote)
func origine(x:float,s:float)->float:
	var d=absf(x-axe(s))
	var plaine=1.15+(.64*sin(.095*s)+.41*sin(.16*s+x*.039))*(1.-smoothstep(50.,73.,s))+smoothstep(2.,21.,d)*(.82*sin(.18*x+.09*s)+.71*cos(.21*s-.11*x))
	var cote=x+99.+2.5*sin(s*.09)
	# Le sentier suit un promontoire, puis descend jusqu'au tablier.
	var belvedere=(3.9+5.9*smoothstep(3.,43.,s))*(1.-smoothstep(48.,85.,s))
	var coteau=clampf(1.+(x-axe(s)+3.)/62.,0.,1.)
	plaine=lerpf(.18,plaine,coteau)+belvedere*coteau
	plaine+=smoothstep(0.,6.,axe(s)-x)*(1.-smoothstep(6.,30.,axe(s)-x))*(1.-smoothstep(32.,41.,s))*1.9
	var rive=absf(s-eau(x))
	var y=lerpf(-1.+.115*cote,plaine,smoothstep(7.,27.,cote))
	y=lerpf(y,5.05,1.-smoothstep(-3.,.0,s))
	y+=smoothstep(45.,128.,maxf(x,maxf(-s,s-102.)))*(5.+1.8*sin(x*.09+s*.07)+1.4*sin(x*.154-s*.084))
	y=lerpf(-1.+(rive-4.65)*.39,y,smoothstep(5.,11.,rive))
	var libre_pont=smoothstep(2.4,4.2,absf(x))
	y+=libre_pont*smoothstep(4.65,5.97,rive)*(1.-smoothstep(6.,8.5,rive))*(.21+.11*sin(x*1.52))
	y+=smoothstep(100.,112.,s)*(.58*sin(x*.13+s*.18)+.36*cos(x*.29-s*.12))
	y=lerpf(y,.62,smoothstep(71.,82.9,90.-absf(90.-s))*(1.-smoothstep(83.,84.,90.-absf(90.-s)))*(1.-smoothstep(1.98,3.5,absf(x))))
	return minf(y,-1.+.21*cote)
func pos(x,s):
	return Vector3(x,hauteur(x,s),-s)

class Lot:
	var pts=PackedVector3Array()
	var uv=PackedVector2Array()
	var couleurs=PackedColorArray()
	var centres=PackedVector2Array()
	var indices=PackedInt32Array()
	func point(p,u,c):
		pts.append(p)
		uv.append(u)
		couleurs.append(c)
	func face(a,b,c,d):
		indices.append_array(PackedInt32Array([a,b,c,a,c,d]))
	func quad(a,b,c,d,k,repeat=Vector2.ONE):
		var i=pts.size()
		# La face est orientée par ses sommets.
		point(a,Vector2(0,repeat.y),k)
		point(b,repeat,k)
		point(c,Vector2(repeat.x,0),k)
		point(d,Vector2.ZERO,k)
		face(i,i+1,i+2,i+3)
	func installer(parent,mat):
		if not pts.size():return
		var tab=[]
		tab.resize(Mesh.ARRAY_MAX)
		tab[Mesh.ARRAY_VERTEX]=pts
		tab[Mesh.ARRAY_TEX_UV]=uv
		tab[Mesh.ARRAY_COLOR]=couleurs
		if centres.size():tab[Mesh.ARRAY_TEX_UV2]=centres
		tab[Mesh.ARRAY_INDEX]=indices
		var obj=MeshInstance3D.new()
		obj.mesh=ArrayMesh.new()
		obj.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,tab)
		obj.material_override=mat
		parent.add_child(obj)
func mat(nom,params):
	var m=ShaderMaterial.new()
	m.shader=load("res://"+nom+".gdshader")
	for cle in params:
		m.set_shader_parameter(cle,load("res://art/"+params[cle]))
	return m
var sol=mat("sol",{"vert":"prairie.webp","ocre":"argile.webp","humus":"litiere.webp"})
var bois=mat("bois",{"grain":"peint_bois.jpg","tronc":"ecorce.webp"})
var roc=mat("rempart",{"pierre":"roche.jpg"})
var feuilles=mat("bouquet",{"feuille":"feuilles.webp"})
var fleurs=mat("bouquet",{"feuille":"fleurs.webp"})
var branches=Lot.new()
var couronne=Lot.new()
var pierres=Lot.new()
func grille(a,b):
	var v=[]
	var i=-230.
	while i<330:
		v.append(i)
		i+=clampf(maxf(a-i,i-b)*.16,.805,10.)
	return v
var raccord=0.
var prolongement=preload("res://sud.gd").new(self)
func terrain():
	var g=Lot.new()
	var xx=grille(-11,10)
	var ss=grille(-6,99)
	var l=xx.size()
	for s in ss:
		if s>99.:break
		raccord=s
		var proches=arbres.filter(func(t):return absf(t.y-s)<t.z*6.)
		for x in xx:
			var ombre=abri(x,s)
			for t in proches:
				var d=Vector2(x-t.x-.75*t.z,s-t.y+.65*t.z).length()
				ombre=maxf(ombre,1.-smoothstep(3.15*t.z,5.85*t.z,d))
			var i=g.pts.size()
			var bord=absf(x-axe(s))-LARGEUR-.18*sin(s*1.6)-.12*sin(s*.7)+.09*sin(2.92*s+x)+maxf(0.,maxf(-s-7.,s-86.))
			if s>=96.:bord=absf(x)-1.94
			var cote=x+99.+2.5*sin(s*.09)
			var sol_reel=pos(x,s)
			if absf(x)<2.9 and absf(s-90.)<7.94:
				sol_reel.y=minf(sol_reel.y,tablier(s)-.17)
			g.point(sol_reel,Vector2(bord,x-axe(s)),Color(ombre,1.-smoothstep(10.,15.,cote),0))
			if i>=l and i%l:g.face(i-l-1,i-1,i,i-l)
	# Zones de rendu adjacentes, mêmes échantillons de hauteur de part et d'autre.
	var bande=Lot.new()
	for i in g.pts.size():
		var j=bande.pts.size()
		bande.point(g.pts[i],g.uv[i],g.couleurs[i])
		if j>=l and j%l:bande.face(j-l-1,j-1,j,j-l)
		if (i+1)%l==0 and (j+1>=l*39 or i+1==g.pts.size()):
			bande.installer(self,sol)
			bande=Lot.new()
			for k in range(i-l+1,i+1):bande.point(g.pts[k],g.uv[k],g.couleurs[k])
	prolongement.sol_sud(xx,raccord)
	# Couche boisée, au-delà de tout le terrain jouable. Ouverture douce sur la côte.
	var lisiere=Lot.new()
	for i in 129:
		var az=TAU*i/128.
		var p=Vector3((102.+60.*smoothstep(-.4,.48,cos(az)))*sin(az),0,-45.-(94.+138.*smoothstep(-.22,.7,cos(az)))*cos(az))
		var cote=smoothstep(-81.,-57.,p.x)
		var altitude=hauteur(p.x,-p.z)
		var q=p+Vector3.UP*(altitude-3.8-27.*(1.-cote))
		var haut=Vector3.UP*(25.+2.*sin(az*6.)+9.*smoothstep(102.,132.,-p.z))
		var u=az*1.5/PI+.46
		var id=lisiere.pts.size()
		lisiere.point(q,Vector2(u,.962),Color.WHITE)
		lisiere.point(q+haut,Vector2(u,.515),Color.WHITE)
		if i:lisiere.face(id-2,id-1,id+1,id)
	lisiere.installer(self,mat("lisiere",{"relief":"relief.webp"}))
	var mer=MeshInstance3D.new()
	mer.mesh=PlaneMesh.new()
	mer.mesh.size=Vector2(950,950)
	mer.position.y=-1.
	mer.material_override=mat("mer",{})
	add_child(mer)

func boite(lot,p,h,c):
	var x=Vector3.RIGHT*h.x*.5
	var y=Vector3.UP*h.y*.5
	var z=Vector3.BACK*h.z*.5
	lot.quad(p-x+y+z,p+x+y+z,p+x+y-z,p-x+y-z,c,Vector2(h.x,h.z))
	for ab in [[x,z],[z,-x],[-x,-z],[-z,x]]:
		var a=ab[0]
		var b=p+ab[1]
		lot.quad(b-a-y,b+a-y,b+a+y,b-a+y,Color(c.r*.74,c.g*.74,c.b*.74))
func tablier(s):
	return .62+.23*cos((s-90.)*PI/14.)
func corde(pts):
	var id=branches.pts.size()
	for i in pts.size():
		for j in 5:
			var a=TAU*j/5.
			var p=pts[i]+Vector3(cos(a),sin(a),0)*.036
			branches.point(p,Vector2(j*.25,i*.44),Color(.94,.78,.49)*(.86+.13*sin(a)) + Color(0,0,0,.4))
			if i:
				var k=id+5*i+j
				var l=id+5*i+(j+1)%5
				branches.face(k-5,l-5,l,k)
func construire():
	for i in 48:
		var s=83.+i*.30
		var largeur=r(4.06,4.24)
		var ton=r(.74,1.)
		boite(branches,Vector3(0,tablier(s)-.12-.009*absf(sin(i*3.93)),-s),Vector3(largeur,.24,.296-.006*cos(i*4.)),Color(.70*ton,.61*ton,.58*ton))
	for k in [-1,1]:
		for i in 9:
			var s=83.+i*1.75
			var usure=.065*sin(13.*i+k*2.)
			boite(branches,Vector3(k*1.94,tablier(s)-.47+usure,-s),Vector3(.23+usure*.25,3.44,.23),Color(.43,.36,.33))
			boite(branches,Vector3(k*1.94,tablier(s)+1.15+usure,-s),Vector3(.25,.105,.25),Color(.18,.2,.24))
			if i<8:
				for y in [.49,1.02]:
					var pts=[]
					for n in 6:
						var u=n*.2
						pts.append(Vector3(k*1.94,tablier(s+u*1.75)+y-.15*sin(PI*u),-s-u*1.75))
					corde(pts)
	porte()
	pavage()
	# État avant les cailloux en v4, indépendant du nombre de pavés.
	rng.state=6679596979402487844
	for i in 290:
		var s=r(2.,82.)
		var x=axe(s)+r(-1.,1.)*1.95
		var taille=r(.018,.075)
		var k=r(.52,1.)
		galet(pos(x,s),taille,taille*r(.56,.94),taille*.44,Color(1.,.92,.8)*k,5)

func pavage():
	for i in 51:
		var s=i*.212-6.64
		var x=-1.95+r(-.1,.08)
		while x<1.78:
			var largeur=r(.192,.31)
			var centre=x+largeur*.5
			x+=largeur
			var usure=smoothstep(-.86,4.,s+.38*absf(centre)+.29*sin(centre*5.))
			if r(0,1)<usure:continue
			var p=pos(centre,s+r(-.014,.014))
			var h=r(.019,.043)*(1.-usure*.52)
			var debut=pierres.pts.size()
			var c=Color(.95,.845,.70)*r(.69,1.)
			c.a=0.
			pierres.point(p+Vector3.UP*h,Vector2(.5,.5),c)
			var angle=r(-.121,.121)
			var z=r(.084,.102)
			for v in [Vector2(1,.62),Vector2(.65,1),Vector2(-.66,1),Vector2(-1,.58),Vector2(-1,-.63),Vector2(-.61,-1),Vector2(.65,-1),Vector2(1,-.62)]:
				var d=Vector3(v.x*largeur*.446,0,v.y*z).rotated(Vector3.UP,angle)*r(.89,1.04)
				var q=pos(p.x+d.x,-p.z-d.z)
				var uv=v*.5+Vector2(.5,.5)
				pierres.point(q+Vector3.UP*h*r(.45,.86),uv,c*r(.70,1.01))
				pierres.point(q+d*.13-Vector3.UP*.009,uv,c*.45)
			for j in 8:
				var a=debut+1+2*j
				var b=debut+1+2*((j+1)%8)
				pierres.indices.append_array(PackedInt32Array([debut,a,b]))
				pierres.face(a,b,b+1,a+1)
func galet(p,rx,rz,h,c,n):
	var debut=pierres.pts.size()
	var angle=r(-.16,.16)
	pierres.point(p+Vector3.UP*h,Vector2(.5,.5),c)
	for i in n:
		var a=TAU*(i+.5)/n
		var d=Vector3(cos(a)*rx,0,sin(a)*rz).rotated(Vector3.UP,angle)*r(.9,1.07)
		var y=hauteur(p.x+d.x,-p.z-d.z)
		var q=Vector3(p.x+d.x,y,p.z+d.z)
		var uv=Vector2(.5+.5*cos(a),.5+.5*sin(a))
		pierres.point(q+Vector3.UP*h*.73,uv,c*r(.84,1.))
		pierres.point(q+d*.09-Vector3.UP*.04,uv,c*.56)
	for i in n:
		var a=debut+1+2*i
		var b=debut+1+2*((i+1)%n)
		pierres.indices.append_array(PackedInt32Array([debut,a,b]))
		pierres.face(a,b,b+1,a+1)
func radial(a):
	return Vector3(cos(a),0,sin(a))
func touffe(lot,p,w,h,ang,c,penche=0.):
	if lot==couronne:
		# L'atlas des chênes est au format 2:1, même sur les pentes.
		w=clampf(w,2.22,3.68)
		h=w*.50
		penche=clampf(penche,-h*.19,h*.19)
	var a=radial(ang)*w*.5
	var b=Vector3.UP*h+radial(ang+PI*.5)*penche
	lot.quad(p-a,p+a,p+a+b,p-a+b,c)
func rameau(ps,rs,n):
	var v=Vector3.RIGHT if absf((ps[1]-ps[0]).normalized().x)<.92 else Vector3.FORWARD
	for i in ps.size():
		var d=(ps[mini(ps.size()-1,i+1)]-ps[maxi(0,i-1)]).normalized()
		var z=d.cross(v).normalized()
		v=z.cross(d)
		for j in n+1:
			var a=TAU*j/n+.09*i
			var normal=cos(a)*v+sin(a)*z
			var idx=branches.pts.size()
			var k=normal.dot(Vector3(-.72,.66,-.16))
			var c=Color(.44,.40,.39)*(.76+.46*k+.17*cos(7.*a-.41*i))
			# Alpha réservé au bois vivant, plus de mousse en bas et au revers.
			c.a=.08+.46*(1.-smoothstep(.0,1.8,ps[i].y-hauteur(ps[i].x,-ps[i].z)))+.27*maxf(0.,-k)
			branches.point(ps[i]+normal*rs[i]*(1.+.15*sin(7.*a-.41*i)),Vector2(float(j)/n*(2. if rs[0]>.40 else 1.),-i*.34),c)
			if i and j:branches.face(idx-n-2,idx-1,idx,idx-n-1)
# Un axe courbe par branche, puis deux prolongements plus fins.
func courbe(a,b,c,d,rayon,fin,n,faces):
	var ps=[]
	var rs=[]
	for j in n+1:
		var u=float(j)/n
		var q=a.bezier_interpolate(b,c,d,u)
		q.y=maxf(q.y,hauteur(q.x,-q.z)+2.16+rayon)
		ps.append(q)
		rs.append(lerpf(rayon,fin,u))
	rameau(ps,rs,faces)
func jardin():
	arbres=[Vector3(3.9,76.,1.22),Vector3(4.1,10.,1.22),Vector3(-5.4,33,1.1),Vector3(1.,46.,.98),Vector3(-12.,66.,.79)]
	for i in 54:
		var s=r(-23,123)
		var x=r(9.,44.) if i%3 else r(-57.,-19.)
		if absf(s-eau(x))>10 and not trouee(x,s) and s>1.:arbres.append(Vector3(x,s,r(.66,1.27)))
	var index=0
	for t in arbres:
		var port=[3,0,1,2,3][index] if index<5 else index%4
		index+=1
		obstacles.append(Vector3(t.x,t.y,[.93,.86,.54,.82][port]*t.z+.31))
		if t.y>0. and t.y<86.:
			var tronc=branches
			var cime=couronne
			branches=Lot.new()
			couronne=Lot.new()
			var base=pos(t.x,t.y)
			nature.chene(base,t.z,absf(t.x)<12.,port)
			# Inclure les contreforts du tronc dépassant la hauteur des bottes.
			var rayon=obstacles[-1].z
			for q in branches.pts:
				var y=q.y-hauteur(q.x,-q.z)
				if y>.35 and y<2.08:
					rayon=maxf(rayon,Vector2(q.x-base.x,q.z-base.z).length()+.32)
			obstacles[-1].z=rayon
			branches.installer(self,bois)
			get_child(-1).set_meta("arbre",Vector4(base.x,base.y,base.z,t.z))
			couronne.installer(self,feuilles)
			get_child(-1).set_meta("arbre",Vector4(base.x,base.y,base.z,t.z))
			branches=tronc
			couronne=cime
		else:nature.chene(pos(t.x,t.y),t.z,false,port)
	rng.state=924384254545473695
	branches.installer(self,bois)
	couronne.installer(self,feuilles)
	haies()
	floraison()
	rivages()
	pierres.installer(self,roc)
# Deux à quatre massifs par tronçon, avec quelques satellites.
func floraison():
	var effets=Lot.new()
	for j in 7:
		var pres=Lot.new()
		for i in [3,2,4,2,3,2,3][j]:
			var s=j*12.+[3.,8.,5.,10.][i]+r(-1.,1.)
			var sens=1. if (i+j)%2==0 else -1.
			var x=axe(s)+sens*r(2.56,4.6)
			var genre=(i*2+j)%5
			if i==0:
				for k in 2:particule(effets,pos(x,s)+Vector3(k*.65,.6+k*.23,.3*k),.66)
			for k in 44:
				var d=Vector2.from_angle(r(0,TAU))*pow(r(.0,1.),.78)
				var a=x+d.x*1.17
				var b=s+d.y*2.15
				if absf(a-axe(b))<1.88:continue
				var p=pos(a,b)-Vector3.UP*.036
				var type=genre if k%7 else (genre+1)%5
				var h=r(.23,.52)*[.97,1.36,.90,1.26,1.04][type]*(1.1-.29*d.length())
				var ang=r(0,PI)
				for rotation in [ang,ang+PI*.5]:
					var cote=radial(rotation)*h*.42
					var haut=Vector3.UP*h+radial(ang)*h*.16
					var debut=pres.pts.size()
					pres.quad(p-cote,p+cote,p+cote+haut,p-cote+haut,Color.WHITE*r(.89,1.12))
					for n in range(debut,debut+4):
						var bandes=[.0,.22,.393,.595,.79,1.]
						pres.uv[n].x=lerpf(bandes[type],bandes[type+1],pres.uv[n].x)
						pres.uv[n].y=lerpf(.08,.81,pres.uv[n].y)
		pres.installer(self,fleurs)
		get_child(-1).visibility_range_end=32.
	for arbre in arbres:
		if absf(arbre.x)>14.:continue
		for i in 32:
			var p=pos(arbre.x,arbre.y)+radial(r(0,TAU))*r(1.3,4.9)
			particule(effets,p,.33 if i%7==0 else 0.)
	effets.installer(self,mat("envol",{}))
	get_child(-1).extra_cull_margin=6.
	# Petite voile à deux pans au large de la trouée.
	var voile=Lot.new()
	var pied=Vector3(-132.,-1.,-95.)
	var axe_voile=Vector3(.32,0,.95)
	for sens in [-1,1]:
		var cote=axe_voile*sens
		var h=Vector3.UP*(7. if sens==1 else 5.3)
		var b=pied+Vector3.UP*.89+cote*.17
		voile.quad(b,b+cote*3.1,b+h+cote*.05,b+h,Color(1.,.945,.76) if sens==1 else Color(1.,.76,.42))
	voile.quad(pied-axe_voile*3,pied+axe_voile*3,pied+axe_voile*4+Vector3.UP*.74,pied-axe_voile*4+Vector3.UP*.74,Color(.32,.147,.05))
	voile.installer(self,mat("brins",{}))

func particule(lot,p,genre):
	var c=Color(r(0,1),r(0,1),r(0,1),genre)
	lot.quad(p,p,p,p,c)

func haies():
	var massifs=Lot.new()
	var centres=[]
	for t in arbres:
		if t.y>2 and t.y<82 and absf(t.x)<40:centres.append(t)
	for i in 12:
		var s=r(4,79)
		centres.append(Vector3(axe(s)+[-1.,1.][i%2]*r(6,23),s,.3))
	var encombrement=obstacles.duplicate()
	var total=0
	for essai in 3000:
		if total==301:break
		var t=centres[essai%centres.size()]
		var p=Vector2(t.x,t.y)+Vector2.from_angle(r(0,TAU))*r(1.45*t.z,3.8)
		if trouee(p.x,p.y) or p.y<1.6 or p.y>81 or absf(p.x-axe(p.y))<3.36:continue
		var forme=total%3
		var w=[1.54,1.32,1.79][forme]*r(.77,1.16)
		var rayon=w*.42+.26
		var possible=true
		for a in encombrement:
			if p.distance_squared_to(Vector2(a.x,a.y))<pow((a.z+rayon)*.66,2.):possible=false;break
		if not possible:continue
		encombrement.append(Vector3(p.x,p.y,rayon))
		# Tige centrale de 5 cm et rayon de déplacement du héros.
		obstacles.append(Vector3(p.x,p.y,.31+.05))
		var pied=pos(p.x,p.y)-Vector3.UP*.10
		var angle=r(-.45,.45)
		for j in 2:
			var demi=radial(angle+j*PI/2)*w*.5
			var h=Vector3.UP*w
			var id=massifs.pts.size()
			var c=Color.WHITE*r(.84,1.)
			c.a=(pied.y+w*.46+2.)/20.
			for uv in [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2.ZERO]:
				massifs.centres.append(Vector2(pied.x,pied.z))
				massifs.point(pied+demi*(2*uv.x-1)+h*(1.-uv.y),Vector2((forme+uv.x)/3.,uv.y),c)
			massifs.face(id,id+1,id+2,id+3)
		total+=1
	assert(total==301)
	massifs.installer(self,mat("massif",{"feuille":"buissons.webp"}))


var proches_camera=[]
var feuillages=[]
func _ready():
	if OS.has_feature("web"):
		get_viewport().size_changed.connect(resolution)
		resolution()
	rng.seed=21090
	add_child(cam)
	cam.far=350
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=mat("ciel",{"nuages":"ciel.webp","relief":"relief.webp"})
	env.fog_sky_affect=0.
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=22
	env.fog_depth_end=205
	env.fog_depth_curve=1.56
	env.fog_light_color=Color("cbe5e6")
	env.fog_density=.93
	cam.environment=env
	var soleil=DirectionalLight3D.new()
	add_child(soleil)
	soleil.look_at(Vector3(1,-1.45,.38))
	add_child(corps3d)
	charger()
	add_child(amie)
	amie.charger(corps)
	amie.mat.next_pass=null
	corps.set_shader_parameter("cheveux_mats",true)
	suite.decalage=.32
	var paysage=load("res://paysage.scn").instantiate()
	add_child(paysage)
	for partie in paysage.get_children():
		if partie.has_meta("region"):
			var region=partie.get_meta("region")
			prolongement.secteurs[region].append(partie)
			partie.visible=region==2
		if partie.has_meta("arbre"):
			proches_camera.append(partie)
			if partie.visibility_range_end==0:partie.visibility_range_end=95.
		if partie.material_override.shader.resource_path=="res://massif.gdshader" and not feuillages.has(partie.material_override):
			feuillages.append(partie.material_override)
	arbres.assign(paysage.get_meta("arbres"))
	obstacles.assign(paysage.get_meta("obstacles"))
	indexer()
	sol=paysage.get_node("Terrain").material_override
	bois=paysage.get_node("Bois").material_override
	var ui=CanvasLayer.new()
	add_child(ui)
	ui.add_child(cmd)
	cmd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for enfant in cmd.get_children():enfant.hide()
	prolongement.interface(ui)
	cmd.yaw=0.
	placer(0.)
	cmd.pitch=.155
	cam.fov=55.
	cadrer()
func placer(s):
	amie.position=pos(axe(s)-.46,s)
	corps3d.position=pos(axe(s)+.51,s)
	for a in [amie,corps3d]:a.rotation.y=PI
func abri(x,s):
	return (1.-smoothstep(2.6,6.,absf(s-33.)))*(1.-smoothstep(2.5,5.4,absf(x-axe(s))))
func ombre_sous_arbre(p):
	var resultat=abri(p.x,-p.z)
	for t in arbres:
		if absf(p.z+t.y)>t.z*6.5:continue
		var distance=Vector2(p.x-t.x-.75*t.z,-p.z-t.y+.65*t.z).length()
		resultat=maxf(resultat,1.-smoothstep(3.15*t.z,5.85*t.z,distance))
	return resultat
var recul=0.
var champ_mer=0.
func ajuster_camera(dt,deplacement):
	# Aucune correction du cadrage pendant le geste ni pendant la pause du socle.
	if cmd._vue>=0 or cmd._repos>0.:return
	var p=amie.position
	var ouverture=1.-smoothstep(4.,12.,absf(-p.z-43.+.39*p.x))
	var vers_mer=smoothstep(.35,.91,Vector3(-1,0,-.39).normalized().dot(-cam.basis.z))
	recul=lerpf(recul,smoothstep(2.7,5.1,deplacement),1.-exp(-dt*1.68))
	champ_mer=lerpf(champ_mer,ouverture*vers_mer,1.-exp(-dt*1.12))
	cam.fov=55.+6.*champ_mer
func cadrer():
	var p=amie.position
	prolongement.detail(p)
	RenderingServer.global_shader_parameter_set("heros",p)
	RenderingServer.global_shader_parameter_set("partenaire",corps3d.position)
	amie.mat.set_shader_parameter("couvert",ombre_sous_arbre(p))
	corps.set_shader_parameter("couvert",ombre_sous_arbre(corps3d.position))
	cam.rotation=Vector3(-cmd.pitch,cmd.yaw,0)
	var cible=p+Vector3.UP*1.15
	cam.position=cible+cam.basis.z*(4.65+.46*recul)
	cam.position.y=maxf(cam.position.y,hauteur(cam.position.x,-cam.position.z)+.6)
	# Profondeur et direction écran des deux silhouettes dans le repère caméra.
	var guide=cam.to_local(p+Vector3.UP*.68)
	var ami=cam.to_local(corps3d.position+Vector3.UP*.68)
	for m in feuillages:
		m.set_shader_parameter("guide",guide)
		m.set_shader_parameter("ami",ami)
	for partie in proches_camera:
		var t=partie.get_meta("arbre")
		if absf(t.z-p.z)>10. or absf(t.x-p.x)>10.:
			if not partie.visible:partie.visible=true
			continue
		var pied=Vector3(t.x,t.y,t.z)
		partie.visible=true
		for acteur in [amie,corps3d]:
			var q=Geometry3D.get_closest_point_to_segment(pied+Vector3.UP*t.w*4.8,cam.position,acteur.position+Vector3.UP)
			var rayon=t.w*lerpf(1.05,4.2,smoothstep(1.9,3.8,(q.y-pied.y)/t.w))
			if Vector2(q.x-t.x,q.z-t.z).length()<=rayon:
				partie.visible=false
				break
func borne(p,avant):
	var s=clampf(-p.z,0.,211.)
	var x=clampf(p.x,-87.,ENTREE)
	var depart2=distance_sol(avant)
	var arrivee=glisser(depart2,Vector2(x,s))
	x=clampf(arrivee.x,-87.,ENTREE)
	s=clampf(arrivee.y,0.,211.)
	if absf(-avant.z-90.)<7.1 and absf(s-90.)<7.1 and absf(avant.x)<=1.53:x=clampf(x,-1.53,1.53)
	if absf(x)>1.53:
		if -avant.z<90.:s=minf(s,eau(x)-7.4)
		else:s=maxf(s,eau(x)+7.4)
	if -avant.z>90.:
		# La rive est accessible depuis le débouché du tablier. Les limites
		# des couloirs restent continues aux embranchements.
		var limite=axe(s)-13.
		x=maxf(x,limite)
		var talus=12.-9.78*smoothstep(42.,60.,x)
		s=minf(s,lerpf(169.,rails(x)+talus,smoothstep(1.,14.,x)))
		if x>10.:s=maxf(s,lerpf(97.,rails(x)-talus,smoothstep(10.,31.,x)))
		if Vector2(x,s).distance_to(depart2)>depart2.distance_to(arrivee)+.003:return avant
	if not libre(depart2,Vector2(x,s)):return avant
	return Vector3(x,tablier(s) if absf(s-90.)<=7. and absf(x)<=1.53 else hauteur(x,s),-s)
var trace:Array[Vector3]=[]
func avance(dt,d,court):
	var p=amie.position
	var dest=borne(p+d*dt*(COURSE if court else vitesse),p)
	var b=corps3d.position
	var droite=Vector3(-d.z,0,d.x)
	var ecart=1.03 if (b-p).dot(droite)>=0 else -1.03
	var but=dest+droite*ecart-d*.6
	if absf(dest.z+90.)<14. and absf(dest.x)<2.1:but=Vector3(.65 if dest.x<0 else -.65, dest.y,dest.z+.72)
	if trace.is_empty():trace.append(p)
	if trace.back()!=dest:trace.append(dest)
	# Conserver une chaîne continue, y compris les très petits pas autour d'un tronc.
	var origine=distance_sol(b)
	for j in range(trace.size()-1,0,-1):
		if libre(origine,distance_sol(trace[j])):
			trace=trace.slice(j)
			break
	var jalon=distance_sol(trace.front())
	var detour=trace.size()>1 or not libre(origine,distance_sol(but))
	if detour:but=trace.front()
	if d.is_zero_approx() and b.distance_to(dest)<1.9:but=b
	but.y=b.y
	var budget=dt*minf(6.4,vitesse+2.)
	var q=b.move_toward(but,budget)
	var diff=Vector3(q.x-dest.x,0,q.z-dest.z)
	if diff.length()<.79:
		var recul=Vector3(b.x-dest.x,0,b.z-dest.z)
		q=dest+(recul if diff.length()<.18 else diff).normalized()*.79
	q=borne(q,b)
	if not libre(distance_sol(q),jalon):
		var marge=maxf(0.,origine.distance_to(distance_sol(dest))-.72)
		q=borne(b.move_toward(Vector3(jalon.x,b.y,-jalon.y),minf(budget,marge)),b)
	pas.avancer(amie,amie.mat,dest,dt,court,1.)
	suite.avancer(corps3d,corps,q,dt,court,1.)
	prolongement.actualiser(dest,dt)
	cmd.suivre(dt,dest-p)
	ajuster_camera(dt,dest.distance_to(p)/maxf(dt,.00001))
	cadrer()
var demande=0.
var v0=0.
var temps=0.
var direction=Vector3.ZERO
var ambiance
func _process(dt):
	dt=minf(dt,.1)
	var d=pilotage(dt)
	if mission and not cmd.visible:return
	var avant_pas=amie.position
	var force=d.length()
	sprint=force>=(.70 if sprint else .85)
	var but=COURSE if sprint else 2.2*minf(force/.8,1.)
	if force<=.12:but=0.
	else:direction=Vector3(d.x,0,d.y).normalized().rotated(Vector3.UP,cmd.yaw)
	if not is_equal_approx(but,demande):
		demande=but
		v0=vitesse
		temps=0.
	temps=minf(temps+dt,.2)
	vitesse=lerpf(v0,demande,temps/.2)
	avance(dt,direction*vitesse/COURSE if sprint else direction,sprint)
	if automatique:
		attente = attente+dt if avant_pas.distance_to(amie.position)<dt*.15 else 0.
		if attente>1.: automatique=false
	if OS.has_feature("web"):
		if not ambiance:ambiance=JavaScriptBridge.get_interface("paysageSonore")
		if ambiance:
			var p=amie.position
			var cote=Vector3(-1,0,-.39).normalized().dot(-cam.basis.z)
			var fenetre=1.-smoothstep(5.,20.,absf(-p.z-43.+.39*p.x))
			var mer=maxf(fenetre*(.2+.8*smoothstep(-.3,1.,cote)),smoothstep(30.,88.,-p.x))
			var rive=1.-smoothstep(4.,25.,absf(-p.z-eau(p.x)))
			ambiance.suivre(mer,rive,pas.contact,suite.contact,-p.z,-corps3d.position.z,pas.elan,suite.elan,1.-smoothstep(4.,ENTREE,p.x)*smoothstep(110.,155.,-p.z))

func rivages():
	var roseaux=Lot.new()
	for cote in [-1,1]:
		for i in 4:nature.rive(roseaux,-31.+i*15.5,-15.5+i*15.5,cote)
	for i in 24:
		var s=r(2.,77.)
		var x=axe(s)+r(-.36,.36)
		var t=r(.024,.067)
		galet(pos(x,s),t,t*.76,t*.35,Color(.85,.76,.61),5)
	var haie=Lot.new()
	for i in 7:
		var x=-43.+i*13.
		var s=r(102.,118.)
		for j in 10:
			var a=x+j*.87
			var b=s+.62*sin(a*.54)+r(-.22,.22)
			if absf(a-axe(s))<4.2:continue
			var p=pos(a,b)
			var z=r(1.62,3.25)
			touffe(haie,p-Vector3.UP*.48,z,z*.69,r(-.56,.56),Color(.81,.91,.75))
		for j in 4:
			var a=x+r(-1.7,1.7)
			if absf(a-axe(s))<4.6:continue
			var p=pos(a,s-r(1.,4.))
			var t=r(.46,1.35)
			obstacles.append(Vector3(a,-p.z,t+.35))
			galet(p,t,t*.75,t*.84,Color(.71,.66,.55),7)
			for k in 6:nature.touffe(roseaux,p+radial(k)*t,.38,.16)
	haie.installer(self,feuilles)
	roseaux.installer(self,mat("brins",{}))
	get_child(-1).visibility_range_end=39.

func herbage():
	var herbe=mat("brins",{})
	for j in 8:
		var lot=Lot.new()
		nature.chemin(lot,j*10.4,(j+1)*10.4)
		lot.installer(self,herbe)
		get_child(-1).visibility_range_end=24.

func resolution():
	# Plafonne la surface de rendu 3D Retina, l’interface reste nette.
	var vue3d=get_viewport()
	var pixels=vue3d.get_visible_rect().size
	vue3d.scaling_3d_scale=clampf(sqrt(1100000./maxf(1.,pixels.x*pixels.y)),.45,1.)
# Porte sud vue du chemin. Les deux tours partagent la maçonnerie des pavés.
func porte():
	var mur=Lot.new()
	var creme=Color(1.,.876,.676)
	var miel=Color(.87,.628,.407)
	var bleu=Color(.085,.35,.76)
	var dore=Color(1.,.69,.13)
	var centre=Vector3(0,5.,6.6)
	var arche=centre+Vector3.UP*2.7
	var rayon=2.22
	for cote in [-1,1]:
		var muraille=centre+Vector3(17*cote,0,.8)
		boite(mur,muraille+Vector3.UP*2.,Vector3(26,5.5,2.),creme)
		boite(mur,muraille+Vector3.UP*4.68,Vector3(26,.24,2.38),miel)
		for j in 21:
			boite(mur,muraille+Vector3((j-10)*1.25,5.13,-.57),Vector3(.68,.77,.96),creme)
		var base=centre+Vector3(cote*4.18,0,0)
		tour(mur,base,-.8,6.,1.65,1.65,creme)
		for y in [.18,3.8,5.76,6.17]:
			tour(mur,base,y-.16,y,1.81,1.81,miel)
			tour(mur,base,y,y+.15,1.87,1.86,creme)
		for a in [-.84,0.,.84]:
			var p=base+Vector3(1.67*sin(a),4.8,-1.67*cos(a))
			var d=radial(a)*.155
			mur.quad(p-d-Vector3.UP*.58,p+d-Vector3.UP*.58,p+d+Vector3.UP*.58,p-d+Vector3.UP*.58,Color(.18,.16,.19))
		for j in 8:
			var bas=j*PI/16.
			var haut=(j+1)*PI/16.
			tour(mur,base,6.26+sin(bas)*1.94,6.26+sin(haut)*1.94,1.78*cos(bas),1.78*cos(haut),bleu*(.87+.05*j))
		tour(mur,base,8.11,8.38,.29,.12,dore)
		tour(mur,base,8.38,9.7,.039,.037,dore)
		for j in 9:
			var a=base+Vector3(.18*j,9.57+.087*sin(j*.8),.16*sin(j*.69))
			var b=base+Vector3(.18*(j+1),9.57+.087*sin((j+1)*.8),.16*sin((j+1)*.69))
			mur.quad(a,b,b-Vector3.UP*.66,a-Vector3.UP*.66,bleu*(1.+.19*sin(j*.8)))
		boite(mur,centre+Vector3(cote*2.79,1.31,0),Vector3(1.15,2.78,1.78),creme)
		boite(mur,arche+Vector3(cote*2.89,1.43,0),Vector3(1.34,2.88,1.47),creme)
		boite(mur,arche+Vector3(cote*2.55,0,-.24),Vector3(.94,.24,1.86),miel)
	# Voussoirs, intrados et vantail en retrait.
	for j in 24:
		var a=radial(PI*j/24.)
		var b=radial(PI*(j+1)/24.)
		a=Vector3(a.x,a.z,0)
		b=Vector3(b.x,b.z,0)
		var p=arche+a*rayon
		var q=arche+b*rayon
		var f=Vector3.FORWARD*.94
		mur.quad(p+f,q+f,q-f,p-f,miel*.65)
		mur.quad(p+f,q+f,arche+b*2.65+f,arche+a*2.65+f,creme*(1. if j%2 else .89))
		mur.quad(p+f*.79,q+f*.79,arche+Vector3(q.x,2.93,0)+f*.79,arche+Vector3(p.x,2.93,0)+f*.79,creme)
	boite(mur,centre+Vector3(0,5.65,0),Vector3(7,.25,1.96),miel)
	for j in 7:boite(mur,centre+Vector3(j-3,6.,-.42),Vector3(.58,.65,1.),creme)
	for j in 16:
		var x=(j-7.5)*.278
		var h=2.82+sqrt(rayon*rayon-x*x)
		boite(branches,centre+Vector3(x,h*.5,.34),Vector3(.275,h,.26),Color(.58,.43,.32)*r(.76,.97))
	for cote in [-1,1]:
		for y in [.64,2.33,3.44]:
			boite(mur,centre+Vector3(cote*1.08,y,.16),Vector3(2.,.105,.12),Color(.18,.17,.22))
		boite(mur,centre+Vector3(cote*.19,1.58,.11),Vector3(.16,.3,.16),dore)
	mur.installer(self,roc)
	get_child(-1).visibility_range_end=82.

func tour(lot,p,y1,y2,r1,r2,c):
	for i in 24:
		var a=radial(TAU*i/24.)
		var b=radial(TAU*(i+1)/24.)
		var k=.81-.21*a.x-.09*a.z
		lot.quad(p+a*r1+Vector3.UP*y1,p+b*r1+Vector3.UP*y1,p+b*r2+Vector3.UP*y2,p+a*r2+Vector3.UP*y2,c*k)

# Dans l'iframe du jeu web, l'histoire appartient au parent. Sans missionSud,
# la même scène reste un essai autonome et ne déclenche aucun combat.
var mission
var automatique := false
var attente := 0.
var dernier_signal := -1
var recherche := 0.

func ouvrir_mission():
	if not mission.fille:
		# La caméra suit le premier emplacement, quel que soit l'avatar choisi.
		var second = corps3d.get_child(0)
		var modele = second.mesh
		second.mesh = amie.mesh
		amie.mesh = modele
		var materiau = corps
		corps = amie.mat
		amie.mat = materiau
		second.material_override = corps
		amie.material_override = amie.mat
	var etat = mission.etat
	if etat:
		amie.position = Vector3(etat.x,etat.y,etat.z)
		corps3d.position = Vector3(etat.bx,etat.by,etat.bz)
		amie.rotation.y = etat.angle
		corps3d.rotation.y = etat.autre
		cmd.yaw = etat.vue
		cmd.pitch = etat.haut
		prolongement.dit = etat.dit
		cadrer()
	if mission.retour:
		prolongement.dit = true
	mission.pret()

func pilotage(dt):
	if not mission and OS.has_feature("web"):
		recherche -= dt
		if recherche <= 0.:
			recherche = .25
			mission = JavaScriptBridge.get_interface("missionSud")
			if mission: ouvrir_mission()
	if not mission: return cmd.dir
	var p = amie.position
	var q = corps3d.position
	var ici = distance_sol(p)
	var arrive = ici.distance_to(Vector2(ENTREE,rails(ENTREE))) < 3.2
	var porte = ici.length() < 3.
	var retour = mission.retour
	if mission.centrer:
		mission.centrer = false
		cmd.yaw = amie.rotation.y - PI
		cmd.pitch = .155
	if mission.guider:
		mission.guider = false
		automatique = not automatique
		attente = 0.
	var bloque = mission.bloque()
	if bloque != (not cmd.visible): cmd.libre(not bloque)
	if bloque or cmd.dir.length()>.12 or (porte if retour else arrive):
		automatique = false
	var signalement = int(arrive)+2*int(automatique)+4*int(porte)
	mission.positionner(p.x,p.y,p.z,q.x,q.y,q.z,amie.rotation.y,corps3d.rotation.y,cmd.yaw,cmd.pitch,prolongement.dit)
	if signalement != dernier_signal:
		dernier_signal = signalement
		mission.changer(arrive,automatique,porte)
	if not automatique: return Vector2.ZERO if bloque else cmd.dir
	# Le guidage utilise les mêmes collisions et le même mouvement que le pouce.
	var cible:Vector2
	var sur_rails = (ici.x > -6.9 and ici.y > FOURCHE-4.) if retour else (ici.y > FOURCHE-.7 and ici.x > -9.)
	if sur_rails:
		var x = clampf(ici.x+(-2. if retour else 2.),-7.5,ENTREE)
		cible = Vector2(x,rails(x))
	else:
		var s = clampf(ici.y+(-2. if retour else 2.),0.,FOURCHE)
		cible = Vector2(axe(s),s)
	var cap = Vector2(cible.x-ici.x,ici.y-cible.y).normalized()
	if cmd._vue < 0 and cmd._repos <= 0.:
		cmd.yaw = lerp_angle(cmd.yaw,atan2(-cap.x,-cap.y),1.-exp(-dt*3.))
	return cap.rotated(cmd.yaw)
