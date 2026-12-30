@tool
extends Node3D
## Les coordonnées horizontales sont en mètres. Dans le repère du pont, le canal occupe Z = 11 à 19.
const CREME = Color("ffe6bb")
const SABLE = Color("dfb582")
const OR = Color("f6ae45")
const BLEU = Color("1273c7")
const BOIS = Color("b76232")
const EAU = Color("35deee")
var lots := {}
var formes := {}
var sol: StaticBody3D
var rng := RandomNumberGenerator.new()

func _ready():
	if has_node("Ouvrages"):
		return
	rng.seed = 1529
	sol = StaticBody3D.new()
	sol.name = "Ouvrages"
	add_child(sol)
	var dalle := ShaderMaterial.new()
	dalle.shader = preload("res://ville/dalles.gdshader")
	dalle.set_shader_parameter("roche", preload("res://assets/roche.jpg"))
	var eau := ShaderMaterial.new()
	eau.shader = preload("res://ville/eau.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://ville/matiere.gdshader")
	mat.set_shader_parameter("roche", preload("res://assets/roche.jpg"))
	var feuilles := mat.duplicate()
	feuilles.set_shader_parameter("feuillage", true)
	var goutte := SphereMesh.new()
	goutte.radial_segments = 12
	goutte.rings = 5
	var cyl := CylinderMesh.new()
	cyl.radial_segments = 12
	cyl.rings = 0
	var boule := SphereMesh.new()
	boule.radial_segments = 7
	boule.rings = 2
	var filet := cyl.duplicate()
	filet.radial_segments = 6
	formes = {"Pierre": BoxMesh.new(), "Dalles": BoxMesh.new(), "Colonnes": cyl,
		"Feuillage": boule, "Jets": filet, "Vasques": cyl.duplicate(), "Ecume": boule.duplicate(), "Finitions": goutte.duplicate()}
	pavage = dalle
	construire()
	for nom in lots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = formes[nom]
		mm.mesh.material = dalle if nom == "Dalles" else (eau if nom in ["Jets","Ecume","Vasques"] else mat)
		mm.instance_count = lots[nom].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, lots[nom][i][0])
			mm.set_instance_color(i, lots[nom][i][1])
		if nom == "Feuillage":
			mm.mesh.material = feuilles
		var groupe := MultiMeshInstance3D.new()
		groupe.name = nom
		groupe.multimesh = mm
		if nom in ["Jets","Ecume","Vasques","Dalles","Feuillage"]:
			groupe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(groupe)
	lots.clear()

func pose(p: Vector3, taille: Vector3, teinte: Color, type := "Pierre", rot := Basis.IDENTITY):
	if not lots.has(type):
		lots[type] = []
	lots[type].append([repere * Transform3D(rot.scaled_local(taille),p),teinte])

func obstacle(p: Vector3, taille: Vector3, rot := Basis.IDENTITY):
	var b := BoxShape3D.new()
	b.size = taille
	collision(p,b,rot)

func collision(p: Vector3, forme: Shape3D, rot := Basis.IDENTITY):
	var c := CollisionShape3D.new()
	c.shape = forme
	c.transform = repere * Transform3D(rot,p)
	sol.add_child(c)

func quai(x: float, z: float, largeur: float, longueur: float):
	var milieu = Vector3(x,-.95,z)
	var taille = Vector3(largeur,1.9,longueur)
	pose(milieu,taille,CREME,"Dalles")
	obstacle(milieu,taille)

# Chaque tronçon du parapet a sa propre limite physique.
func bord(a: Vector3, b: Vector3):
	var n := ceili(a.distance_to(b)/1.24)
	var pas := (b-a)/n
	var rot := Basis(Vector3.UP,atan2(pas.x,pas.z))
	obstacle((a+b)*.5+Vector3(0,1,0),Vector3(.42,3,a.distance_to(b)+.05),rot)
	for i in n:
		var p := a+pas*(i+.5)
		pose(p,Vector3(.54,.24,pas.length()-.014),CREME.lerp(SABLE,rng.randf()*.36),"Pierre",rot)
		pose(p-Vector3(0,.19,0),Vector3(.47,.15,pas.length()),SABLE,"Pierre",rot)
	for i in range(0,n+1,3):
		var p := a+pas*i
		pose(p+Vector3(0,.36,0),Vector3(.38,.62,.38),SABLE)
		pose(p+Vector3(0,.68,0),Vector3(.46,.13,.46),CREME)
		pose(p+Vector3(0,.56,0),Vector3(.4,.055,.4),BLEU)

# Le nord du plan correspond à -Z. Les deux extrémités du tracé
# dessinent l'ouverture du pont sud, dans le repère du pont.
const SUD = .225
var repere := Transform3D.IDENTITY
var pavage: ShaderMaterial

func construire():
	quais()
	fontaine()
	jardins()

func daller(trace: PackedVector2Array):
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(trace)
	for k in range(0,tris.size(),3):
		var points := PackedVector3Array()
		for j in 3:
			var u := trace[tris[k+j]]
			var p := Vector3(u.x,0,u.y)
			surface.set_normal(Vector3.UP)
			surface.add_vertex(p)
			points.append(p)
			points.append(p-Vector3.UP*1.9)
		var forme := ConvexPolygonShape3D.new()
		forme.points = points
		collision(Vector3.ZERO,forme)
	var ile := MeshInstance3D.new()
	ile.name = "Ile"
	ile.mesh = surface.commit()
	ile.material_override = pavage
	add_child(ile)

func quais():
	var rotation_sud := Basis(Vector3.UP,SUD)
	var origine := rotation_sud * Vector3(0,0,15.5)
	var trace := PackedVector2Array()
	for x in [-2.35,2.35]:
		var bout: Vector3 = origine + rotation_sud.x*x
		trace.append(Vector2(bout.x,bout.z))
	for v in [[11,12.4],[15,9.3],[18,3.8],[17.243135,-5.34666],[14.89045,-10.207203],[12.5,-16.2],[11.25,-16.55],
			[3.75,-15.8],[-3.75,-15.8],[-11.25,-16.35],[-21,-13],[-25,-6],[-25.7,-2.4],
			[-23,3.1],[-22,10.7],[-19.8,13.2],[-16,13.8],[-11,13.45],[-6,14.4]]:
		trace.append(Vector2(v[0],v[1]))
	daller(trace)
	for i in trace.size():
		var u := trace[i]
		var v := trace[(i+1)%trace.size()]
		var a := Vector3(u.x,0,u.y)
		var b := Vector3(v.x,0,v.y)
		var rot := Basis(Vector3.UP,atan2(b.x-a.x,b.z-a.z))
		pose((a+b)*.5-Vector3(0,.965,0),Vector3(.38,1.9,a.distance_to(b)+.1),CREME,"Dalles",rot)
		# Ouvertures des ponts sud et nord-est, centrées sur leurs tabliers.
		if i == 0 or i == 5:
			continue
		# Départ du pont du marché, au sud de la maison est. Conserver
		# la suite aléatoire du reste de la place après l’ouverture.
		if i in [2,3]:
			var etat := rng.state
			if i == 2: bord(a,a.lerp(b,.68))
			else: bord(a.lerp(b,.414),b)
			rng.state = etat
			for k in ceili(a.distance_to(b)/1.24): rng.randf()
			continue
		if i in [8,9,10]:
			var milieu := (a+b)*.5
			var axe := (b-a).normalized()
			bord(a,milieu-axe*1.65)
			bord(milieu+axe*1.65,b)
			ponton(milieu, i == 10)   # le ponton ouest mène au phare
		else:
			bord(a,b)
	repere = Transform3D(rotation_sud,origine-rotation_sud.z*11.)
	pont()
	# Le palier débouche sur la rue du quartier sud.
	quai(0,20.65,6,3.3)
	# Conserver le tirage des cinq anciens blocs pour les jardins.
	for i in 5: rng.randf()
	for s in [-1,1]:
		bord(Vector3(3*s,0,19),Vector3(3*s,0,22.3))
		obstacle(Vector3(s*2.59,1,19),Vector3(1.0,3,.4))
		for z in [11.4,18.64]:
			var p = Vector3(s*2.93,-.53,z)
			pose(p,Vector3(.38,2.1,.38),BOIS,"Colonnes")
			for h in [.66,.77,.96]:
				pose(p+Vector3(0,h,0),Vector3(.39,.075,.39),SABLE,"Colonnes")
	repere = Transform3D.IDENTITY

func ponton(p: Vector3, ouvert := false):
	obstacle(p-Vector3(0,.15,3.85),Vector3(3.2,.3,8.5))
	for i in 23:
		pose(p+Vector3(0,-.091,-.36*i),Vector3(3.2,.18,.352),BOIS.lerp(OR,rng.randf()*.47))
	for s in [-1,1]:
		obstacle(p+Vector3(1.52*s,1,-3.95),Vector3(.22,3,8.23))
		pose(p+Vector3(1.26*s,-.30,-3.93),Vector3(.25,.32,8.26),BOIS)
		for j in 4:
			var pied = p+Vector3(s*1.51,-.71,-.25-2.55*j)
			pose(pied,Vector3(.33,2.62,.33),BOIS,"Colonnes")
			for h in [.99,1.09]:
				pose(pied+Vector3(0,h,0),Vector3(.37,.08,.37),SABLE,"Colonnes")
	if not ouvert:
		obstacle(p+Vector3(0,1,-8.05),Vector3(3.3,3,.19))

func hauteur(z: float) -> float:
	return 1.28*(1.-pow((z-15.)/4.,2))

func pont():
	# Tangente commune au sol visible et à la pente physique de chaque travée.
	for i in 16:
		var z := 11.+i*.5
		var a := Vector3(0,hauteur(z),z)
		var b := Vector3(0,hauteur(z+.5),z+.5)
		var axe := (a+b)*.5
		var rot := Basis(Vector3.RIGHT,-atan2(b.y-a.y,.5))
		var l := a.distance_to(b)
		var bas := rot.y
		obstacle(axe-bas*.15,Vector3(4.6,.30,l+.002),rot)
		pose(axe-bas*.155,Vector3(4.7,.31,l+.01),CREME,"Dalles",rot)
		# Voussoirs plus profonds aux culées.
		var h := .50+1.25*pow(absf(axe.z-15.)/4.,4)
		# La voûte est sous la chaussée et ne peut pas lui porter ombre.
		if not OS.has_environment("OMBRES_TMP"):
			pose(axe-Vector3(0,h*.5+.20,0),Vector3(4.55,h,.56),SABLE,"Pierre",rot)
		for s in [-1,1]:
			var p := axe+Vector3(s*2.15,0,0)
			obstacle(p+Vector3(0,1,0),Vector3(.42,3,.54))
			pose(p+bas*.34,Vector3(.40,.73,l+.045),CREME.lerp(SABLE,.45),"Pierre",rot)
			pose(p+bas*.72,Vector3(.54,.13,l+.04),CREME,"Pierre",rot)
			pose(p+bas*.61,Vector3(.43,.055,l+.045),BLEU,"Pierre",rot)
			pose(p+Vector3(.17*s,0,0)-bas*.32,Vector3(.22,.60,l-.015),CREME if i%2 else Color("f0cea0"),"Pierre",rot)
	for s in [-1,1]:
		for z in [11,19]:
			var p = Vector3(s*2.15,0,z)
			pose(p,Vector3(.71,2.3,.7),SABLE)
			pose(p+Vector3(0,1.15,0),Vector3(.83,.19,.83),CREME)
			pose(p+Vector3(0,1.3,0),Vector3(.49,.15,.49),BLEU,"Colonnes")
			pose(p+Vector3(0,1.57,0),Vector3(.47,.51,.47),OR,"Finitions")

func disque(y: float, rayon: float, epaisseur: float, couleur: Color, type := "Colonnes"):
	pose(Vector3(0,y,0),Vector3(rayon*2,epaisseur,rayon*2),couleur,type)

func fontaine():
	var bloc := CylinderShape3D.new()
	bloc.radius = 2.45
	bloc.height = 2.
	collision(Vector3(0,.8,0),bloc)
	disque(.09,2.52,.18,SABLE)
	disque(.2,2.43,.09,CREME)
	disque(.29,2.35,.105,BLEU)
	disque(.46,2.29,.24,CREME)
	disque(.57,2.38,.1,CREME)
	disque(.63,2.20,.085,EAU,"Vasques")
	for i in 36:
		var rot := Basis(Vector3.UP,i*TAU/36.)
		pose(rot*Vector3(0,.69,2.31),Vector3(.395,.19,.32),CREME.lerp(SABLE,.2*(i%2)),"Pierre",rot)
		pose(rot*Vector3(0,.45,2.255),Vector3(.16,.16,.09),BLEU if i%3 else OR,"Pierre",rot*Basis(Vector3.BACK,PI/4))
	for etage in [[.77,.67,.26,CREME],[.97,.50,.18,OR],[1.27,.35,.55,SABLE],[1.52,.51,.19,CREME],
			[1.66,.77,.15,BLEU],[1.8,1.04,.18,CREME],[1.94,1.15,.12,OR],[2.04,1.18,.12,CREME],
			[2.26,.23,.36,BLEU],[2.49,.38,.12,OR],[2.61,.57,.15,CREME],[2.71,.59,.06,BLEU]]:
		disque(etage[0],etage[1],etage[2],etage[3])
	disque(2.12,1.115,.06,EAU,"Vasques")
	disque(2.76,.55,.06,EAU,"Vasques")
	for i in 12:
		var dir := Basis(Vector3.UP,TAU*i/12.).z
		cascade(dir,1.09,2.14,.65,.66,.041)
		if i%2==0:
			cascade(dir,.48,2.77,2.13,.37,.044)
			cascade(dir,0,2.75,2.77,.4,.028,.61)
	pose(Vector3(0,3.43,0),Vector3(.19,.28,.19),EAU,"Ecume")

func cascade(dir: Vector3, r: float, y: float, fin: float, largeur: float, rayon: float, sommet := .09):
	var a := dir*r+Vector3(0,y,0)
	for i in range(1,10):
		var t := i/9.
		var b := dir*(r+largeur*t)+Vector3(0,lerpf(y,fin,t*t)+4.*sommet*t*(1.-t),0)
		var rot := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
		pose((a+b)*.5,Vector3(rayon*2,a.distance_to(b)+.025,rayon*2),EAU,"Jets",rot)
		a = b
	pose(a,Vector3(.31,.18,.29),EAU,"Ecume")
	if y-fin > .75:
		for j in 6:
			var ecart := Vector3(rng.randf_range(-.16,.16),rng.randf_range(.04,.21),rng.randf_range(-.16,.16))
			pose(a+ecart,Vector3(.052,.085,.052),EAU,"Ecume")

func jardins():
	for coord in [[-8.6,1.15],[8.6,7.8],[-4.2,-7.2],[3.3,-7.4],[-3.4,11.8],[15.5,-2.1],[-12,-1]]:
		var p = Vector3(coord[0],0,coord[1])
		var terre = CylinderShape3D.new()
		terre.radius = .94
		terre.height = 2.
		collision(p+Vector3(0,1,0),terre)
		for h in [[.15,1.74,.3,SABLE],[.35,1.93,.15,CREME],[.44,1.65,.06,BOIS]]:
			pose(p+Vector3(0,h[0],0),Vector3(h[1],h[2],h[1]),h[3],"Colonnes")
		pose(p+Vector3(0,1.34,0),Vector3(.24,2.1,.24),BOIS,"Colonnes")
		for i in 33:
			var dir := Basis(Vector3.UP,2.4*i).z
			var y := 1.5+i*.092
			var r := 1.02-i*.021
			pose(p+dir*r*.36+Vector3(0,y,0),Vector3(r*.81,1.06,r*.79),Color("123e29").lerp(Color("76a62d"),rng.randf()*.47+i*.014),"Feuillage")
		for i in 24:
			var dir := Basis(Vector3.UP,2.4*i).z
			var point = p+dir*rng.randf_range(.33,.86)+Vector3(0,rng.randf_range(.55,.77),0)
			pose(point,Vector3(.42,.33,.41),Color("469433").lerp(Color("98ae28"),rng.randf()),"Feuillage")
			for j in 2:
				pose(point+Vector3(rng.randf_range(-.12,.12),.15,rng.randf_range(-.12,.12)),Vector3(.19,.166,.18),[Color("ff2863"),Color("ff80a6"),Color("f63330")][(i+j/2)%3],"Feuillage")
