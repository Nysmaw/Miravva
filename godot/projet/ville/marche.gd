extends Node3D
# X longe le pont, Z traverse les allées. L'entrée de l'île est en (-14, 0).
const Place = preload("res://ville/place.gd")
const BOIS = Color("98522a")
const MIEL = Color("d38a46")
const OCRE = Color("ffc04a")
const CIEL = Color("127bd3")
const CORAIL = Color("e9422c")
const LIN = Color("fff0cb")
const TERRE = Color("bc512b")
const LAGON = Color("0d929b")
var toits: Array[AABB] = []
var socle
var recul := 1.

func _ready():
	socle = get_parent().get_node("Socle")
	process_priority = 12
	# Réutiliser les mêmes blocs, le même parapet et les matériaux de la place.
	var quai := Place.new()
	quai.rng.seed = 345
	quai.sol = StaticBody3D.new()
	add_child(quai.sol)
	ile(quai)
	pont(quai)
	var etals := Place.new()
	etals.sol = quai.sol
	for i in 3:
		for j in 3:
			var p := Vector3((i-1)*8.,0,(j-1)*6.7)
			etal(etals,p,[OCRE, CORAIL, CIEL][(i+j)%3],(i+2*j+1)%3)
	var bois = get_node("../Place/Pierre").multimesh.mesh.material
	var dalles = get_node("../Place/Ile").material_override
	var toile := ShaderMaterial.new()
	toile.shader=preload("res://ville/toile.gdshader")
	var cyl := CylinderMesh.new()
	cyl.height=1.
	cyl.radial_segments=10
	var fruit := SphereMesh.new()
	fruit.radial_segments=8
	fruit.rings=3
	var formes := {"Pierre": BoxMesh.new(),"Dalles": BoxMesh.new(),"Colonnes":cyl,
		"Rond":fruit,"Toile":couverture(),"Queue":PrismMesh.new()}
	for plan in [quai,etals]:
		for type in plan.lots:
			var mm := MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.use_colors=true
			mm.mesh=formes[type]
			if type=="Toile": mm.mesh.surface_set_material(0,toile)
			else: mm.mesh.material=dalles if type=="Dalles" else bois
			mm.instance_count=plan.lots[type].size()
			for i in mm.instance_count:
				var bloc=plan.lots[type][i]
				mm.set_instance_transform(i,bloc[0])
				mm.set_instance_color(i,bloc[1])
			var groupe := MultiMeshInstance3D.new()
			groupe.name=("Quai" if plan==quai else "Etals")+type
			groupe.multimesh=mm
			if type=="Dalles": groupe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(groupe)
		plan.free()
	var vendeuse := preload("res://ville/marchande.gd").new()
	vendeuse.name="Marchande"
	vendeuse.position=Vector3(-7.49,0,0)
	vendeuse.rotation.y=-PI/2
	add_child(vendeuse)

func ile(q):
	var contour := PackedVector2Array([Vector2(-14,-2),Vector2(-14,-7),Vector2(-12.2,-10.3),
		Vector2(-7,-11.3),Vector2(3,-11),Vector2(10,-11.4),Vector2(13.6,-9),
		Vector2(14.4,-3),Vector2(14,7.8),Vector2(11.6,10.5),Vector2(5,11.4),
		Vector2(-5,11.1),Vector2(-11,10.7),Vector2(-13.7,8.4),Vector2(-14,2)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var index := Geometry2D.triangulate_polygon(contour)
	for k in range(0,index.size(),3):
		var points := PackedVector3Array()
		for j in 3:
			var u := contour[index[k+j]]
			var p := Vector3(u.x,0,u.y)
			surface.set_normal(Vector3.UP)
			surface.add_vertex(p)
			points.append(p)
			points.append(p-Vector3.UP*1.9)
		var forme := ConvexPolygonShape3D.new()
		forme.points=points
		q.collision(Vector3.ZERO,forme)
	var sol := MeshInstance3D.new()
	sol.mesh=surface.commit()
	sol.material_override=get_node("../Place/Ile").material_override
	sol.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sol)
	for i in contour.size():
		var a := Vector3(contour[i].x,0,contour[i].y)
		var u := contour[(i+1)%contour.size()]
		var b := Vector3(u.x,0,u.y)
		var rot := Basis(Vector3.UP,atan2(b.x-a.x,b.z-a.z))
		q.pose((a+b)*.5-Vector3.UP*.965,Vector3(.38,1.9,a.distance_to(b)+.1),LIN,"Dalles",rot)
		if i<contour.size()-1: q.bord(a,b)

func pont(q):
	# Le tablier se prolonge sous la rive oblique. Une seule surface de marche.
	q.obstacle(Vector3(-23.56,-.15,0),Vector3(19.6,.30,4.2))
	for i in 55:
		var x := -33.29+.354*i
		q.pose(Vector3(x,-.098,0),Vector3(.347,.19,4.2),BOIS.lerp(MIEL,q.rng.randf_range(.33,.86)))
	for s in [-1,1]:
		var z: float = s*2.
		var debut := -33.12 if s>0 else -32.28
		var m := (debut-14.)*.5
		var longueur := -14.-debut
		q.obstacle(Vector3(m,1,z),Vector3(longueur+.5,3,.24))
		for y in [-.24,.29,.78]:
			q.pose(Vector3(m,y,z),Vector3(longueur,.14,.15),BOIS if y<.7 else MIEL)
		for j in 8:
			var x := lerpf(debut,-14.,j/7.)
			q.pose(Vector3(x,-.49,z),Vector3(.32,3.,.32),BOIS,"Colonnes")
			for h in [.66,.73,.96]:
				q.pose(Vector3(x,h,z),Vector3(.35,.063,.35),LIN if h<.9 else CIEL,"Colonnes")

func couverture() -> Mesh:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1,1]:
		var profil := [Vector2(0,3.24),Vector2(s*.82,2.88),Vector2(s*1.34,2.71),Vector2(s*1.34,2.47)]
		for i in 3:
			for k in [0,1,2,0,2,3]:
				var v: Vector2=profil[i+int(k in [1,2])]
				var u := float(k>=2)
				t.set_uv(Vector2(u,v.x))
				t.add_vertex(Vector3(v.x,v.y,(u-.5)*3.36))
	t.generate_normals()
	return t.commit()

func etal(q,p: Vector3,c: Color,produit: int):
	q.pose(p,Vector3.ONE,c,"Toile")
	toits.append(AABB(p+Vector3(-1.34,2.46,-1.68),Vector3(2.68,.8,3.36)))
	for s in [-1,1]:
		for z in [-1.4,1.4]:
			var pied := p+Vector3(s*.99,1.39,z)
			q.pose(pied,Vector3(.118,2.78,.118),BOIS)
			q.pose(pied+Vector3.UP*1.19,Vector3(.15,.16,.15),MIEL)
		q.pose(p+Vector3(0,2.66,s*1.4),Vector3(2.32,.115,.115),BOIS)
		q.pose(p+Vector3(-.58,.46,s*1.15),Vector3(.77,.92,.11),BOIS)
	# Le comptoir et les quatre poteaux délimitent un seul volume solide.
	q.obstacle(p+Vector3(0,1,0),Vector3(2.12,2,2.94))
	q.pose(p+Vector3(-.58,.93,0),Vector3(.96,.13,2.91),MIEL)
	for j in 3:
		var bac := p+Vector3(-.58,1.,(j-1)*.92)
		for s in [-1,1]:
			q.pose(bac+Vector3(.4*s,.075,0),Vector3(.04,.15,.88),BOIS)
			q.pose(bac+Vector3(0,.075,.42*s),Vector3(.82,.15,.04),BOIS)
		match produit:
			0:
				for k in 3:
					var f := bac+Vector3(0,.15,(k-1)*.24)
					q.pose(f,Vector3(.53,.19,.205),Color("70cce3"),"Rond")
					q.pose(f+Vector3(.245,0,0),Vector3(.22,.14,.17),CIEL,"Queue",Basis(Vector3.BACK,-PI/2))
					q.pose(f+Vector3(-.15,.077,0),Vector3(.046,.046,.046),Color("122340"),"Rond")
			1:
				for k in 13:
					var f := bac+Vector3((k%3-1)*.234,.132,(k/3-1)*.24)
					if k>=9: f=bac+Vector3((k%2-.5)*.24,.304,((k-9)/2-.5)*.24)
					q.pose(f,Vector3.ONE*.225,[CORAIL,Color("ff922c"),Color("94be32")][j],"Rond")
			2:
				for s in [-1,1]:
					var pot := bac+Vector3(0,0,s*.188)
					var couleur: Color=[TERRE,LAGON,OCRE][j]
					q.pose(pot+Vector3.UP*.21,Vector3(.355,.43,.355),couleur,"Rond")
					q.pose(pot+Vector3.UP*.39,Vector3(.18,.22,.18),couleur,"Colonnes")
					q.pose(pot+Vector3.UP*.485,Vector3(.23,.05,.23),LIN,"Colonnes")
					q.pose(pot+Vector3.UP*.511,Vector3(.175,.01,.175),BOIS,"Colonnes")

func _process(dt):
	# Raccourcir le bras de caméra avant le premier auvent, puis le
	# rallonger en douceur. Rester sur le rayon calculé par le socle.
	if not socle.cam.current: return
	var a := to_local(socle.cible)
	if a.x < -26. or absf(a.z)>23.: return
	var b := to_local(socle.cam.global_position)
	var longueur := maxf(.001,a.distance_to(b))
	var limite := 1.
	for toit in toits:
		var contact = toit.grow(.2).intersects_segment(a,b)
		if contact!=null:
			limite=minf(limite,a.distance_to(contact)/longueur)
	recul=minf(limite,move_toward(recul,1.,dt*1.9))
	if recul<1.:
		socle.cam.global_position=to_global(a.lerp(b,recul))
		socle.cam.look_at(socle.cible-Vector3.UP*clampf(1.3-.18*recul*longueur,0.,1.3))
