extends Node3D
const A="res://assets/"
var corps: ShaderMaterial
var corps3d := Node3D.new()
var amie := preload("res://histoire/binome.gd").new()
var cmd := preload("res://commandes.gd").new()
var cam := Camera3D.new()
var vitesse := 0.
var sprint := false
const COURSE := 5.3


# Longueurs d'appui et correction de phase du socle. Le trajet réellement
# parcouru par chaque modèle pilote la phase de chaque personnage.
class Pas:
	const PAS := 490. * 1.55 / 912.
	const FOULEE := 3.36
	const APPUI := 6. / 30. + 1. - .904
	var decalage := 0.
	var phase := APPUI
	var elan := 0.
	var transition := 0.
	func avancer(acteur:Node3D, mat:ShaderMaterial, cible:Vector3, dt:float, court:bool, facteur:float):
		var trajet := cible - acteur.position
		var distance := trajet.length()/facteur
		var avant := smoothstep(0.,1.,transition)
		transition = move_toward(transition, 1. if court and distance > .00001 else 0., dt/.2)
		var course := smoothstep(0.,1.,transition)
		elan = move_toward(elan, 1. if distance > .00001 else 0., dt/.16)
		if distance > .00001:
			acteur.rotation.y = lerp_angle(acteur.rotation.y,atan2(trajet.x,trajet.z),1.-exp(-dt*20.))
			var longueur := lerpf(PAS,FOULEE,(avant+course)*.5)
			var ecart := fposmod(phase+.5*distance/longueur-APPUI+.25,.5)-.25
			phase += maxf(0.,distance-(course-avant)*(FOULEE-PAS)*ecart*elan)/longueur
		elif elan == 0.:
			phase = APPUI
		var appui := fposmod(phase-APPUI+.25,.5)-.25
		var correction := (FOULEE/(1560.*1.55/912.)-1.)*clampf(appui,-.10,.10)
		correction *= 1.-smoothstep(.10,.25,absf(appui))
		mat.set_shader_parameter("phase_course",fposmod(phase+decalage+.904+correction,1.))
		mat.set_shader_parameter("course",course)
		mat.set_shader_parameter("pose",fposmod(phase+decalage,1.))
		mat.set_shader_parameter("marche",elan)
		acteur.position = cible

var pas := Pas.new()
var suite := Pas.new()

func charger():
	corps = ShaderMaterial.new()
	corps.shader = load("res://shaders/gouache.gdshader")
	corps.set_shader_parameter("visage", load(A + "visage.png"))
	corps.set_shader_parameter("poses", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(A + "heros_pos.bin"))))
	corps.set_shader_parameter("normales", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(A + "heros_nor.bin"))))
	for type in ["pos", "nor"]:
		var format := Image.FORMAT_RGBAH if type == "pos" else Image.FORMAT_RGBA8
		var data := FileAccess.get_file_as_bytes(A + "heros_course_" + type + ".bin")
		var image := Image.create_from_data(1024, 316, false, format, data)
		corps.set_shader_parameter("course_" + type, ImageTexture.create_from_image(image))
	var s: Node = load(A + "heros.glb").instantiate()
	var i := MeshInstance3D.new()
	i.mesh = s.find_children("*", "MeshInstance3D", true, false)[0].mesh
	s.free()

	i.material_override = corps
	i.custom_aabb = AABB(Vector3(-1, -.2, -1), Vector3(2, 2.2, 2))
	corps3d.add_child(i)

# Sud local = -Z, est = -X. Coordonnées fixes, jamais recentrées sur le joueur.
const PONT=90.
const LARGEUR=1.94
var arbres:Array[Vector3]=[]
var rng=RandomNumberGenerator.new()
func r(a,b):
	return rng.randf_range(a,b)
func axe(s):
	return -5.3*pow(sin(PI*clampf(s/86.,0.,1.)),2.)
func eau(x):
	return PONT+2.*sin(x*.14)*smoothstep(3.,16.,absf(x))
func hauteur(x:float,s:float)->float:
	var d=absf(x-axe(s))
	var plaine=1.15+.64*sin(.095*s)+.41*sin(.16*s+x*.039)+smoothstep(2.,21.,d)*(.82*sin(.18*x+.09*s)+.71*cos(.21*s-.11*x))
	var cote=x+95.+3.*sin(s*.09)
	var rive=absf(s-eau(x))
	var y=lerpf(-1.0,plaine,smoothstep(5.,70.,cote))
	y+=smoothstep(45.,128.,maxf(x,maxf(-s,s-102.)))*(23.+6.*sin(x*.09+s*.07)+5.*sin(x*.154-s*.084))
	y=lerpf(-1.+(rive-4.65)*.39,y,smoothstep(5.,11.,rive))
	y=lerpf(y,.62,smoothstep(74.,82.9,90.-absf(90.-s))*(1.-smoothstep(83.,84.,90.-absf(90.-s)))*(1.-smoothstep(1.98,3.5,absf(x))))
	return minf(y,-1.+.21*cote)
func pos(x,s):
	return Vector3(x,hauteur(x,s),-s)

class Lot:
	var pts=PackedVector3Array()
	var uv=PackedVector2Array()
	var couleurs=PackedColorArray()
	var indices=PackedInt32Array()
	func point(p,u,c):
		pts.append(p)
		uv.append(u)
		couleurs.append(c)
	func face(a,b,c,d):
		indices.append_array(PackedInt32Array([a,b,c,a,c,d]))
	func quad(a,b,c,d,k,repeat=Vector2.ONE):
		var i=pts.size()
		# La face est orientée par ses sommets.
		point(a,Vector2(0,repeat.y),k)
		point(b,repeat,k)
		point(c,Vector2(repeat.x,0),k)
		point(d,Vector2.ZERO,k)
		face(i,i+1,i+2,i+3)
	func installer(parent,mat):
		if not pts.size():return
		var tab=[]
		tab.resize(Mesh.ARRAY_MAX)
		tab[Mesh.ARRAY_VERTEX]=pts
		tab[Mesh.ARRAY_TEX_UV]=uv
		tab[Mesh.ARRAY_COLOR]=couleurs
		tab[Mesh.ARRAY_INDEX]=indices
		var obj=MeshInstance3D.new()
		obj.mesh=ArrayMesh.new()
		obj.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,tab)
		obj.material_override=mat
		parent.add_child(obj)
func mat(nom,params):
	var m=ShaderMaterial.new()
	m.shader=load("res://"+nom+".gdshader")
	for cle in params:
		m.set_shader_parameter(cle,load("res://art/"+params[cle]))
	return m
var sol=mat("sol",{"vert":"herbe.jpg","ocre":"terre.jpg"})
var bois=mat("bois",{"grain":"peint_bois.jpg"})
var roc=mat("bois",{"grain":"roche.jpg"})
var feuilles=mat("bouquet",{"feuille":"feuilles.webp"})
var fleurs=mat("bouquet",{"feuille":"bouquet.webp"})
var branches=Lot.new()
var couronne=Lot.new()
var pierres=Lot.new()
func grille(a,b):
	var v=[]
	var i=-230.
	while i<330:
		v.append(i)
		i+=clampf(maxf(a-i,i-b)*.085,.46,4.)
	return v
func terrain():
	var g=Lot.new()
	var xx=grille(-17,15)
	var ss=grille(-6,103)
	var l=xx.size()
	for s in ss:
		var proches=arbres.filter(func(t):return absf(t.y-s)<t.z*6.)
		for x in xx:
			var ombre=0.
			for t in proches:
				var d=Vector2(x-t.x-.75*t.z,s-t.y+.65*t.z).length()
				ombre=maxf(ombre,1.-smoothstep(3.15*t.z,5.85*t.z,d))
			var i=g.pts.size()
			var bord=absf(x-axe(s))-LARGEUR+.19*sin(s*1.6)+.11*sin(s*.7)+maxf(0.,maxf(-s-2.,s-86.))
			g.point(pos(x,s),Vector2(bord,0),Color(ombre,0,0))
			if i>=l and i%l:g.face(i-l-1,i-1,i,i-l)
	g.installer(self,sol)
	var mer=MeshInstance3D.new()
	mer.mesh=PlaneMesh.new()
	mer.mesh.size=Vector2(950,950)
	mer.position.y=-1.
	mer.material_override=mat("mer",{})
	add_child(mer)

func boite(lot,p,h,c):
	var x=Vector3.RIGHT*h.x*.5
	var y=Vector3.UP*h.y*.5
	var z=Vector3.BACK*h.z*.5
	lot.quad(p-x+y+z,p+x+y+z,p+x+y-z,p-x+y-z,c,Vector2(h.x,h.z))
	for ab in [[x,z],[z,-x],[-x,-z],[-z,x]]:
		var a=ab[0]
		var b=p+ab[1]
		lot.quad(b-a-y,b+a-y,b+a+y,b-a+y,c*.74)
func tablier(s):
	return .62+.23*cos((s-90.)*PI/14.)
func construire():
	for i in 48:
		var s=83.+i*.30
		boite(branches,Vector3(0,tablier(s)-.12,-s),Vector3(r(4.06,4.24),.24,.298),Color(.70,.61,.58)*r(.74,1.))
	for k in [-1,1]:
		for i in 9:
			var s=83.+i*1.75
			boite(branches,Vector3(k*1.94,tablier(s)-.47,-s),Vector3(.23,3.44,.23),Color(.43,.36,.33))
			boite(branches,Vector3(k*1.94,tablier(s)+1.15,-s),Vector3(.25,.105,.25),Color(.18,.2,.24))
			if i<8:
				for y in [.49,1.02]:
					boite(branches,Vector3(k*1.94,tablier(s+.88)+y,-s-.875),Vector3(.14,.155,1.8),Color(.64,.53,.42))
	for i in 14:
		var s=i*.41-1.8
		for j in 8:
			if r(0,1)<smoothstep(-.4,4.,s):continue
			var x=(j-3.5)*.49+(i%2)*.18
			boite(pierres,pos(x,s)-Vector3.UP*.04,Vector3(.466,.19,.397),Color(1.,.96,.89)*r(.84,1.))
func radial(a):
	return Vector3(cos(a),0,sin(a))
func touffe(lot,p,w,h,ang,c,penche=0.):
	var a=radial(ang)*w*.5
	var b=Vector3.UP*h+radial(ang+PI*.5)*penche
	lot.quad(p-a,p+a,p+a+b,p-a+b,c)
func rameau(ps,rs,n):
	var v=Vector3.RIGHT
	for i in ps.size():
		var d=(ps[mini(ps.size()-1,i+1)]-ps[maxi(0,i-1)]).normalized()
		var z=d.cross(v).normalized()
		v=z.cross(d)
		for j in n+1:
			var a=TAU*j/n+.24*i
			var normal=cos(a)*v+sin(a)*z
			var idx=branches.pts.size()
			var k=normal.dot(Vector3(-.72,.66,-.16))
			var c=Color(.44,.40,.39)*(.76+.46*k+.17*cos(7.*a-.41*i))
			branches.point(ps[i]+normal*rs[i]*(1.+.15*sin(7.*a-.41*i)),Vector2(j*3./n,i*.56),c)
			if i and j:branches.face(idx-n-2,idx-1,idx,idx-n-1)
func chene(p,t,grand):
	var y=Vector3.UP*t
	var a=Vector3.RIGHT*t
	rameau([p-y*.48,p+y*.41,p+y*1.35-a*.21,p+y*2.7+a*.12,p+y*3.86-a*.05,p+y*5.57],[1.08*t,.78*t,.52*t,.43*t,.34*t,.17*t],20 if grand else 7)
	if grand:
		for i in 12:
			var d=radial(i*.524)*t
			var q=p+d*r(1.7,2.7)
			q.y=hauteur(q.x,-q.z)
			rameau([p+y*1.25,p+d*.73+y*.35,p.lerp(q,.64)+.25*d.cross(y)+y*.13,q-y*.08],[.34*t,.4*t,.22*t,.04*t],8)
	for i in (15 if grand else 8):
		var angle=i*2.4
		var d=radial(angle)*t
		var h=r(3.9,5.25)+i*.145
		var q=p+d*r(2.15,3.55)+y*h
		var b=p+y*r(2.25,3.35)
		var m=b.lerp(q,.54)-y*.39
		rameau([b,m,q-d*.17-y*.57,q+y*.37],[t*.25,t*.19,t*.13,.035*t],8 if grand else 4)
		for j in (9 if grand else 4):
			var k=q+radial(j*2.4)*r(.0,1.55)*t+y*r(-.64,.42)
			var col=Color(.97,1.,.92)*r(.72,1.05)
			touffe(couronne,k-y*1.14,t*r(3.,4.7),t*r(1.6,2.4),r(-1.5,1.5),col,t*r(-1.5,1.5))
	for j in 9:
		touffe(couronne,p+y*5.6+radial(j)*t,4.45*t,2.38*t,j,Color.WHITE,t)
func jardin():
	arbres=[Vector3(3.9,76.,1.22),Vector3(4.1,10.,1.22),Vector3(-11,34,1.1),Vector3(-.2,46.,.98),Vector3(-10.,63.,.79)]
	for i in 54:
		var s=r(-23,123)
		var x=r(9.,44.) if i%3 else r(-57.,-19.)
		if absf(s-eau(x))>10:arbres.append(Vector3(x,s,r(.66,1.27)))
	for t in arbres:
		if absf(t.x)<21 and t.y>-15 and t.y<105:
			var tronc=branches
			var cime=couronne
			branches=Lot.new()
			couronne=Lot.new()
			var base=pos(t.x,t.y)
			chene(base,t.z,absf(t.x)<12.)
			branches.installer(self,bois)
			get_child(-1).set_meta("arbre",Vector4(base.x,base.y,base.z,t.z))
			couronne.installer(self,feuilles)
			get_child(-1).set_meta("arbre",Vector4(base.x,base.y,base.z,t.z))
			branches=tronc
			couronne=cime
		else:chene(pos(t.x,t.y),t.z,false)
	for i in 1300:
		var x=r(-84,175)
		var s=r(-140,237)
		if (x<37 and s>-19 and s<107) or absf(s-eau(x))<6.:continue
		var p=pos(x,s)
		var t=r(5,14)
		touffe(couronne,p-Vector3.UP*1.5,t*1.66,t*.92,r(-.5,.5),Color(.55,.78,.73))
		touffe(couronne,p-Vector3.UP*1.5,t*1.48,t*.86,1.57,Color(.64,.82,.8))
	branches.installer(self,bois)
	couronne.installer(self,feuilles)
	for j in 7:
		var buissons=Lot.new()
		var pres=Lot.new()
		for i in 86:
			var s=r(-6,82)
			var x=axe(s)+[-1.,1.][i%2]*r(2.6,19.)
			touffe(buissons,pos(x,s)-Vector3.UP*.30,r(1.2,2.4),r(.84,1.4),r(-.6,.6),Color(.77,.94,.87),.66)
			touffe(buissons,pos(x,s)-Vector3.UP*.25,1.8,1.1,1.1,Color(.62,.81,.81),-.45)
		for i in 140:
			var s=r(j*12.,(j+1)*12.)
			var x=axe(s)+[-1.,1.][i%2]*(2.+pow(r(0.,1.),1.8)*7.)
			for k in 4:
				var a=x+r(-.37,.37)
				var b=s+r(-.48,.48)
				var p=pos(a,b)-Vector3.UP*.046
				var t=r(.18,.57)
				for ang in [0.,1.57]:
					touffe(pres,p,t*1.18,t,ang+r(-.52,.52),Color.WHITE*r(.84,1.04),t*.22)
		pres.installer(self,fleurs)
		get_child(-1).visibility_range_end=34.
		buissons.installer(self,feuilles)
	pierres.installer(self,roc)
var bouton=Button.new()
var peinture=false
var proches_camera=[]
func _ready():
	if OS.has_feature("web"):
		get_viewport().size_changed.connect(resolution)
		resolution()
	rng.seed=21090
	add_child(cam)
	cam.far=350
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var ciel=ProceduralSkyMaterial.new()
	ciel.sky_top_color=Color("599bd5")
	ciel.sky_horizon_color=Color("ffecca")
	ciel.ground_horizon_color=ciel.sky_horizon_color
	env.sky.sky_material=ciel
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=12
	env.fog_depth_end=205
	env.fog_depth_curve=1.27
	env.fog_light_color=Color("cbe5e6")
	env.fog_density=.93
	cam.environment=env
	var soleil=DirectionalLight3D.new()
	add_child(soleil)
	soleil.look_at(Vector3(1,-1.45,.38))
	add_child(corps3d)
	charger()
	add_child(amie)
	amie.charger(corps)
	amie.mat.next_pass=null
	corps.set_shader_parameter("cheveux_mats",true)
	suite.decalage=.32
	var paysage=load("res://paysage.scn").instantiate()
	add_child(paysage)
	for partie in paysage.get_children():
		if partie.has_meta("arbre"):proches_camera.append(partie)
	arbres.assign(paysage.get_meta("arbres"))
	sol=paysage.get_node("Terrain").material_override
	bois=paysage.get_node("Bois").material_override
	var ui=CanvasLayer.new()
	add_child(ui)
	ui.add_child(cmd)
	cmd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for enfant in cmd.get_children():enfant.hide()
	cmd.yaw=0.
	ui.add_child(bouton)
	bouton.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bouton.offset_left=-164
	bouton.offset_right=-14
	bouton.offset_top=14
	bouton.offset_bottom=56
	bouton.mouse_filter=Control.MOUSE_FILTER_IGNORE
	placer(0.)
	vue(false)
func placer(s):
	amie.position=pos(axe(s)-.46,s)
	corps3d.position=pos(axe(s)+.51,s)
	for a in [amie,corps3d]:a.rotation.y=PI
func vue(haut):
	peinture=haut
	bouton.text="Vue héros" if haut else "Vue peinture"
	cmd.pitch=.49 if haut else .155
	cam.fov=39. if haut else 55.
	cadrer()
func cadrer():
	var p=amie.position
	for m in [sol,bois]:
		m.set_shader_parameter("fille",Vector2(p.x,p.z))
		m.set_shader_parameter("garcon",Vector2(corps3d.position.x,corps3d.position.z))
	cam.rotation=Vector3(-cmd.pitch,cmd.yaw,0)
	var cible=p+Vector3.UP*(1.15 if not peinture else 1.65)
	cam.position=cible+cam.basis.z*(14. if peinture else 4.65)
	cam.position.y=maxf(cam.position.y,hauteur(cam.position.x,-cam.position.z)+.6)
	# Masquer ensemble le tronc et sa couronne si le chêne coupe la visée.
	for partie in proches_camera:
		var t=partie.get_meta("arbre")
		var pied=Vector3(t.x,t.y,t.z)
		var q=Geometry3D.get_closest_point_to_segment(pied+Vector3.UP*t.w*4.8,cam.position,p+Vector3.UP)
		var rayon=t.w*lerpf(1.05,4.2,smoothstep(1.9,3.8,(q.y-pied.y)/t.w))
		partie.visible=Vector2(q.x-t.x,q.z-t.z).length()>rayon
func borne(p,avant):
	var s=clampf(-p.z,0.,PONT)
	var x=clampf(p.x,-87.,46.)
	for t in arbres:
		var delta=Vector2(x-t.x,s-t.y)
		if delta.length()<t.z*.87+.28:
			var q=Vector2(t.x,t.y)+delta.normalized()*(t.z*.87+.28)
			x=q.x
			s=q.y
	if -avant.z>82.9 and s>82.9:x=clampf(x,-1.53,1.53)
	if absf(x)>1.53:s=minf(s,eau(x)-7.4)
	return Vector3(x,tablier(s) if s>=83. and absf(x)<=1.53 else hauteur(x,s),-s)
func avance(dt,d,court):
	var p=amie.position
	var dest=borne(p+d*dt*(COURSE if court else vitesse),p)
	var b=corps3d.position
	var droite=Vector3(-d.z,0,d.x)
	var ecart=1.03 if (b-p).dot(droite)>=0 else -1.03
	var but=dest+droite*ecart-d*.6
	if -dest.z>76:but=Vector3(.65 if dest.x<0 else -.65, dest.y,dest.z+.72)
	if d.is_zero_approx():but=b
	but.y=b.y
	var q=b.move_toward(but,dt*minf(6.4,vitesse+2.))
	var diff=Vector3(q.x-dest.x,0,q.z-dest.z)
	if diff.length()<.79:q=dest+diff.normalized()*.79
	q=borne(q,b)
	pas.avancer(amie,amie.mat,dest,dt,court,1.)
	suite.avancer(corps3d,corps,q,dt,court,1.)
	cmd.suivre(dt,dest-p)
	cadrer()
var demande=0.
var v0=0.
var temps=0.
var direction=Vector3.ZERO
func _process(dt):
	dt=minf(dt,.1)
	var d=cmd.dir
	var force=d.length()
	sprint=force>=(.70 if sprint else .85)
	var but=COURSE if sprint else 2.2*minf(force/.8,1.)
	if force<=.12:but=0.
	else:direction=Vector3(d.x,0,d.y).normalized().rotated(Vector3.UP,cmd.yaw)
	if not is_equal_approx(but,demande):
		demande=but
		v0=vitesse
		temps=0.
	temps=minf(temps+dt,.2)
	vitesse=lerpf(v0,demande,temps/.2)
	avance(dt,direction*vitesse/COURSE if sprint else direction,sprint)

func herbage():
	var herbe=mat("brins",{})
	for j in 8:
		var lot=Lot.new()
		for i in 560:
			var s=r(0.,10.4)+j*10.4
			var x=axe(s)+[-1.,1.][i%2]*(1.85+pow(r(0.,1.),1.8)*4.9)
			var p=pos(x,s)-Vector3.UP*.028
			var k=r(.61,1.)
			for b in 8:
				var a=radial(r(0.,TAU))
				var bas=p+a*r(0.,.16)
				var cote=a.cross(Vector3.UP)*r(.013,.032)
				var bout=bas+a*r(.06,.18)+Vector3.UP*r(.085,.245)
				var idx=lot.pts.size()
				lot.point(bas-cote,Vector2.ZERO,Color(.18,.29,.085)*k)
				lot.point(bas+cote,Vector2.ZERO,Color(.41,.5,.089)*k)
				lot.point(bout,Vector2.ZERO,Color(.88,.9,.28)*k)
				lot.indices.append_array(PackedInt32Array([idx,idx+1,idx+2]))
		lot.installer(self,herbe)
		get_child(-1).visibility_range_end=22.

func resolution():
	# Plafonne la surface de rendu 3D Retina, l’interface reste nette.
	var vue3d=get_viewport()
	var pixels=vue3d.get_visible_rect().size
	vue3d.scaling_3d_scale=clampf(sqrt(1100000./maxf(1.,pixels.x*pixels.y)),.45,1.)

func _input(e):
	if e is InputEventScreenTouch and e.pressed and bouton.get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		vue(not peinture)
