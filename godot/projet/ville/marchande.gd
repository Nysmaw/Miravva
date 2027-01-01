extends "res://dialogue/parler.gd"

# Une surface de couleurs par sommet, comme pour le professeur.
const LIN = Color("fff1cb")
const JUPE = Color("09888a")
const CEINTURE = Color("a43328")
const FOULARD = Color("ec4929")
const PEAU = Color("bf7149")
const BRUN = Color("452634")
const OR = Color("ffc350")
var corps := MeshInstance3D.new()
var tissu := SurfaceTool.new()
var age := 0.
var muette := true # Aucune réplique pour l'instant, hors de l'ancienne quête.

func _ready():
	dialogue = "res://ville/marche.json"
	rayon = 2.55
	super()
	var pied := StaticBody3D.new()
	var forme := CollisionShape3D.new()
	forme.shape = CapsuleShape3D.new()
	forme.shape.radius = .31
	forme.shape.height = 1.68
	forme.position.y = .84
	pied.add_child(forme)
	add_child(pied)
	tissu.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Jupe, tablier, ceinture et corsage.
	var profil := [[.02,.37],[.1,.37],[.14,.36],[.74,.22],[.84,.18],[.94,.18],[1.16,.23],[1.24,.19],[1.31,.1],[1.41,.09]]
	for i in profil.size()-1:
		for j in 28:
			var c: Color = [JUPE,OR,JUPE,JUPE,CEINTURE,JUPE,LIN,LIN,PEAU][i]
			if i in [2,3] and (j<4 or j>=24): c=LIN
			for k in [0,1,2,0,2,3]:
				var a = profil[i+int(k in [1,2])]
				var t = TAU*(j+int(k>=2))/28.
				var r = a[1]+.018*cos(t*7.)*maxf(0.,1.-a[0])
				tissu.set_color(c)
				tissu.add_vertex(Vector3(sin(t)*r,a[0],cos(t)*r*.85))
	rond(0,1.49,0,.16,.207,.158,PEAU)
	rond(0,1.54,-.055,.186,.203,.16,BRUN)
	rond(0,1.66,-.018,.198,.108,.19,FOULARD)
	rond(0,1.616,-.007,.196,.035,.178,OR)
	rond(0,1.54,-.21,.122,.123,.123,BRUN)
	rond(0,1.47,.15,.025,.033,.024,PEAU)
	rond(0,1.405,.146,.039,.009,.009,CEINTURE)
	rond(0,1.19,.175,.038,.05,.024,OR)
	for s in [-1,1]:
		rond(.061*s,1.51,.144,.017,.024,.011,BRUN)
		rond(.062*s,1.551,.14,.037,.009,.009,BRUN)
		rond(.166*s,1.43,.04,.027,.039,.025,OR)
		rond(.224*s,1.1,0,.11,.17,.12,LIN)
		rond(.26*s,.98,.036,.086,.055,.092,JUPE)
		rond(.27*s,.876,.082,.062,.121,.071,PEAU)
	tissu.generate_normals()
	corps.mesh=tissu.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	corps.material_override=mat
	add_child(corps)

func rond(x,y,z,rx,ry,rz,c):
	var sphere := SphereMesh.new()
	sphere.radial_segments=10
	sphere.rings=5
	var tab := sphere.get_mesh_arrays()
	for index in tab[Mesh.ARRAY_INDEX]:
		tissu.set_color(c)
		tissu.add_vertex(Vector3(x,y,z)+tab[Mesh.ARRAY_VERTEX][index]*Vector3(rx,ry,rz)*2.)

func _process(dt):
	if not muette: super(dt)
	elif fenetre: fenetre.retire(self)
	var socle=get_tree().get_first_node_in_group("socle")
	if not socle: return
	var d=to_local(socle.heros.global_position)
	if d.length_squared()>225: return
	age+=dt
	corps.scale.y=1.+sin(age*2.7)*.006
	rotation.y+=atan2(d.x,d.z)*(1.-exp(-dt*5.))
