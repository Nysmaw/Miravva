@tool
extends Node3D
## Le bâtiment regarde le pont (+Z). La hauteur 0 correspond au quai.
const Lots = preload("res://ville/academie_lots.gd")
const H = 1.8
const SEUIL = 23.0
const IVOIRE = Color("ffeccc")
const SABLE = Color("e1ac72")
const CREME = Color("ffe0ac")
const OCRE = Color("c2773a")
const BOIS = Color("99442a")
const OR = Color("ffb52e")
const NUIT = Color("183754")
const BLEU = Color("0561d9")
const CIEL = Color("1889fa")
const VERT = Color("459337")
var m := Lots.new()
var proche := true
var rng := RandomNumberGenerator.new()
var murs: StaticBody3D
var sol: StaticBody3D

func groupe(nom:String) -> Node3D:
	var g := Node3D.new()
	g.name = nom
	add_child(g)
	return g

func _ready():
	if has_node("Terrasse"):
		return
	sol = StaticBody3D.new()
	sol.name = "SolEtLimites"
	add_child(sol)
	murs = StaticBody3D.new()
	murs.name = "MursEtPlafonds"
	murs.collision_layer = 3
	add_child(murs)
	rng.seed = 217
	ile()
	pont()
	m.termine(groupe("Terrasse"))
	for detail in [true,false]:
		proche = detail
		m = Lots.new()
		m.origine = Vector3.UP*H
		m.arches(16 if detail else 10)
		batiment()
		if detail:
			m.termine(groupe("Galeries"),0,SEUIL)
		else:
			m.termine(groupe("VueLointaine"),SEUIL)
	m = Lots.new()
	m.origine = Vector3.UP*H
	cour()
	m.termine(groupe("Jardins"))
	if not Engine.is_editor_hint():
		socle = get_parent().get_node_or_null("Socle")
		debut_histoire.call_deferred()
	process_priority = 10
	set_process(socle != null)
	var sphere := SphereShape3D.new()
	sphere.radius = .16
	protection.shape = sphere
	protection.collision_mask = 2

func limite(p:Vector3, taille:Vector3, mur:=false, rot:=Basis.IDENTITY):
	var b := BoxShape3D.new()
	b.size = taille
	var c := CollisionShape3D.new()
	c.shape = b
	c.transform = Transform3D(rot,p)
	if mur:
		murs.add_child(c)
	else:
		sol.add_child(c)

func bloc(p:Vector3,taille:Vector3,c:Color,rot:=Basis.IDENTITY):
	m.pose(p,taille,c,"Pierre",rot)

func rond(p:Vector3,d:float,h:float,c:Color):
	m.pose(p,Vector3(d,h,d),c,"Colonne")

func rempart(a:Vector3,b:Vector3):
	var n := ceili(a.distance_to(b)/1.35)
	var pas := (b-a)/n
	var rot := Basis(Vector3.UP,atan2(pas.x,pas.z))
	limite((a+b)*.5+Vector3.UP,Vector3(.4,3.,a.distance_to(b)+.03),false,rot)
	for i in n:
		bloc(a+pas*(i+.5),Vector3(.48,.4,pas.length()-.018),CREME,rot)
	for i in range(0,n,3):
		var p := a+pas*i
		bloc(p+Vector3.UP*.43,Vector3(.41,.6,.41),SABLE)
		bloc(p+Vector3.UP*.68,Vector3(.48,.1,.48),BLEU)
		bloc(p+Vector3.UP*.77,Vector3(.52,.11,.52),IVOIRE)

func ile():
	var pavage := ShaderMaterial.new()
	pavage.shader = preload("res://ville/dalles.gdshader")
	pavage.set_shader_parameter("roche",preload("res://assets/roche.jpg"))
	# Un dallage par niveau, sans joints de collision à l'intérieur.
	for niveau in [[35.,36.,2.,0.],[30.,27.,.5,H]]:
		var taille := Vector3(niveau[0],niveau[3]+1.65,niveau[1])
		var centre := Vector3(0,niveau[3]-taille.y*.5,niveau[2])
		var dalle := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = taille
		box.material = pavage
		dalle.mesh = box
		dalle.position = centre
		dalle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dalle)
		limite(Vector3(0,niveau[3]-.24,niveau[2]),Vector3(taille.x,.48,taille.z))
	# Le côté du marché (est) reste fermé sur toute la longueur.
	for v in [[17.3,-15.8,19.8,0.,2.65],[14.84,-12.84,13.84,H,3.8]]:
		for s in [-1,1]:
			rempart(Vector3(s*v[0],v[3],v[1]),Vector3(s*v[0],v[3],v[2]))
			rempart(Vector3(s*v[4],v[3],v[2]),Vector3(s*v[0],v[3],v[2]))
		rempart(Vector3(-v[0],v[3],v[1]),Vector3(v[0],v[3],v[1]))
	for s in [-1,1]:
		# Liserés et deux jardinières de part et d'autre du grand escalier.
		for y in [.18,1.52,1.73]:
			bloc(Vector3(s*9.4,y,14.04),Vector3(11.25,.13,.22),SABLE if y<1.6 else IVOIRE)
		for x in [6.,10.,13.5]:
			var p := Vector3(s*x,0,15.2)
			limite(p+Vector3.UP*.42,Vector3(2.4,.84,1.3))
			bloc(p+Vector3.UP*.32,Vector3(2.4,.64,1.3),CREME)
			bloc(p+Vector3.UP*.63,Vector3(2.54,.12,1.4),IVOIRE)
			bloc(p+Vector3.UP*.78,Vector3(2.27,.25,1.19),VERT)
			for j in 17:
				var fleur := p+Vector3(rng.randf_range(-.99,.99),rng.randf_range(.9,1.12),rng.randf_range(-.44,.44))
				m.pose(fleur,Vector3(.52,.38,.45),Color("38872b"),"Fleurs")
				m.pose(fleur+Vector3.UP*.15,Vector3(.31,.24,.31),Color("fe588a") if j%2 else Color("de1f2c"),"Fleurs")
	for i in 12:
		# La chaussée reçoit la projection. N’y imprimer que les rampes et les piliers.
		if OS.has_environment("OMBRES_TMP"):
			break
		var h := H*(i+1)/12.
		bloc(Vector3(0,h*.5-.035,18.2-(i+.5)*.35),Vector3(7.6,h-.07,.35),SABLE)
		bloc(Vector3(0,h-.039,18.2-(i+.5)*.35),Vector3(7.66,.08,.374),IVOIRE)
	var rot := Basis(Vector3.RIGHT,atan2(H,4.2))
	var l := Vector2(4.2,H).length()
	var axe := Vector3(0,H*.5,16.1)
	limite(axe-rot.y*.14,Vector3(7.6,.28,l+.006),false,rot)
	for s in [-1,1]:
		var p: Vector3 = axe+Vector3.RIGHT*3.79*s
		limite(p,Vector3(.44,4.4,4.5))
		bloc(p+Vector3.UP*.36,Vector3(.56,1.22,l+.2),CREME,rot)
		bloc(p+Vector3.UP*.99,Vector3(.68,.16,l+.24),IVOIRE,rot)
		for z in [14.,18.2]:
			var y := H if z<15 else 0.
			bloc(Vector3(s*3.8,y+.36,z),Vector3(.78,1.55,.8),SABLE)
			bloc(Vector3(s*3.8,y+1.15,z),Vector3(.88,.16,.9),IVOIRE)
			rond(Vector3(s*3.8,y+1.33,z),.46,.24,OR)

func pont():
	var centre := Vector3(0,0,25.5)
	limite(centre-Vector3.UP*.22,Vector3(5.4,.44,11.02))
	for i in 22:
		bloc(Vector3(0,-.157,20.25+i*.5),Vector3(5.4,.314,.495),CREME if i%2 else IVOIRE)
	for s in [-1,1]:
		var p: Vector3 = centre+Vector3.RIGHT*2.52*s
		limite(p+Vector3.UP,Vector3(.45,3.,11.45))
		bloc(p+Vector3.UP*.095,Vector3(.41,.28,11.),SABLE)
		bloc(p+Vector3.UP*.77,Vector3(.47,.16,11.),IVOIRE)
		bloc(p+Vector3.UP*.65,Vector3(.38,.09,11.),BLEU)
		for i in 32:
			rond(p+Vector3(0,.42,-5.32+i*.343),.19,.47,CREME)
		for z in [20.,25.5,31.]:
			var q := Vector3(s*2.52,0,z)
			bloc(q+Vector3.UP*.42,Vector3(.64,1.15,.62),CREME)
			bloc(q+Vector3.UP,Vector3(.71,.14,.71),IVOIRE)
			rond(q+Vector3.UP*1.14,.42,.18,BLEU)
			m.pose(q+Vector3.UP*1.36,Vector3.ONE*.41,OR,"Fleurs")
	for z in [20.,25.5,31.]:
		bloc(Vector3(0,-.91,z),Vector3(5.52,1.78,.74),SABLE)
	for z in [22.75,28.25]:
		for i in 18:
			var a := PI*(i+.5)/18.
			var p := Vector3(0,-1.62+1.2*sin(a),z+2.42*cos(a))
			bloc(p,Vector3(5.49,.42,.45),CREME if i%2 else SABLE,Basis(Vector3.RIGHT,atan2(1.2*cos(a),2.42*sin(a))))

func solide(p:Vector3,taille:Vector3,c:Color):
	bloc(p,taille,c)
	if proche:
		limite(m.origine+m.rotation*p,taille,true,m.rotation)

func colonne(x:float,z:float,h:float,r:float):
	var p := Vector3(x,0,z)
	rond(p+Vector3.UP*h*.5,2.*r,h,CREME)
	if proche:
		limite(m.origine+m.rotation*(p+Vector3.UP*h*.5),Vector3(r*2.35,h,r*2.35))
		for y in [.11,.29,h-.25,h-.08]:
			var d := r*(2.85 if y<.15 or y>h-.1 else 2.45)
			bloc(p+Vector3.UP*y,Vector3(d,.17,d),IVOIRE if y!=h-.25 else SABLE)
		rond(p+Vector3.UP*.43,2.25*r,.07,OCRE)
		rond(p+Vector3.UP*(h-.43),2.21*r,.075,OCRE)

func arche(x:float,z:float,h:float,r:float,ep:float):
	var p := Vector3(x,h,z)
	m.pose(p,Vector3(r,r,ep),CREME,"Voute")
	for s in [-1,1]:
		m.pose(p+Vector3.BACK*s*ep*.5,Vector3(r,r,.11),IVOIRE,"Moulure")
		if proche:
			m.pose(p+Vector3.BACK*s*(ep*.5+.045),Vector3(.961*r,.961*r,.048),SABLE,"Moulure")
			bloc(p+Vector3(0,r*1.065,s*ep*.52),Vector3(.22,.37,.22),OCRE)
	# Le haut de la baie et ses écoinçons protègent la caméra.
	if proche:
		for i in 12:
			var u := (i+.5)/6.-1.
			var bas := sqrt(1.-u*u)*r
			var taille := Vector3(r/6.+.005,1.22*r-bas,ep)
			limite(m.origine+m.rotation*(p+Vector3(u*r,bas+taille.y*.5,0)),taille,true,m.rotation)

func fenetre(p:Vector3,r:float,rot:=Basis.IDENTITY):
	var v := rot.z
	m.pose(p,Vector3(r,r,.08),SABLE,"Baie",rot)
	m.pose(p+v*.055,Vector3(r*.77,r*.83,.066),NUIT,"Baie",rot)
	if proche:
		m.pose(p+v*.094,Vector3(r*.061,2.26*r,.06),OCRE,"Pierre",rot)
		m.pose(p+v*.105-Vector3.UP*r*1.88,Vector3(r*2.47,.115,.22),IVOIRE,"Pierre",rot)
		m.pose(p+v*.082,Vector3(.85*r,.85*r,.065),IVOIRE,"Moulure",rot)

func toit(x:float,y:float,z:float,largeur:float,prof:float,montee:float):
	var l := Vector2(prof*.5,montee).length()
	for s in [-1,1]:
		var rot := Basis(Vector3.RIGHT,atan2(montee,prof*.5)*s)
		bloc(Vector3(x,y+montee*.5,z+s*prof*.25),Vector3(largeur,.17,l),BLEU,rot)
		bloc(Vector3(x,y,z+s*prof*.5),Vector3(largeur+.08,.18,.18),IVOIRE)
		for t in [-1,1]:
			bloc(Vector3(x+t*largeur*.5,y+montee*.5,z+s*prof*.25),Vector3(.15,.24,l+.07),IVOIRE,rot)
	bloc(Vector3(x,y+montee,z),Vector3(largeur+.12,.23,.22),IVOIRE)
	m.pose(Vector3(x,y,z),Vector3(prof*.5,montee,largeur-.1),CREME,"Fronton",Basis(Vector3.UP,PI/2))

func galerie(largeur:float,n:int,haut:bool,ouvert:bool):
	# Le côté cour est à +Z, le mur extérieur à -Z.
	var pas := largeur/n
	var h := 2.86
	var r := pas*.5
	var linteau := h+1.22*r
	var y := 6.65 if haut else 5.26
	for i in n+1:
		colonne(-largeur*.5+i*pas,1.28,h,.22)
	for i in n:
		var x := -largeur*.5+(i+.5)*pas
		arche(x,1.28,h,r,.43)
		if ouvert:
			arche(x,-1.23,h,r,.49)
			colonne(x-r,-1.23,h,.235)
		else:
			fenetre(Vector3(x,2.36,-1.55),.66,Basis(Vector3.UP,PI))
			fenetre(Vector3(x,2.36,-1.04),.68)
		if haut:
			for z in [-1,1]:
				for dx in [-.42,.42]:
					if proche or dx<0:
						fenetre(Vector3(x+dx,6.03,z*1.51),.32,Basis(Vector3.UP,PI if z<0 else 0.))
		elif proche:
			for z in [-1,1]:
				m.pose(Vector3(x,4.78,z*1.53),Vector3(.27,.1,.27),OR,"Colonne",Basis(Vector3.RIGHT,PI*.5))
	if ouvert:
		colonne(largeur*.5,-1.23,h,.235)
	else:
		solide(Vector3(0,linteau*.5,-1.3),Vector3(largeur,linteau,.46),CREME)
	solide(Vector3(0,(linteau+y)*.5,0),Vector3(largeur,y-linteau,3.),CREME)
	for z in [-1,1]:
		bloc(Vector3(0,linteau,z*1.48),Vector3(largeur,.17,.22),SABLE)
		bloc(Vector3(0,y-.18,z*1.52),Vector3(largeur,.18,.2),OCRE)
		bloc(Vector3(0,y,z*1.55),Vector3(largeur,.19,.31),IVOIRE)
	toit(0,y+.12,0,largeur+.18,3.54,.95)

func repere(x:float,z:float,angle:=0.):
	m.origine = Vector3(x,H,z)
	m.rotation = Basis(Vector3.UP,angle)

func batiment():
	for s in [-1,1]:
		repere(10.5*s,0,-s*PI/2)
		galerie(14.,5,true,false)
		repere(s*8.,-8.5)
		galerie(8.,3,true,false)
		repere(s*7.5,8.5,PI)
		galerie(9.,3,false,true)
	repere(0,0)
	porche()
	rotonde()
	campanile()

func porche():
	# Baie libre de 4,90 m entre les piédroits.
	for s in [-1,1]:
		solide(Vector3(2.85*s,2.98,8.5),Vector3(.8,5.96,3.48),CREME)
		for z in [6.8,10.22]:
			colonne(2.78*s,z,3.05,.34)
			bloc(Vector3(s*2.78,1.47,z),Vector3(.35,2.6,.64),IVOIRE)
	arche(0,8.5,3.05,2.45,3.44)
	for y in [5.82,6.04]:
		bloc(Vector3(0,y,8.5),Vector3(6.65,.21,3.92),IVOIRE if y>6. else SABLE)
	repere(0,8.5,PI/2)
	toit(0,6.18,0,4.25,6.8,1.54)
	repere(0,0)
	for z in [6.31,10.69]:
		var rot := Basis(Vector3.RIGHT,PI/2)
		m.pose(Vector3(0,6.76,z),Vector3(.72,.12,.72),OCRE,"Colonne",rot)
		m.pose(Vector3(0,6.76,z+(.06 if z>8 else -.06)),Vector3(.5,.15,.5),BLEU,"Colonne",rot)
		for s in [-1,1]:
			m.tige(Vector3(2.52*s,6.28,z),Vector3(0,7.44,z),.084,SABLE)

func rotonde():
	# La porte occupe le plan Z = -5,40. Le professeur est à Z = -3,40.
	solide(Vector3(0,3.42,-7.72),Vector3(8,6.84,4.64),CREME)
	var porte := Vector3(0,3.08,-5.375)
	for t in [[1.87,SABLE],[1.69,IVOIRE],[1.52,BOIS],[1.44,OCRE]]:
		m.pose(porte,Vector3(t[0],t[0],.09),t[1],"Baie")
		porte.z += .06
	for s in [-1,1]:
		colonne(2.21*s,-5.11,4.73,.27)
		fenetre(Vector3(3.21*s,2.55,-5.38),.53)
		for x in [1.32,2.7]:
			fenetre(Vector3(x*s,3.2,-10.07),.51,Basis(Vector3.UP,PI))
	for i in range(-7,8):
		var x := i*.193
		var h := 3.08+sqrt(1.43*1.43-x*x)
		bloc(Vector3(x,h*.5,-5.107),Vector3(.173,h,.075),Color("b55628") if i%2 else Color("d6702d"))
	for y in [.48,2.45,3.05]:
		bloc(Vector3(0,y,-5.04),Vector3(2.86,.125,.11),BOIS)
	for s in [-1,1]:
		m.pose(Vector3(.23*s,1.4,-4.95),Vector3(.17,.21,.17),OR,"Fleurs")
		for x in [.24,.66,1.12]:
			m.pose(Vector3(s*x,2.46,-4.96),Vector3.ONE*.083,OR,"Fleurs")
	var centre := Vector3(0,0,-7.65)
	rond(centre+Vector3.UP*5.84,8.2,2.48,CREME)
	var n := 16
	for i in n:
		var rot := Basis(Vector3.UP,TAU*i/n)
		fenetre(centre+rot.z*4.06+Vector3.UP*6.28,.49,rot)
		if proche:
			var p := centre+Basis(Vector3.UP,TAU*(i+.5)/n).z*4.06
			rond(p+Vector3.UP*6.03,.22,2.17,IVOIRE)
	for data in [[4.7,8.46,SABLE],[4.92,8.53,IVOIRE],[7.,8.42,OCRE],[7.2,8.72,IVOIRE]]:
		rond(centre+Vector3.UP*data[0],data[1],.2,data[2])
	var profil := []
	var subdivisions := 12 if proche else 6
	for i in subdivisions+1:
		var a := PI*.5*i/subdivisions
		profil.append(Vector2(4.17*cos(a),4.45*sin(a)))
	m.tour("Coupole",profil,48 if proche else 24)
	var base := centre+Vector3.UP*7.29
	m.pose(base,Vector3.ONE,BLEU,"Coupole")
	for j in 12:
		var dir := Basis(Vector3.UP,TAU*j/12).z
		var dernier := base+dir*4.19
		for i in range(1,subdivisions+1):
			var p:Vector3 = base+dir*profil[i].x+Vector3.UP*profil[i].y
			m.tige(dernier,p,.126,IVOIRE)
			dernier=p
	for data in [[11.7,1.97,.24,OR],[11.9,1.65,.18,IVOIRE],[12.48,1.36,1.14,NUIT],[13.07,1.82,.22,OR]]:
		rond(centre+Vector3.UP*data[0],data[1],data[2],data[3])
	for j in 10:
		rond(centre+Vector3.UP*12.47+Basis(Vector3.UP,j*TAU/10.).z*.71,.16,1.22,OR)
	m.pose(centre+Vector3.UP*13.15,Vector3(1.65,1.35,1.65),OR,"Fleurs")
	rond(centre+Vector3.UP*14.64,.10,2.22,OCRE)
	m.pose(centre+Vector3.UP*15.78,Vector3.ONE*.28,OR,"Fleurs")
	for i in 12:
		var a := sin(i*.55)
		bloc(centre+Vector3(.113+i*.215,15.02+.13*a,.19*a),Vector3(.24,.93,.1),CIEL,Basis(Vector3.UP,-.48*cos(i*.55)))

func campanile():
	var p := Vector3(8,0,8.6)
	for y in [6.15,8.31]:
		bloc(p+Vector3.UP*y,Vector3(2.64,.23,2.46),IVOIRE)
	for x in [-1,1]:
		for z in [-1,1]:
			bloc(p+Vector3(x,7.23,z*.89),Vector3(.28,2.05,.31),SABLE)
			bloc(p+Vector3(x,8.06,z*.89),Vector3(.38,.22,.41),IVOIRE)
	m.tour("ClocheBronze",[Vector2(.67,0),Vector2(.7,.1),Vector2(.51,.28),Vector2(.41,.84),Vector2(.31,1.),Vector2(.08,1.08)],18)
	m.pose(p+Vector3.UP*6.75,Vector3.ONE,OR,"ClocheBronze")
	rond(p+Vector3.UP*7.99,.16,.61,BOIS)
	rond(p+Vector3.UP*6.68,.145,.32,BOIS)
	m.pose(p+Vector3.UP*6.5,Vector3.ONE*.27,OCRE,"Fleurs")
	m.tour("Fleche",[Vector2(1.91,0),Vector2(0,1.37)],4)
	m.pose(p+Vector3.UP*8.46,Vector3.ONE,BLEU,"Fleche",Basis(Vector3.UP,PI/4))
	m.pose(p+Vector3.UP*9.88,Vector3.ONE*.29,OR,"Fleurs")

func cour():
	# Réserver toute la bande centrale de 4 m pour la traversée.
	m.formes["Rameaux"] = m.formes["Fleurs"].duplicate()
	for s in [-1,1]:
		var p := Vector3(6.91*s,0,4.52)
		limite(p+Vector3.UP*(H+1.6),Vector3(.85,3.2,.85))
		rond(p+Vector3.UP*.43,1.35,.86,SABLE)
		rond(p+Vector3.UP*.81,1.49,.18,IVOIRE)
		rond(p+Vector3.UP*1.1,.28,1.37,BOIS)
		for j in 35:
			var r := 1.22-.027*j
			var dir := Basis(Vector3.UP,2.4*j).z
			m.pose(p+dir*r*.31+Vector3.UP*(1.55+j*.126),Vector3(r,1.21,r),Color("155336").lerp(VERT,rng.randf()*.46+j*.014),"Rameaux")
		for z in [-2.94,4.28]:
			parterre(Vector3(s*4.25,0,z),3.12,1.4)
		for z in [-.29,1.91]:
			parterre(Vector3(s*7.1,0,z),1.42,1.72)
	var f := Vector3(-3.87,0,.7)
	limite(f+Vector3.UP*(H+.5),Vector3(2.48,1.,2.48))
	for v in [[0.,2.75,.28,SABLE],[.22,2.55,.28,IVOIRE],[.4,2.36,.16,BLEU],[.53,2.64,.15,IVOIRE],
			[.71,.6,.35,SABLE],[1.02,.37,.52,CREME],[1.31,1.02,.15,OR],[1.44,1.22,.14,IVOIRE]]:
		rond(f+Vector3.UP*v[0],v[1],v[2],v[3])
	var eau := ShaderMaterial.new()
	eau.shader = preload("res://ville/eau.gdshader")
	var bassin := CylinderMesh.new()
	bassin.material = eau
	bassin.height = .08
	bassin.rings = 0
	for v in [[.60,2.35],[1.52,1.12]]:
		var eau_cour := MeshInstance3D.new()
		eau_cour.mesh = bassin
		eau_cour.scale = Vector3(v[1],1,v[1])
		eau_cour.position = f+Vector3.UP*(v[0]+H)
		eau_cour.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(eau_cour)
	for i in 8:
		var dir := Basis(Vector3.UP,i*TAU/8).z
		var prev := f+Vector3.UP*1.53+dir*.52
		for j in range(1,7):
			var t := j/6.
			var p := f+Vector3.UP*(1.53-.91*t*t+.36*t*(1.-t))+dir*(.52+.43*t)
			m.tige(prev,p,.043,Color("65d9ee"))
			prev = p
	m.pose(f+Vector3.UP*1.75,Vector3(.37,.63,.37),OR,"Fleurs")

func parterre(p:Vector3,w:float,d:float):
	limite(p+Vector3.UP*(H+.27),Vector3(w,.54,d))
	bloc(p+Vector3.UP*.17,Vector3(w,.34,d),SABLE)
	bloc(p+Vector3.UP*.34,Vector3(w+.065,.1,d+.065),IVOIRE)
	bloc(p+Vector3.UP*.43,Vector3(w-.12,.2,d-.12),VERT)
	for i in 27:
		var q := p+Vector3(rng.randf_range(-w*.4,w*.4),rng.randf_range(.52,.63),rng.randf_range(-d*.37,d*.37))
		m.pose(q,Vector3(.49,.29,.41),VERT.lerp(Color("83b732"),rng.randf()),"Rameaux")
		for j in 2:
			m.pose(q+Vector3(j*.13-.06,.124,.08*j),Vector3(.19,.168,.17),[Color("ed285d"),Color("ff86a6"),Color("e02520")][i%3],"Fleurs")

# Sous les voûtes, le recul minimal et le lissage du socle peuvent
# laisser passer la caméra au-delà du premier obstacle.
var socle
var protection := PhysicsShapeQueryParameters3D.new()

func _process(_delta:float):
	if not socle:
		return
	var pivot:Vector3 = socle.to_global(socle.cible)
	var local := to_local(pivot)
	if absf(local.x)>23 or absf(local.z)>22:
		return
	var vue:Camera3D = socle.cam
	var recul := vue.global_position-pivot
	protection.transform = Transform3D(Basis.IDENTITY,pivot)
	protection.motion = recul
	var part := get_world_3d().direct_space_state.cast_motion(protection)[0]
	if part < 1.:
		vue.global_position = pivot+recul*maxf(.001,part-.01)
		var distance := pivot.distance_to(vue.global_position)
		vue.look_at(pivot-Vector3.UP*clampf(1.3-.18*distance,0.,1.3))

# En v8 Port-Écume est la scène de départ. Le futur scénario peut
# reprendre cet appel sans déplacer ni remplir le repère Cloche.
func debut_histoire():
	var arbre := get_tree()
	if arbre.current_scene != get_parent() or arbre.has_meta("cloche_academie"):
		return
	arbre.set_meta("cloche_academie",true)
	sonner()

var sonnerie:AudioStreamPlayer3D

func sonner():
	if not sonnerie:
		sonnerie = AudioStreamPlayer3D.new()
		sonnerie.name = "Sonnerie"
		sonnerie.position = $Cloche.position
		sonnerie.unit_size = 34.
		sonnerie.max_distance = 125.
		sonnerie.max_db = -4.
		sonnerie.stream = timbre()
		add_child(sonnerie)
	sonnerie.play()

# Une frappe de bronze, partiels inharmoniques de durées différentes.
func timbre() -> AudioStreamWAV:
	var son := AudioStreamWAV.new()
	son.format = AudioStreamWAV.FORMAT_16_BITS
	son.mix_rate = 16000
	var pcm := PackedByteArray()
	pcm.resize(6*son.mix_rate)
	for i in 3*son.mix_rate:
		var t := float(i)/son.mix_rate
		var phase := t*TAU*271.
		var v := .32*sin(phase)*exp(-1.35*t)+.29*sin(2.013*phase)*exp(-1.8*t)
		v += .21*sin(2.412*phase)*exp(-2.8*t)+.15*sin(4.09*phase)*exp(-5.*t)
		pcm.encode_s16(i*2,roundi(v*32767.*minf(t*320.,1.)*minf(1.,(3.-t)*12.)))
	son.data = pcm
	return son
