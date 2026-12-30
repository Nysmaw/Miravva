@tool
extends Node3D
## Ajouts locaux à l'instance de la maison-tour, façade vers +Z.
const OR = Color("ffc357")
const CUIVRE = Color("c07935")
const NUIT = Color("153555")
const AZUR = Color("1075dc")
const CREME = Color("ffdfa2")
const BOIS = Color("a84d24")
const TURQUOISE = Color("1bcbd0")
const CENTRE = Vector3(0,9.12,0)
var lots := {}

func _ready():
	if has_node("Carte"):
		return
	galerie()
	sphere()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://ville/matiere.gdshader")
	mat.set_shader_parameter("roche",preload("res://assets/roche.jpg"))
	for type in lots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		if type == "Axes":
			var cyl := CylinderMesh.new()
			cyl.height = 1.0
			cyl.radial_segments = 10
			cyl.rings = 0
			mm.mesh = cyl
		elif type == "Astres":
			var globe := SphereMesh.new()
			globe.radial_segments = 16
			globe.rings = 8
			mm.mesh = globe
		else:
			mm.mesh = BoxMesh.new()
		mm.mesh.material = mat
		mm.instance_count = lots[type].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,lots[type][i][0])
			mm.set_instance_color(i,lots[type][i][1])
		var groupe := MultiMeshInstance3D.new()
		groupe.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		groupe.name = type
		groupe.multimesh = mm
		add_child(groupe)
	lots.clear()

func piece(p: Vector3, taille: Vector3, c: Color, type := "Boiseries", rot := Basis.IDENTITY):
	if not lots.has(type):
		lots[type] = []
	lots[type].append([Transform3D(rot.scaled_local(taille),p),c])

func axe(a: Vector3, b: Vector3, d: float, couleur: Color):
	var rot := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	piece((a+b)*.5,Vector3(d,a.distance_to(b)+.01,d),couleur,"Axes",rot)

func sphere():
	axe(Vector3(0,7.77,0),Vector3(0,10.23,0),.09,OR)
	piece(CENTRE,Vector3.ONE*.83,TURQUOISE,"Astres")
	for i in 3:
		var rot: Basis = [Basis.IDENTITY,Basis(Vector3.RIGHT,1.1),Basis(Vector3.UP,.97)][i]
		var rayon := .97-.13*i
		for j in 32:
			var a := rot*Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/32.)*rayon
			var b := rot*Vector3.RIGHT.rotated(Vector3.BACK,TAU*(j+1)/32.)*rayon
			axe(CENTRE+a,CENTRE+b,.072,OR if i!=2 else CUIVRE)
			if i==1 and j%8==0:
				piece(CENTRE+a,Vector3.ONE*.17,OR,"Astres")
	piece(CENTRE+Vector3.UP*1.14,Vector3.ONE*.21,OR,"Astres")

func galerie():
	# Baie de cartographie et son toit en appentis.
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	var limite := CollisionShape3D.new()
	var forme := BoxShape3D.new()
	forme.size = Vector3(3.12,3.54,3.42)
	limite.shape = forme
	limite.position = Vector3(-3.39,1.77,.48)
	corps.add_child(limite)
	piece(Vector3(-3.39,1.64,.32),Vector3(3.09,3.28,3.06),CREME)
	for y in [.18,.47,2.95,3.23]:
		piece(Vector3(-3.39,y,.32),Vector3(3.21,.17,3.14),BOIS)
	for x in [-4.86,-1.98]:
		piece(Vector3(x,1.71,1.92),Vector3(.19,3.42,.22),BOIS)
		for y in [.32,.87,2.76]:
			piece(Vector3(x,y,1.92),Vector3(.25,.095,.27),OR)
	for i in 12:
		var x := -5.07+i*.299
		piece(Vector3(x,3.53,.61),Vector3(.302,.14,4.14),AZUR if i%2 else Color("1853b2"),"Boiseries",Basis(Vector3.RIGHT,.15))
		axe(Vector3(x-.145,3.92,-1.4),Vector3(x-.145,3.30,2.63),.105,AZUR)
	piece(Vector3(-3.42,3.2,2.65),Vector3(3.63,.18,.18),BOIS)
	piece(Vector3(-3.42,3.24,2.75),Vector3(3.64,.046,.03),OR)
	for i in 8:
		var z := -1.05+i*.395
		piece(Vector3(-3.4,3.32-.075*z,z),Vector3(3.16,.46-.15*z,.403),BOIS)
	for z in [-1.24,1.86]:
		piece(Vector3(-4.97,1.65,z),Vector3(.17,3.31,.16),BOIS)
	for z in [-.48,.29,1.06]:
		piece(Vector3(-4.96,1.79,z),Vector3(.1,1.78,.71),NUIT)
		for y in [1.43,2.16]:
			piece(Vector3(-5.025,y,z),Vector3(.043,.64,.54),Color("36a2ac"))
	for i in 3:
		piece(Vector3(-3.39,1.91,1.92+i*.045),Vector3(2.74-i*.09,2.13-i*.09,.08),[BOIS,OR,NUIT][i])
	var carte := MeshInstance3D.new()
	carte.name = "Carte"
	var q := QuadMesh.new()
	q.size = Vector2(2.4,1.8)
	var papier := StandardMaterial3D.new()
	papier.albedo_texture = preload("res://ville/atlas.svg")
	q.material = papier
	carte.mesh = q
	carte.position = Vector3(-3.39,1.91,2.06)
	add_child(carte)
	for y in [.98,2.84]:
		axe(Vector3(-4.69,y,2.1),Vector3(-2.09,y,2.1),.115,CREME)
	piece(Vector3(-3.39,.83,2.05),Vector3(2.89,.12,.43),BOIS)
	# Enseigne de la tour, au-dessus de l'arc de la porte.
	piece(Vector3(0,4.65,2.01),Vector3(2.19,.79,.13),OR)
	piece(Vector3(0,4.65,2.09),Vector3(2.06,.68,.07),NUIT)
	var titre := Label3D.new()
	titre.text = "L O U"
	titre.font_size = 82
	titre.pixel_size = .006
	titre.modulate = CREME
	titre.outline_size = 0
	titre.position = Vector3(0,4.65,2.14)
	add_child(titre)
