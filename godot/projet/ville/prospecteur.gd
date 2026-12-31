extends Node3D
# Une seule surface colorée pour le visage, les vêtements et les outils.
const BLEU = Color("285474")
const NUIT = Color("24314a")
const CUIR = Color("804128")
const METAL = Color("94adbc")
const OR = Color("f6ae45")
const ROUGE = Color("c73921")
const PEAU = Color("c87c52")
const BARBE = Color("564036")
var modele:=MeshInstance3D.new()
var tissu:=SurfaceTool.new()
var texte: Dictionary
var vu:=false
var age:=0.
var socle

func _ready():
	socle=get_node_or_null("../../Socle")
	if not socle:set_process(false)
	var pied:=StaticBody3D.new()
	var forme:=CollisionShape3D.new()
	forme.shape=CapsuleShape3D.new()
	forme.shape.radius=.34
	forme.shape.height=1.8
	forme.position.y=.9
	pied.add_child(forme)
	add_child(pied)
	tissu.begin(Mesh.PRIMITIVE_TRIANGLES)
	habiller()
	tissu.generate_normals()
	modele.mesh=tissu.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	modele.material_override=mat
	add_child(modele)

func habiller():
	for s in [-1,1]:
		rond(.127*s,.55,0,.13,.43,.144,NUIT)
		rond(.127*s,.27,0,.139,.24,.15,CUIR)
		rond(.127*s,.11,.053,.141,.113,.209,CUIR)
		rond(.127*s,.39,0,.147,.05,.16,METAL)
		rond(.28*s,1.20,0,.126,.22,.151,BLEU)
		rond(.317*s,1.041,.03,.107,.116,.111,PEAU)
		rond(.32*s,.963,.051,.114,.115,.116,CUIR)
		rond(.32*s,.855,.075,.09,.094,.1,PEAU)
	rond(0,1.135,0,.304,.355,.215,BLEU)
	rond(0,.925,0,.278,.11,.219,CUIR)
	rond(0,.925,.218,.069,.056,.018,OR)
	rond(0,1.40,0,.244,.092,.222,ROUGE)
	rond(0,1.559,.02,.17,.141,.169,BARBE)
	rond(0,1.638,.028,.169,.164,.16,PEAU)
	rond(0,1.695,-.04,.179,.141,.154,BARBE)
	rond(0,1.607,.186,.039,.037,.048,PEAU)
	rond(0,1.543,.18,.052,.009,.012,NUIT)
	for s in [-1,1]:
		rond(.069*s,1.651,.169,.019,.022,.012,NUIT)
		rond(.072*s,1.686,.163,.049,.012,.014,BARBE)
		rond(.056*s,1.569,.174,.064,.027,.02,BARBE)
		rond(.159*s,1.61,.012,.035,.045,.045,PEAU)
	# Bretelle en diagonale, sacoche et pioche dans le dos.
	barre(Vector3(-.2,.96,.17),Vector3(.2,1.39,.17),.083,CUIR)
	rond(-.24,.879,.146,.11,.135,.085,CUIR)
	barre(Vector3(-.27,.85,-.22),Vector3(.37,1.63,-.22),.058,CUIR)
	barre(Vector3(.156,1.74,-.22),Vector3(.52,1.44,-.22),.081,METAL)

func barre(a:Vector3,b:Vector3,r:float,c:Color):
	piece(BoxMesh.new(),(a+b)*.5,Vector3(r,a.distance_to(b),r),c,Basis(Quaternion(Vector3.UP,a.direction_to(b))))

func rond(x,y,z,rx,ry,rz,c):
	var sphere:=SphereMesh.new()
	sphere.rings=5
	sphere.radial_segments=12
	piece(sphere,Vector3(x,y,z),Vector3(rx,ry,rz)*2,c)

func piece(mesh:PrimitiveMesh,p:Vector3,taille:Vector3,c:Color,rot:=Basis.IDENTITY):
	var tab:=mesh.get_mesh_arrays()
	for i in tab[Mesh.ARRAY_INDEX]:
		tissu.set_color(c)
		tissu.add_vertex(p+rot*(tab[Mesh.ARRAY_VERTEX][i]*taille))

func _process(dt):
	var d:=to_local(socle.heros.global_position)
	if d.length_squared()>144: return
	age+=dt
	modele.scale.y=1.+sin(age*2.6)*.006
	rotation.y+=atan2(d.x,d.z)*(1.-exp(-dt*5.))
