extends "res://dialogue/parler.gd"

# Une surface commune pour la robe plissée, le visage et les ornements.
var tissu := SurfaceTool.new()
var modele := MeshInstance3D.new()
var age := 0.0
const BLEU := Color("20539d")
const NUIT := Color("133365")
const CREME := Color("fff0cb")
const OR := Color("f5b646")
const PEAU := Color("ce865e")
const CHEVEUX := Color("ede3cd")

func _ready():
	dialogue = "res://histoire/avva.json"
	super()
	# Le scénario ouvre les passages automatiquement, sans bouton de proximité.
	set_process(false)
	var forme := CollisionShape3D.new()
	forme.shape = CapsuleShape3D.new()
	forme.shape.radius = .34
	forme.shape.height = 1.8
	forme.position.y = .9
	var corps := StaticBody3D.new()
	corps.add_child(forme)
	add_child(corps)
	tissu.begin(Mesh.PRIMITIVE_TRIANGLES)
	# De l'ourlet au col.
	var plis := [[.045,.32],[.075,.325],[.105,.32],[.16,.31],[.82,.18],[.88,.18],[.96,.17],[1.23,.245],[1.29,.21],[1.34,.115],[1.40,.11]]
	for i in range(plis.size()-1):
		var a = plis[i]
		var b = plis[i+1]
		for j in 40:
			var couleur := BLEU
			if j in [0,1,38,39] or i==8: couleur=CREME
			if i in [1,5,9] or j in [2,37]: couleur=OR
			if i in [0,4] and couleur==BLEU: couleur=NUIT
			var p := pli(a,j)
			var q := pli(a,j+1)
			var r := pli(b,j+1)
			var s := pli(b,j)
			triangle(p,r,q,couleur)
			triangle(p,s,r,couleur)
	boule(Vector3(0,1.31,0),Vector3(.229,.08,.17),CREME)
	boule(Vector3(0,1.52,0),Vector3(.166,.204,.156),PEAU)
	boule(Vector3(0,1.59,-.036),Vector3(.186,.199,.17),CHEVEUX)
	boule(Vector3(0,1.415,.095),Vector3(.139,.134,.091),CHEVEUX)
	boule(Vector3(0,1.50,.156),Vector3(.03,.041,.035),PEAU)
	boule(Vector3(0,1.428,.181),Vector3(.037,.009,.009),NUIT)
	boule(Vector3(0,1.22,.19),Vector3(.056,.067,.028),OR)
	boule(Vector3(0,1.22,.216),Vector3(.031,.041,.012),Color("0ab6c6"))
	for i in [-1,1]:
		boule(Vector3(.059*i,1.536,.145),Vector3(.018,.024,.01),NUIT)
		boule(Vector3(.06*i,1.579,.144),Vector3(.047,.012,.014),CHEVEUX)
		boule(Vector3(.15*i,1.51,.01),Vector3(.036,.054,.039),PEAU)
		boule(Vector3(.09*i,1.70,.067),Vector3(.092,.092,.084),CHEVEUX)
		boule(Vector3(.048*i,1.457,.166),Vector3(.06,.029,.026),CHEVEUX)
		boule(Vector3(.231*i,1.104,0),Vector3(.098,.207,.114),BLEU)
		boule(Vector3(.265*i,.97,.05),Vector3(.105,.133,.125),CREME)
		boule(Vector3(.265*i,.901,.052),Vector3(.103,.04,.119),OR)
		boule(Vector3(.265*i,.834,.082),Vector3(.065,.092,.072),PEAU)
	tissu.generate_normals()
	modele.mesh=tissu.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	modele.material_override=mat
	add_child(modele)

func pli(a: Array,i: int) -> Vector3:
	var t := TAU*i/40.
	var r := float(a[1])+.015*cos(t*10.)*maxf(0.,1.-a[0])
	return Vector3(sin(t)*r,a[0],cos(t)*r*.83)

func triangle(a:Vector3,b:Vector3,c:Vector3,couleur:Color):
	tissu.set_color(couleur)
	tissu.add_vertex(a)
	tissu.add_vertex(b)
	tissu.add_vertex(c)

func boule(p:Vector3,rayon:Vector3,couleur:Color):
	var sphere := SphereMesh.new()
	sphere.radius=1.0
	sphere.height=2.0
	sphere.radial_segments=12
	sphere.rings=6
	var tab := sphere.get_mesh_arrays()
	var v:PackedVector3Array=tab[Mesh.ARRAY_VERTEX]
	for index in tab[Mesh.ARRAY_INDEX]:
		tissu.set_color(couleur)
		tissu.add_vertex(p+v[index]*rayon)

func suivre(position_heros: Vector3,dt:float):
	age+=dt
	modele.scale.y=1.+sin(age*2.7)*.006
	var d:=position_heros-global_position
	rotation.y=lerp_angle(rotation.y,atan2(d.x,d.z)-global_rotation.y+rotation.y,1.-exp(-dt*5.))
