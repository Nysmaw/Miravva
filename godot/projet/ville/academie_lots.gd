@tool
extends RefCounted
## Lots de formes unitaires. Les surfaces courbes sont partagées entre toutes
## les travées d'un même niveau de détail.
var formes := {}
var lots := {}
var mat := ShaderMaterial.new()
var origine := Vector3.ZERO
var rotation := Basis.IDENTITY

func _init():
	mat.shader = preload("res://ville/academie.gdshader")
	mat.set_shader_parameter("roche",preload("res://assets/roche.jpg"))
	formes["Pierre"] = BoxMesh.new()
	var cyl := CylinderMesh.new()
	cyl.height = 1.
	cyl.radial_segments = 10
	cyl.rings = 0
	formes["Colonne"] = cyl
	var feuille := SphereMesh.new()
	feuille.radial_segments = 7
	feuille.rings = 2
	formes["Fleurs"] = feuille

func pose(p:Vector3, taille:Vector3, c:Color, type:="Pierre", rot:=Basis.IDENTITY):
	if not lots.has(type):
		lots[type] = []
	lots[type].append([Transform3D(rotation*rot.scaled_local(taille),origine+rotation*p),c])

func tige(a:Vector3,b:Vector3,d:float,c:Color):
	var rot := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	pose((a+b)*.5,Vector3(d,a.distance_to(b)+.01,d),c,"Colonne",rot)

func termine(parent:Node3D, debut:=0., fin:=0.):
	for nom in lots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = formes[nom]
		mm.instance_count = lots[nom].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,lots[nom][i][0])
			mm.set_instance_color(i,lots[nom][i][1])
		var g := MultiMeshInstance3D.new()
		g.name = nom
		g.multimesh = mm
		g.material_override = mat
		if debut>0. or fin>0.:
			# Centre strictement identique pour éviter les trous à la bascule.
			g.custom_aabb = AABB(Vector3(-16,-1.1,-16),Vector3(32,19,32))
			g.visibility_range_begin = debut
			g.visibility_range_end = fin
		if nom in ["Fleurs","Ornement","Rameaux","Dalles","Eau"] or (debut>0. and nom not in ["Pierre","Voute","Coupole"]):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(g)
	lots.clear()

# Polygones en relief dans le plan XY, épaisseur unitaire suivant Z.
func prisme(nom:String,points:PackedVector2Array):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := Geometry2D.triangulate_polygon(points)
	for cote in [-1,1]:
		for i in tri:
			st.set_normal(Vector3.BACK*cote)
			st.add_vertex(Vector3(points[i].x,points[i].y,.5*cote))
	for i in points.size():
		var a := points[i]
		var b := points[(i+1)%points.size()]
		var n := Vector3(b.y-a.y,a.x-b.x,0).normalized()
		for v in [Vector3(a.x,a.y,-.5),Vector3(b.x,b.y,-.5),Vector3(b.x,b.y,.5),
				Vector3(a.x,a.y,-.5),Vector3(b.x,b.y,.5),Vector3(a.x,a.y,.5)]:
			st.set_normal(n)
			st.add_vertex(v)
	st.index()
	formes[nom] = st.commit()

func arches(n:int):
	var arc := PackedVector2Array()
	var cadre := PackedVector2Array()
	for i in n+1:
		var v := Vector2.from_angle(PI*i/n)
		arc.append(v)
		cadre.append(v*1.13)
	var plein := arc.duplicate()
	plein.append_array([Vector2(-1,-1.9),Vector2(1,-1.9)])
	prisme("Baie",plein)
	arc.reverse()
	cadre.append_array(arc)
	prisme("Moulure",cadre)
	var mur := PackedVector2Array([Vector2(1,1.22),Vector2(-1,1.22)])
	mur.append_array(arc)
	prisme("Voute",mur)
	prisme("Fronton",PackedVector2Array([Vector2(-1,0),Vector2(1,0),Vector2(0,1)]))

# Profil (rayon, hauteur), du bas vers le haut.
func tour(nom:String,profil:Array,n:int):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in profil.size()-1:
		var a:Vector2 = profil[k]
		var b:Vector2 = profil[k+1]
		for i in n:
			for j in [0,2,1,2,3,1]:
				var p := a if j<2 else b
				var dir := Basis(Vector3.UP,TAU*(i+j%2)/n).z
				st.set_normal((dir*(b.y-a.y)+Vector3.UP*(a.x-b.x)).normalized())
				st.add_vertex(dir*p.x+Vector3.UP*p.y)
	st.index()
	formes[nom] = st.commit()
