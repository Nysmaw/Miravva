extends Node3D
# Les menuiseries partagent une surface. Un seul MultiMesh contient tous
# les rouleaux, y compris les trois piles que le joueur peut ranger.
const BOIS = preload("bois.gdshader")
const PILES = [Vector3(-1.60,0,-.35), Vector3(1.72,0,-1.0), Vector3(-.72,0,-3.1)]
const OR = Color("efb94e")
const NOYER = Color("713625")
const MIEL = Color("bd6631")
const BLEU = Color("155880")
var rng := RandomNumberGenerator.new()
var surface := SurfaceTool.new()
var cube := BoxMesh.new().get_mesh_arrays()
var repere := Transform3D.IDENTITY
var rouleaux := MultiMesh.new()
var poses: Array[Transform3D] = []
var groupes := []
var ombres := []
var cachette := Node3D.new()

func boite(x,y,z,l,h,p,c:Color,angle:=0.):
	var tr := repere * Transform3D(Basis(Vector3.BACK,angle),Vector3(x,y,z))
	for i in cube[Mesh.ARRAY_INDEX]:
		surface.set_color(c)
		surface.set_normal(tr.basis*cube[Mesh.ARRAY_NORMAL][i])
		surface.add_vertex(tr*(cube[Mesh.ARRAY_VERTEX][i]*Vector3(l,h,p)))

func finir(parent: Node, mat: Material):
	var m := MeshInstance3D.new()
	m.mesh = surface.commit()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return m

func _ready():
	rng.seed = 1401
	var mat := ShaderMaterial.new()
	mat.shader = BOIS
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		var z := (i-13.5)*.4
		var jonction := rng.randf_range(-4,4)
		for a in [[-5.6,jonction],[jonction,5.6]]:
			boite((a[0]+a[1])/2.,-.05,z,a[1]-a[0]-.012,.1,.392,Color("c98145")*rng.randf_range(.85,1.1))
	boite(0,-.13,0,11.3,.12,11.3,NOYER)
	boite(0,5.96,0,11.3,.16,11.3,NOYER)
	for i in range(-2,3): boite(2.2*i,5.76,0,.26,.25,11.2,Color("522522"))
	# Tapis de l'Académie, galon double et losanges.
	boite(0,.006,1.65,2.85,.012,6.6,Color("13344a"))
	boite(0,.014,1.65,2.7,.008,6.46,OR)
	boite(0,.020,1.65,2.62,.008,6.38,BLEU)
	for s in [-1,1]:
		boite(s*1.10,.026,1.65,.032,.006,6.35,Color("75c8bb"))
		for j in 17: boite(s*1.205,.031,-1.37+j*.38,.10,.01,.11,OR)
	# Médaillon de la mer, incrusté dans le chemin de tapis.
	for i in 32:
		var a:=TAU*i/32
		var b:=TAU*(i+1)/32
		var centre:=Vector3(0,.034,3.04)
		var u:=Vector3(cos(a),0,sin(a))
		var v:=Vector3(cos(b),0,sin(b))
		for r in [.74,.62]:
			for q in [u*r,v*r,v*(r-.03),v*(r-.03),u*(r-.03),u*r]:
				surface.set_normal(Vector3.UP)
				point(centre+q,OR)
		var largeur:=.39*(1.-absf(sin(a))*.65)
		var largeur_b:=.39*(1.-absf(sin(b))*.65)
		for q in [Vector3.ZERO,Vector3(cos(a)*largeur,0,sin(a)*.5),Vector3(cos(b)*largeur_b,0,sin(b)*.5)]:
			surface.set_normal(Vector3.UP)
			point(centre+q,Color("65d9ce"))
	for i in 4:
		repere = Transform3D(Basis(Vector3.UP,i*PI/2),Vector3.ZERO)
		boite(0,2.95,-5.62,11.4,6,.16,Color("482334"))
		for j in [-2,-1,0,1,2]:
			if i==0 and j==0: continue
			bibliotheque(j*2.18)
	repere = Transform3D.IDENTITY
	fenetre()
	finir(self,mat)
	vitrail()
	for p in PILES:
		var debut := poses.size()
		for j in 6:
			var n := 5-j/2
			var angle := .38 if j%2==0 else 1.94
			for i in n:
				var base := Basis(Vector3.UP,angle)
				poses.append(Transform3D(base.scaled(Vector3.ONE*1.15),p+base*Vector3((i-(n-1)*.5)*.183,.14+.177*j,rng.randf_range(-.055,.055))))
		groupes.append(range(debut,poses.size()))
		ombres.append(ombre(p,.82))
	rouleaux.transform_format=MultiMesh.TRANSFORM_3D
	rouleaux.mesh=rouleau(mat)
	rouleaux.instance_count=poses.size()
	for i in poses.size(): rouleaux.set_instance_transform(i,poses[i])
	var lot := MultiMeshInstance3D.new()
	lot.multimesh=rouleaux
	lot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lot)
	add_child(cachette)
	cachette.hide()
	var papier := MeshInstance3D.new()
	papier.mesh=rouleaux.mesh
	papier.rotation=Vector3(.32,.45,1.1)
	papier.scale=Vector3.ONE*1.6
	cachette.add_child(papier)
	for i in 2:
		var halo := Sprite3D.new()
		halo.texture=degrade(Color("fff390"),.85)
		halo.pixel_size=.022 if i==0 else .009
		halo.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		halo.transparent=true
		cachette.add_child(halo)

func bibliotheque(x:float):
	boite(x,2.9,-5.51,2.18,5.8,.12,Color("391e28"))
	for j in 9:
		var y := .37+j*.61
		boite(x,y,-5.23,2.18,.075,.68,MIEL)
		boite(x,y+.025,-4.88,2.16,.025,.035,Color("eeaa61"))
		for k in 2:
			var a := x-.945+k*.96
			if rng.randf()<.26:
				for col in 4:
					for row in (3 if col in [1,2] else 2):
						poses.append(repere*Transform3D(Basis.IDENTITY,Vector3(a+.16+col*.17,y+.12+.16*row,-5.18+rng.randf_range(-.06,.06))))
			else:
				for b in 6:
					var h := rng.randf_range(.31,.51)
					var c:Color=[BLEU,Color("267878"),Color("aa4330"),Color("c07732"),Color("63384a"),Color("e1ac6d")][rng.randi_range(0,5)]
					var bx := a+.12+b*.145
					boite(bx,y+.04+h/2,-5.19,.132,h,.38,c)
					if b%2==0: boite(bx,y+h-.035,-4.99,.13,.025,.022,OR)
	boite(x,5.62,-5.21,2.18,.32,.76,NOYER)
	boite(x,5.47,-5.19,2.18,.06,.82,OR)
	boite(x,.17,-5.22,2.18,.34,.72,NOYER)
	for s in [-1,1]:
		boite(x+s*1.02,2.95,-5.15,.135,5.62,.72,NOYER)
		boite(x+s*1.02,2.95,-4.78,.07,5.52,.04,MIEL)
		for y in [.28,5.35]: boite(x+s*1.02,y,-5.1,.19,.16,.85,OR)

func fenetre():
	boite(0,2.9,-5.35,2.22,5.8,.23,Color("f4d293"))
	boite(0,2.9,-5.17,2.1,3.68,.22,NOYER)
	for i in 16:
		var a := PI*(i+.5)/16
		boite(cos(a)*.98,4.55+sin(a)*.98,-4.98,.215,.16,.32,MIEL,a-PI/2)
		boite(cos(a)*.89,4.55+sin(a)*.89,-4.94,.19,.04,.32,OR,a-PI/2)
	for x in [-.96,-.31,.31,.96]:
		boite(x,2.85,-4.94,.115 if absf(x)>.5 else .052,3.48,.13,MIEL)
	for y in [1.32,2.37,3.45,4.55]: boite(0,y,-4.93,2,.065,.16,MIEL)
	for a in [0.,PI/4,PI/2,-PI/4]:
		boite(.43*sin(a),4.55+.43*cos(a),-4.94,.045,.87,.08,OR,-a)
	boite(0,1.16,-5.,2.34,.19,1.03,MIEL)
	boite(0,1.24,-4.49,2.34,.045,.07,OR)
	boite(0,.59,-5.18,2.25,1.02,.52,NOYER)
	for x in [-.66,0,.66]:
		boite(x,.62,-4.9,.57,.79,.09,MIEL)
		boite(x,.62,-4.83,.24,.24,.05,OR,PI/4)

func peint(transparent:=false):
	var mat := StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if transparent: mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func point(p:Vector3,c:Color):
	surface.set_color(c)
	surface.add_vertex(p)

func vitrail():
	for i in 24:
		var a := PI*i/24
		var b := PI*(i+1)/24
		point(Vector3(0,4.54,-5.04),Color("fff9bd"))
		for t in [a,b]: point(Vector3(.94*cos(t),4.54+.94*sin(t),-5.04),Color("6dd7ef"))
	for i in [0,1,2,2,3,0]:
		point(Vector3(.94 if i in [1,2] else -.94,4.56 if i>=2 else 1.23,-5.04),Color("7cd8ff" if i>=2 else "fffdda"))
	finir(self,peint())
	for j in 3:
		var x := -.9+j*.63
		for i in [0,1,2,2,3,0]:
			var u := x+(.57 if i in [1,2] else 0.)
			if i>=2: point(Vector3(u,4.51,-4.91),Color(1,.95,.66,.41))
			else: point(Vector3(1.86+u*1.35,.04,.85),Color(1,.93,.6,.06))
	finir(self,peint(true))

func rouleau(mat:Material):
	# Papier roulé, lien de cuir et deux extrémités creuses.
	var anneaux := [[-.35,.033,NOYER],[-.35,.078,Color("ffe5a0")],[-.05,.078,Color("edc37e")],[.05,.081,Color("ac3524")],[.35,.078,Color("ffdb91")],[.35,.032,Color("ffeeb3")]]
	for j in anneaux.size()-1:
		for i in 8:
			for k in [0,1,2,2,3,0]:
				var a := TAU*(i+(1 if k in [1,2] else 0))/8
				var r = anneaux[j+(1 if k>=2 else 0)]
				var n := Vector3(cos(a),sin(a),0)
				surface.set_normal(n)
				surface.set_color(anneaux[j+1][2])
				surface.add_vertex(n*r[1]+Vector3.BACK*r[0])
	var m := surface.commit()
	m.surface_set_material(0,mat)
	return m

func degrade(c:Color, opacite:float):
	var g := GradientTexture2D.new()
	g.gradient=Gradient.new()
	g.gradient.colors=PackedColorArray([Color(c,opacite),Color(c,0)])
	g.fill=GradientTexture2D.FILL_RADIAL
	g.fill_from=Vector2(.5,.5)
	g.fill_to=Vector2(.98,.5)
	return g

func ombre(p:Vector3,r:float):
	var o := Sprite3D.new()
	o.texture=degrade(Color("220e18"),.82)
	o.rotation.x=-PI/2
	o.pixel_size=r/32.
	o.position=p+Vector3.UP*.045
	add_child(o)
	return o

func ranger(i:int):
	for j in groupes[i]: rouleaux.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),Vector3.DOWN))
	ombres[i].hide()

func porte():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pivot=Node3D.new()
	add_child(pivot)
	pivot.position=Vector3(-.87,0,4.68)
	var mat=ShaderMaterial.new()
	mat.shader=BOIS
	boite(.87,1.42,.09,1.84,2.84,.14,Color("19394c"))
	boite(.87,2.89,0,2.04,.18,.23,MIEL)
	for x in [-.08,1.82]:boite(x,1.44,0,.15,2.88,.21,MIEL)
	finir(pivot,mat)
	var battant=Node3D.new()
	pivot.add_child(battant)
	for i in 8:boite(.108+i*.216,1.4,0,.208,2.8,.08,NOYER if i%2 else Color("844226"))
	for y in [.31,2.48]:boite(.86,y,-.066,1.7,.13,.06,MIEL)
	boite(1.51,1.24,-.11,.12,.12,.16,OR)
	finir(battant,mat)
	return battant
