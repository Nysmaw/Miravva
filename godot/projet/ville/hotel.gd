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
const ROSE=Color("df9075")
const BRIQUE=Color("b75331")
const TOUR=Vector3(-7.7,0,-.55)
var loin:=false

func _ready():
	if has_node("Palais"): return
	m.arches(10)
	m.tour("Disque",[Vector2(.5,0),Vector2(.5,.94),Vector2(.48,1),Vector2(0,1)],24)
	m.tour("Fleche",[Vector2(1.414,0),Vector2(.05,1)],4)
	m.tour("Cloche",[Vector2(.54,0),Vector2(.38,.17),Vector2(.27,.75),Vector2(.0,.85)],14)
	m.prisme("Merlon",[Vector2(-.5,0),Vector2(.5,0),Vector2(.5,.52),Vector2(.28,.61),Vector2(0,1),Vector2(-.28,.61),Vector2(-.5,.52)])
	# Les deux contre-courbes de l'accolade.
	var arc:=PackedVector2Array([Vector2(-1,0),Vector2(-.96,.28),Vector2(-.83,.5),Vector2(-.61,.64),Vector2(-.32,.72),Vector2(-.15,.82),Vector2(0,1.08)])
	for i in range(5,-1,-1): arc.append(Vector2(-arc[i].x,arc[i].y))
	arc.append_array([Vector2(1,1.22),Vector2(-1,1.22)])
	m.prisme("Accolade",arc)
	for simple in [false,true]:
		loin=simple
		palais()
		assembler()
		campanile()
		assembler(true)

# Une surface opaque par distance. Même centre de bascule pour les deux.
func assembler(tour:=false):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for type in m.lots:
		var tab=m.formes[type].surface_get_arrays(0)
		for piece in m.lots[type]:
			var t:Transform3D=piece[0]
			var normale:=t.basis.inverse().transposed()
			st.set_color(piece[1])
			for i in tab[Mesh.ARRAY_INDEX]:
				st.set_normal((normale*tab[Mesh.ARRAY_NORMAL][i]).normalized())
				st.add_vertex(t*tab[Mesh.ARRAY_VERTEX][i])
	st.index()
	var g:=MeshInstance3D.new()
	g.name="Silhouette" if loin else "Palais"
	if tour:
		g.name="Tour"+g.name
		g.add_to_group("interieur")
	g.mesh=st.commit()
	g.material_override=m.mat
	g.custom_aabb=AABB(Vector3(-10,-.1,-4),Vector3(17,20,9))
	if loin:
		g.visibility_range_begin=75
	else:
		g.visibility_range_end=75
	add_child(g)
	m.lots.clear()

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

func palais():
	bloc(0,1.5,-1.2,12,3,4.6,PIERRE)
	bloc(0,3.04,0,12.24,.22,7.14,IVOIRE)
	bloc(0,4.29,-.48,12,2.3,6.04,SABLE)
	bloc(0,7.3,0,12,3.7,7,ROSE)
	if not loin:
		solide(Vector3(0,1.5,-1.2),Vector3(12,3,4.6))
		solide(Vector3(0,6,0),Vector3(12,6.14,7))
		solide(TOUR+Vector3.UP*6,Vector3(3.4,12,3.4))
	for y in [3.19,5.47,9.12]:
		bloc(0,y,0,12.31,.16,7.31,IVOIRE)
		if not loin: bloc(0,y-.14,0,12.13,.12,7.13,PIERRE)
	for niveau in 2:
		var nombre:=7 if niveau==0 else 14
		var pas:=11.5/nombre
		var pied:=0. if niveau==0 else 3.27
		var haut:=2.04 if niveau==0 else 4.54
		var d:=.34 if niveau==0 else .15
		for i in nombre+1:
			var x:float=i*pas-5.75
			m.pose(Vector3(x,(haut+pied)/2,3.24),Vector3(d,haut-pied,d),IVOIRE,"Pierre" if loin else "Colonne")
			if not loin:
				for h in [haut-.07,pied+.09]:
					bloc(x,h,3.24,d*1.52,.15,d*1.52,PIERRE)
					bloc(x,h+.084,3.24,d*1.32,.05,d*1.32,IVOIRE)
				if niveau==0: solide(Vector3(x,1,3.24),Vector3(.4,2,.4))
			if i==nombre: continue
			x+=pas*.5
			if not loin or not niveau:
				m.pose(Vector3(x,haut,3.24),Vector3(pas*.501,.76 if not niveau else .41,.4),IVOIRE,"Accolade")
			else: bloc(x,4.75,3.24,pas,.42,.3,IVOIRE)
			if niveau:
				bloc(x,5.18,3.24,pas,.4,.39,IVOIRE)
				if not loin:
					for j in 4:
						var v:=Vector2.from_angle(PI*.5*j)*.109
						m.pose(Vector3(x+v.x,5.16+v.y,3.45),Vector3(.207,.207,.04),OMBRE,"Fleurs")
					bloc(x,3.67,3.22,pas,.065,.16,IVOIRE)
					for dx in [-.2,0,.2]: bloc(x+dx,3.45,3.22,.058,.4,.055,PIERRE)
			elif not loin and i!=3: baie(x,1.79,1.11,.36)
	bloc(0,1.29,1.16,2.13,2.58,.12,OMBRE)
	if not loin:
		for i in 12:
			bloc((i-5.5)*.167,1.23,1.24,.159,2.46,.08,CUIVRE if i%2 else Color("af5028"))
		for s in [-1,1]:
			bloc(s*1.16,1.31,1.24,.22,2.62,.24,IVOIRE)
			bloc(s*.14,1.11,1.32,.075,.27,.12,OR)
			for y in [.42,1.98]: bloc(s*.51,y,1.29,.94,.085,.05,NUIT)
		bloc(0,2.65,1.24,2.7,.18,.39,IVOIRE)
	for cote in 4:
		m.rotation=Basis(Vector3.UP,cote*PI/2)
		m.origine=m.rotation.z*(3.5 if cote%2==0 else 6.)
		var n:=3 if cote%2 else 5
		for i in n:
			var x:float=(i-(n-1)*.5)*2.29
			var centre:bool=cote==0 and i==2
			if loin:
				bloc(x,7.18,.05,1.42 if centre else .86,1.9,.13,NUIT)
			else:
				baie(x,7.62,.03,.69 if centre else .56)
				if cote:
					baie(x,2.,0,.47)
					baie(x,4.57,-.96 if cote==2 else 0.,.39)
		var total:=12 if cote%2 else 21
		for i in total:
			var x:float=(i-(total-1)*.5)*.568
			m.pose(Vector3(x,9.52 if loin else 9.19,0),Vector3(.41,.69,.27),IVOIRE,"Pierre" if loin else "Merlon")
		if not loin:
			for i in (10 if cote%2 else 18):
				for j in 5:
					var x:float=(i-(4.5 if cote%2 else 8.5))*.632+(j%2-.5)*.316
					m.pose(Vector3(x,5.94+j*.63,.002),Vector3(.39,.39,.01),Color("f7c39e"),"Pierre",Basis(Vector3.BACK,PI/4))
	m.rotation=Basis.IDENTITY
	m.origine=Vector3.ZERO
	bloc(0,5.92,4.06,3.69,.2,1.35,IVOIRE)
	bloc(0,6.64,4.66,3.55,.105,.15,IVOIRE)
	if not loin:
		for i in 15:
			bloc((i-7)*.241,6.31,4.66,.088,.59,.092,PIERRE)
		for s in [-1,1]:
			bloc(s*1.7,6.64,4.06,.14,.12,1.2,IVOIRE)
			for i in 5: bloc(s*1.7,6.31,3.62+i*.21,.09,.59,.09,PIERRE)
			bloc(s*1.38,5.62,3.94,.26,.38,1.03,PIERRE)
		m.origine=Vector3(0,9.17,3.58)
		m.rotation=Basis.IDENTITY.scaled(Vector3.ONE*.78)
		embleme()
		m.origine=Vector3.ZERO
		m.rotation=Basis.IDENTITY

func embleme():
	# Médaillon émaillé et goutte en relief.
	for anneau in [[2.24,1.98,SABLE],[2.30,1.84,OR],[2.35,1.69,NUIT],[2.38,1.53,MER]]:
		m.pose(Vector3(0,0,anneau[0]-2.24),Vector3(anneau[1],.085,anneau[1]),anneau[2],"Disque",Basis(Vector3.RIGHT,PI/2))
	var goutte:=PackedVector2Array([Vector2(0,.66),Vector2(-.34,.08)])
	for i in 21:
		goutte.append(Vector2(0,-.126)+Vector2.from_angle(PI*.84+i*1.32*PI/20)*.4)
	m.prisme("Embleme",goutte)
	m.pose(Vector3(0,0,.27),Vector3(.99,.99,.09),IVOIRE,"Embleme")

func campanile():
	m.origine=TOUR
	bloc(0,5.75,0,3.4,11.5,3.4,BRIQUE)
	for y in [.25,1.,11.25,11.55,14.24,14.55]:
		bloc(0,y,0,3.73,.27,3.73,IVOIRE if y!=11.25 else SABLE)
	for i in 4:
		m.rotation=Basis(Vector3.UP,i*PI/2)
		for s in [-1,1]:
			bloc(s*1.47,12.95,1.48,.46,2.65,.46,IVOIRE)
			bloc(s*1.51,6,1.71,.32,10,.12,CUIVRE)
		if not loin:
			for j in 45:
				bloc(0,1.23+j*.221,1.706,2.72,.016,.018,Color("d98054"))
			for j in [-1,0,1]:
				m.pose(Vector3(j*.88,13.55,1.5),Vector3(.442,.51,.36),IVOIRE,"Voute")
			for s in [-1,1]:
				m.pose(Vector3(.44*s,12.59,1.5),Vector3(.19,2,.19),IVOIRE,"Colonne")
				bloc(.44*s,13.51,1.5,.27,.15,.28,PIERRE)
			for y in [2.4,4.7,7.]:
				bloc(0,y,1.723,.21,.76,.06,NUIT)
				bloc(0,y-.4,1.74,.34,.08,.18,PIERRE)
	m.rotation=Basis.IDENTITY
	m.pose(Vector3(0,14.65,0),Vector3(1.92,4.,1.92),MER,"Fleche",Basis(Vector3.UP,PI/4))
	m.pose(Vector3(0,18.79,0),Vector3.ONE*.5,OR,"Fleurs")
	m.pose(Vector3(0,12.51,0),Vector3(1.37,1.78,1.37),OR,"Cloche")
	m.pose(Vector3(0,12.42,0),Vector3.ONE*.35,CUIVRE,"Fleurs")
	if not loin: horloge()
	else: bloc(0,9.55,1.72,1.9,1.9,.12,MER)
	m.origine=Vector3.ZERO

func horloge():
	m.origine+=Vector3(0,9.55,1.76)
	for couche in [[0,2.56,IVOIRE],[.09,2.36,OR],[.18,2.22,NUIT]]:
		m.pose(Vector3(0,0,couche[0]),Vector3(couche[1],.094,couche[1]),couche[2],"Disque",Basis(Vector3.RIGHT,PI/2))
	for i in 12:
		var r:=Basis(Vector3.BACK,PI*i/6.)
		m.pose(Vector3(0,0,.29)+r.y*.996,Vector3(.047,.128,.045),OR,"Pierre",r)
	for aiguille in [[.72,.58],[-1.02,.76]]:
		var r:=Basis(Vector3.BACK,aiguille[0])
		m.pose(Vector3(0,0,.36)+r.y*aiguille[1]*.5,Vector3(.054,aiguille[1],.05),OR,"Pierre",r)
	m.pose(Vector3(0,0,.41),Vector3.ONE*.2,OR,"Fleurs")
	m.pose(Vector3(-.72,0,.31),Vector3(.37,.37,.05),Color("68dffe"),"Embleme")
	m.prisme("Flamme",[Vector2(-.15,0),Vector2(-.06,.1),Vector2(-.1,.24),Vector2(.07,.1),Vector2(.08,.15),Vector2(.16,0),Vector2(.11,-.13),Vector2(0,-.17),Vector2(-.12,-.12)])
	m.pose(Vector3(.72,0,.31),Vector3(.95,.95,.055),Color("ff682e"),"Flamme")
	m.pose(Vector3(0,-.7,.3),Vector3(.27,.27,.06),OR,"Pierre",Basis(Vector3.BACK,PI/4))
	for j in [-1,0,1]:
		bloc(0,.71+j*.085,.31,.4-j*j*.1,.044,.04,IVOIRE)
