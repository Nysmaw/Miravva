extends Node3D
const ENTREE := Vector3(10,0,68)
const BOIS := Color("995734")
const FER := Color("455062")
const TERRE := Color("c99560")
const PIERRE := Color("e4cda2")
var ville := []
var lots := {}
var limite_entree:StaticBody3D
var ombre_goutte:Sprite3D
var goutte := Node3D.new()
var temps := 0.
var fixes
var ombres:bool
var recul:float
var energie:float
var options:=[]
var ombre_heros:Sprite3D
var ombre_amie:Sprite3D
var flanc:=1.
var retard:=0.
@onready var socle = get_parent().get_node("Socle")
@onready var amie = get_parent().amie

func _ready():
	process_priority=12
	for n in get_parent().get_children():
		if n==self or n==socle or n==amie or n is Camera3D: continue
		ville.append(n)
		get_parent().remove_child(n)
	fixes=socle.corps.get_shader_parameter("fixes")
	socle.corps.set_shader_parameter("fixes",false)
	ombres=socle.get_node("Lumiere").shadow_enabled
	socle.get_node("Lumiere").shadow_enabled=false
	energie=socle.get_node("Lumiere").light_energy
	socle.get_node("Lumiere").light_energy=.95
	for n in socle.cmd.get_children():
		if n.visible:
			options.append(n)
			n.hide()
	recul=socle.recul
	socle.recul=6.7
	get_parent().placer(Vector3(0,.01,0),PI)
	socle.cmd.pitch=.23
	socle.cam.make_current()
	amie.position=Vector3(1,0,-.8)
	amie.rotation.y=0
	construire()

func quitter():
	for n in ville: get_parent().add_child(n)
	ville.clear()
	socle.corps.set_shader_parameter("fixes",fixes)
	socle.get_node("Lumiere").shadow_enabled=ombres
	socle.get_node("Lumiere").light_energy=energie
	for n in options: n.show()
	socle.recul=recul
	get_parent().remove_child(self)
	queue_free()

func _exit_tree():
	for n in ville: n.free()
	ville.clear()

func piece(p:Vector3,taille:Vector3,c:Color,rot:=Basis.IDENTITY,forme:="bloc"):
	if not lots.has(forme): lots[forme]=[]
	lots[forme].append([Transform3D(rot.scaled_local(taille),p),c])

func mur(p:Vector3,taille:Vector3,rot:=Basis.IDENTITY):
	var b:=StaticBody3D.new()
	var forme:=CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=taille
	b.add_child(forme)
	b.transform=Transform3D(rot,p)
	add_child(b)
	return b

func assembler(parent:Node3D):
	for type in lots:
		var m:=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.use_colors=true
		var forme:PrimitiveMesh=BoxMesh.new()
		if type=="rond":
			forme=SphereMesh.new()
			forme.radial_segments=16
			forme.rings=10
		elif type=="sapin":
			forme=CylinderMesh.new()
			forme.top_radius=0
			forme.height=1
			forme.radial_segments=9
		elif type=="roue":
			forme=TorusMesh.new()
			forme.inner_radius=.32
			forme.outer_radius=.45
			forme.rings=16
			forme.ring_segments=6
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		if parent==goutte: mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.roughness=.92
		forme.material=mat
		m.mesh=forme
		m.instance_count=lots[type].size()
		for i in m.instance_count:
			m.set_instance_transform(i,lots[type][i][0])
			m.set_instance_color(i,lots[type][i][1])
		var lot:=MultiMeshInstance3D.new()
		lot.multimesh=m
		parent.add_child(lot)
	lots.clear()

func construire():
	var rng:=RandomNumberGenerator.new()
	rng.seed=210
	mur(Vector3(5,-.51,33),Vector3(28,1,71))
	mur(Vector3(0,1,-1.7),Vector3(6,3,.3))
	limite_entree=mur(Vector3(10,1,67),Vector3(8,3,.4))
	mur(Vector3(10,1,70),Vector3(8,3,.4))
	for s in [-1,1]:
		mur(Vector3(10+s*2.35,1,68.3),Vector3(.4,3,3.8))
		mur(Vector3(10+s*3.1,1,67),Vector3(1.9,3,.4))
	# Le pont fait dix mètres. Deux tronçons de 28 et 31,6 m après le tablier.
	for i in range(-5,32):
		piece(Vector3(0,-.14,i*.32),Vector3(5.4,.28,.31),BOIS.lightened(rng.randf_range(.04,.27)))
	for s in [-1,1]:
		for i in 8:
			piece(Vector3(s*2.52,-.25,-1.5+i*1.65),Vector3(.28,2.7,.28),BOIS)
		for y in [.42,.89]:
			piece(Vector3(s*2.52,y,4.24),Vector3(.16,.14,11.8),BOIS)
		mur(Vector3(s*2.45,1,4.24),Vector3(.32,3,12))
		mur(Vector3(s*3,1,10),Vector3(1.3,3,.35))
	piece(Vector3(5,-1.09,53),Vector3(125,2,86.2),Color("8da752"))
	for k in 2:
		var a:=Vector3(0,0,10) if k==0 else Vector3(0,0,38)
		var b:=Vector3(0,0,38) if k==0 else ENTREE
		var r:=Basis(Vector3.UP,atan2(b.x-a.x,b.z-a.z))
		var l:=a.distance_to(b)
		var milieu:=(a+b)*.5
		piece(milieu-Vector3.UP*(.055+.004*k),Vector3(6.6,.1,l+1.12),TERRE,r)
		for s in [-1,1]:
			mur(milieu+r.x*s*3.48+Vector3.UP,Vector3(.35,3,l+1.15),r)
			for j in 17:
				var p:Vector3=a.lerp(b,j/17.)+r.x*s*rng.randf_range(3.9,4.8)
				var h:=rng.randf_range(.36,1.35)
				piece(p,Vector3(1.25,h,1.84),PIERRE.darkened(rng.randf_range(.08,.27)),r*Basis(Vector3.UP,rng.randf_range(-.24,.24)))
				if j%6==2: arbre(p+r.x*s*rng.randf_range(3,10),rng.randf_range(3.1,5.6))
				piece(p+Vector3.DOWN*.43+r.x*s*5,Vector3(9,1.3,5),Color("90ae54"),r,"rond")
		for i in 55:
			var p:=a.lerp(b,rng.randf())+r.x*rng.randf_range(-3,3)
			piece(p,Vector3(.29,.012,.17),TERRE.darkened(rng.randf_range(.03,.13)),r,"rond")
	# Bancs de calcaire en retrait et front de taille.
	for i in range(-10,11):
		var h:=rng.randf_range(8,15)-absf(i)*.45
		for j in 3:
			var p:=Vector3(10+3.45*i,h*(j+.5)/3,76+j*1.7+rng.randf_range(-.6,.6))
			piece(p,Vector3(3.65,h/3+.08,7),PIERRE.darkened(rng.randf_range(.01,.18)),Basis(Vector3.UP,rng.randf_range(-.09,.09)))
			if j==2: piece(p+Vector3.UP*h/6,Vector3(3.9,.45,7.1),Color("879c49"))
	piece(Vector3(10,2.25,71),Vector3(5,4.6,2),Color("181524"))
	for s in [-1,1]:
		piece(Vector3(10+s*2.6,2.4,70),Vector3(.48,4.8,.66),BOIS)
		for i in 4:
			piece(Vector3(10+s*(4+i*1.65),1.2,70-i*.28),Vector3(2,2.5+i*.45,3),PIERRE.darkened(.13*i))
	piece(Vector3(10,4.65,70),Vector3(6,.65,.7),BOIS)
	for i in 9:
		piece(Vector3(13.4+i%3,.46+floori(i/3.)*.92,65+i%2),Vector3(.98,.91,.98),PIERRE.darkened(.035*i))
	chariot(Vector3(4.65,0,65.6))
	for i in 2:
		var p:=Vector3(12.65+i*.6,.55,64.7+i)
		var r:=Basis(Vector3.BACK,-.39+i*.68)
		piece(p,Vector3(.075,1.45,.075),BOIS,r)
		for s in [-1,1]:
			piece(p+r.y*.64+r.x*.19*s,Vector3(.43,.11,.105),FER,r*Basis(Vector3.BACK,-s*.22))
	assembler(self)
	add_child(goutte)
	goutte.position=ENTREE
	modeler_goutte()
	ombre_heros=ombre(.53)
	ombre_amie=ombre(.53)
	ombre_goutte=ombre(.82)
	ombre_goutte.position=ENTREE+Vector3.UP*.018
	for s in [-1,1]:
		piece(Vector3(.21*s,.04,-.567),Vector3(.16,.33,.13),Color.WHITE,Basis.IDENTITY,"rond")
	assembler(goutte)

func arbre(p:Vector3,h:float):
	piece(p+Vector3.UP*h*.23,Vector3(.42,h*.55,.42),BOIS)
	for j in 2:
		var l:=h*(.65-.15*j)
		piece(p+Vector3.UP*h*(.53+.22*j),Vector3(l,l,l),Color("397554").lightened(.1*j),Basis.IDENTITY,"sapin")

func chariot(p:Vector3):
	for s in [-1,1]:
		var moyeu:=p+Vector3(s*.86,.4,0)
		piece(moyeu,Vector3.ONE,FER,Basis(Vector3.BACK,PI/2),"roue")
		for j in 4:
			piece(moyeu,Vector3(.12,.06,.81),BOIS,Basis(Vector3.RIGHT,PI*j/4))
		piece(p+Vector3(.52*s,.52,-1.15),Vector3(.1,.12,3.8),BOIS)
	for j in 3:
		piece(p+Vector3(0,.67+j*.21,0),Vector3(1.46+j*.09,.2,1.84),BOIS.lightened(.07*j))
	for i in 3:
		piece(p+Vector3(.2*(i-1),1.25,.55*(i-1)),Vector3(.71,.56,.52),PIERRE,Basis(Vector3.UP,i*.7))

func _process(dt):
	temps+=dt
	goutte.position.y=1.03+.14*sin(temps*2.7)
	ombre_heros.visible=socle.corps3d.visible
	ombre_amie.visible=amie.visible
	ombre_heros.position=socle.heros.get_global_transform_interpolated().origin+Vector3.UP*.03
	ombre_amie.position=amie.get_global_transform_interpolated().origin+Vector3.UP*.02
	if get_parent().etape not in ["chemin","retour_carriere","termine"]: return
	var p:Vector3=socle.heros.position
	var cap:=Vector3.BACK.rotated(Vector3.UP,socle.tourne)
	var droite:=Vector3(cap.z,0,-cap.x)
	var but:=p-cap*.94+droite*flanc*.91
	var limite:=2.04 if but.z<10.5 else 3.04
	if absf(but.x-maxf(0,but.z-38)/3)>limite:
		flanc=-flanc
		but=p-cap*.94+droite*flanc*.91
	but.z=clampf(but.z,-1.3,66.4 if goutte.visible else 69.25)
	if but.z>66: limite=1.86
	but.y=0
	var axe:=minf(10,maxf(0,but.z-38)/3)
	but.x=clampf(but.x,axe-limite,axe+limite)
	var d:float=amie.position.distance_to(but)
	retard=retard+dt if d>1.8 else 0.
	if d>4 or retard>.65:
		amie.position=but
		amie.reset_physics_interpolation()
	else:
		amie.position=amie.position.lerp(but,1-exp(-dt*13))
	amie.rotation.y=lerp_angle(amie.rotation.y,socle.tourne,1-exp(-dt*14))
	for cle in ["pose","phase_course","course","marche","inclinaison"]:
		amie.Dessin.regler(amie.mat,cle,socle.corps.get_shader_parameter(cle))
	# Hors du couloir entre l'objectif et le héros, même en demi-tour.
	var vers_camera:Vector3=socle.cam.position-p
	vers_camera.y=0
	var proche:=Geometry3D.get_closest_point_to_segment(amie.position,p,p+vers_camera)
	amie.visible=amie.position.distance_to(proche)>.48

func ombre(r:float)->Sprite3D:
	var g:=GradientTexture2D.new()
	g.gradient=Gradient.new()
	g.gradient.colors=PackedColorArray([Color("311b26bb"),Color("311b2600")])
	g.fill=GradientTexture2D.FILL_RADIAL
	g.fill_from=Vector2(.5,.5)
	g.fill_to=Vector2(1,.5)
	var o:=Sprite3D.new()
	o.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	o.texture=g
	o.rotation.x=-PI/2
	o.pixel_size=r/32.
	add_child(o)
	return o

func modeler_goutte():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profil:=[Vector2(0,-.61),Vector2(.33,-.55),Vector2(.53,-.39),
		Vector2(.63,-.14),Vector2(.608,.1),Vector2(.52,.3),Vector2(.35,.52),
		Vector2(.17,.79),Vector2(.055,1.03),Vector2(0,1.25)]
	for i in profil.size()-1:
		for j in 28:
			for coin in [0,1,2,2,1,3]:
				var p:Vector2=profil[i+(coin>>1)]
				var a:float=TAU*(j+(coin&1))/28.
				st.set_color(Color("0758ce").lerp(Color("49daff"),(p.y+.6)/1.85))
				st.add_vertex(Vector3(p.x*sin(a),p.y,p.x*cos(a)))
	st.index()
	st.generate_normals(true)
	var corps:=MeshInstance3D.new()
	corps.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.21
	corps.material_override=mat
	goutte.add_child(corps)

func liberer():
	goutte.hide()
	ombre_goutte.hide()
	limite_entree.collision_layer=0

func dissoudre():
	var gerbe:=MultiMeshInstance3D.new()
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	var bille:=SphereMesh.new()
	bille.radial_segments=9
	bille.rings=4
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("31baf9")
	bille.material=mat
	m.mesh=bille
	m.instance_count=42
	gerbe.multimesh=m
	add_child(gerbe)
	gerbe.position=goutte.position
	var t:=create_tween()
	t.tween_method(func(u:float):
		goutte.scale=Vector3.ONE*maxf(.001,1.-u*2.5)
		ombre_goutte.modulate.a=1.-u
		for i in m.instance_count:
			var a:=i*2.4
			var p:=Vector3(sin(a),0,cos(a))*(.12+u*(.65+i%7*.19))
			p.y=(i%5)*.12+(1.+i%9*.45)*u-6.*u*u
			var r:=(.09+i%4*.035)*sin(PI*u)
			m.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*maxf(.001,r)),p))
	,0.,1.,1.15)
	await t.finished
	gerbe.queue_free()
	liberer()
