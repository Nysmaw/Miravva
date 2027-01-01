extends Node3D
# Les étals sont centrés sur le marché.
const Place = preload("res://ville/place.gd")
const BOIS = Color("98522a")
const MIEL = Color("d38a46")
const OCRE = Color("ffc04a")
const CIEL = Color("127bd3")
const CORAIL = Color("e9422c")
const LIN = Color("fff0cb")
const TERRE = Color("bc512b")
const LAGON = Color("0d929b")
const Halle = preload("res://ville/halle.gd")
const CENTRE = Vector3(-1.6,0,0)
var socle
var recul := 1.

func _ready():
	socle = get_parent().get_node("Socle")
	process_priority = 12
	var halle := MeshInstance3D.new()
	halle.name = "Halle"
	halle.position = CENTRE
	halle.mesh = Halle.new(true).construire()
	halle.material_override = preload("res://ville/populaires/chaux.tres")
	add_child(halle)
	var etals := Place.new()
	etals.sol = StaticBody3D.new()
	add_child(etals.sol)
	for x in Halle.AXES:
		for z in [-6.,6.]:
			etals.obstacle(CENTRE+Vector3(x,.34,z),Vector3(.82,.68,.82))
			etals.obstacle(CENTRE+Vector3(x,2.52,z),Vector3(.44,3.8,.44))
	etal(etals,Vector3(-8,0,0),0)
	for s in [-1,1]:
		for i in 2:
			# Comptoirs parallèles à l'allée, bacs tournés vers le centre.
			var rot := Basis(Vector3.UP,-s*PI/2)
			etals.repere = Transform3D(rot,Vector3(-2.5+i*6.,0,s*4.))
			etal(etals,Vector3(.58,0,0),1+i if s<0 else 1-i)
	var bois = get_node("../Place/Pierre").multimesh.mesh.material
	var cyl := CylinderMesh.new()
	cyl.height=1.
	cyl.radial_segments=10
	var fruit := SphereMesh.new()
	fruit.radial_segments=8
	fruit.rings=3
	var formes := {"Pierre": BoxMesh.new(),"Colonnes":cyl,"Rond":fruit,"Queue":PrismMesh.new()}
	for type in etals.lots:
		var mm := MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=formes[type]
		mm.mesh.material=bois
		mm.instance_count=etals.lots[type].size()
		for i in mm.instance_count:
			var bloc=etals.lots[type][i]
			mm.set_instance_transform(i,bloc[0])
			mm.set_instance_color(i,bloc[1])
		var groupe := MultiMeshInstance3D.new()
		groupe.name="Etals"+type
		groupe.multimesh=mm
		add_child(groupe)
	etals.free()
	var vendeuse := preload("res://ville/marchande.gd").new()
	vendeuse.name="Marchande"
	vendeuse.position=Vector3(-7.49,0,0)
	vendeuse.rotation.y=-PI/2
	add_child(vendeuse)

func etal(q,p: Vector3,produit: int):
	for s in [-1,1]:
		q.pose(p+Vector3(-.58,.46,s*1.15),Vector3(.77,.92,.11),BOIS)
	q.pose(p+Vector3(-.58,.48,0),Vector3(.71,.81,2.25),BOIS)
	q.obstacle(p+Vector3(-.58,.58,0),Vector3(.96,1.16,2.91))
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

# Abaisser le bras avant le débord de toiture, sans brusquer le zoom
# en passant sous la corniche. La hauteur reste libre loin du marché.
func _process(dt):
	if not socle.cam.current: return
	var a:Vector3 = to_local(socle.cible)-CENTRE
	if absf(a.x)>27. or absf(a.z)>24.:
		recul=1.
		return
	var b:Vector3 = to_local(socle.cam.global_position)-CENTRE
	var h:Vector3 = to_local(socle.heros.get_global_transform_interpolated().origin)-CENTRE
	h.y = a.y
	var bras := b-a
	# Le suivi amorti du socle peut couper un angle derrière le héros.
	var proche := 1.-smoothstep(8.,12.,maxf(absf(h.x)-1.5,absf(h.z)))
	a = a.lerp(h,proche)
	b = a+bras
	var ecart := 100.
	var limite := 1.
	var horizontal := Vector2(bras.x,bras.z)
	var distance := maxf(horizontal.length(),.001)
	var axe := horizontal/distance
	for i in 9:
		var p := a.lerp(b,i/8.)
		ecart = minf(ecart,maxf(absf(p.x)-10.1,absf(p.z)-8.))
	for x in Halle.AXES:
		for z in [-6.,6.]:
			var v := Vector2(x-a.x,z-a.z)
			var devant := v.dot(axe)
			if devant<=-1.: continue
			var cote := absf(v.cross(axe))
			var but := clampf((devant-.55)/distance,0.,1.)
			var effet := smoothstep(-1.,.32,devant)*(1.-smoothstep(.52,1.8,cote))
			limite = minf(limite,lerpf(1.,but,effet))
	recul = minf(limite,lerpf(recul,1.,1.-exp(-dt*3.5)))
	var marge := smoothstep(0.,6.,ecart)
	if marge==1. and recul>=.999: return
	var camera := a+bras*recul
	# Si le dos touche le poteau, passer au-dessus de la tête.
	camera.y = lerpf(2.98,minf(2.98,camera.y),smoothstep(.0,2.2,recul*distance))
	camera.y = lerpf(camera.y,b.y,marge)
	var vise := a+Vector3.UP*lerpf(-1.1,.5,smoothstep(.35,7.8,distance*recul))
	socle.cam.global_position = to_global(CENTRE+camera)
	socle.cam.look_at(to_global(CENTRE+vise),Vector3.UP if recul*distance>.005 else -Vector3(axe.x,0,axe.y))
