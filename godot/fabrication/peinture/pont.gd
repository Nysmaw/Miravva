extends Node3D
const A := "res://assets/"
const DIM := Vector2(2576,2500)
const SIN_ANGLE := .55
const METRE := 72.
var origine := Vector2.ZERO
var cadre := Vector2.ZERO
var corps: ShaderMaterial
var corps3d := Node3D.new()
var amie := preload("res://histoire/binome.gd").new()
var cmd := preload("res://commandes.gd").new()
var cam := Camera3D.new()
var pont := TextureRect.new()
var vitesse := 0.
var sprint := false
const AGRANDISSEMENT := 1.5
var depart := 0.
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

func _ready():
	var fond := CanvasLayer.new()
	fond.layer = -2
	add_child(fond)
	fond.add_child(pont)
	var image := Image.new()
	image.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://decor.bin"))
	image.generate_mipmaps()
	pont.texture = ImageTexture.create_from_image(image)
	pont.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pont.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	var monde := WorldEnvironment.new()
	monde.environment = env
	add_child(monde)
	add_child(cam)
	var soleil := DirectionalLight3D.new()
	add_child(soleil)
	soleil.light_color = Color("ffe6be")
	soleil.look_at(Vector3(1,-1.45,.38))
	add_child(corps3d)
	charger()
	add_child(amie)
	amie.charger(corps)
	amie.mat.next_pass = null
	cam.rotation.x = -asin(SIN_ANGLE)
	for acteur in [corps3d,amie]:
		var mat:ShaderMaterial = corps if acteur == corps3d else amie.mat
		mat.set_shader_parameter("decor",pont.texture)
		mat.set_shader_parameter("cheveux_mats",true)
		var ombre := MeshInstance3D.new()
		ombre.mesh = PlaneMesh.new()
		ombre.mesh.size = Vector2(1.95,1.15)
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = """shader_type spatial;
		render_mode unshaded,blend_mix,depth_draw_never;
		void fragment(){
			vec2 p=(UV-.5)*vec2(1.95,1.15)+vec2(.36,0.);
			float r=length(vec2(p.x-.38,p.y-.17*p.x)*vec2(1.62,3.8));
			float d=length(p*vec2(3.2,3.6));
			ALBEDO=vec3(.11,.12,.27);
			ALPHA=(.39*(1.-smoothstep(.21,1.,r))+.42*(1.-smoothstep(.12,1.,d)));
		}"""
		ombre.material_override = m
		add_child(ombre)
		acteur.set_meta("ombre",ombre)
	var panneau := CanvasLayer.new()
	add_child(panneau)
	panneau.add_child(cmd)
	cmd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for enfant in cmd.get_children(): enfant.hide()
	var feuilles := Image.new()
	feuilles.load_png_from_buffer(FileAccess.get_file_as_bytes("res://feuilles.bin"))
	feuilles.generate_mipmaps()
	panneau.add_child(rameau)
	rameau.texture=ImageTexture.create_from_image(feuilles)
	rameau.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rameau.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rameau.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	suite.decalage=.32
	tracer()
	avance=depart
	for a in [amie,corps3d]: a.rotation.y=PI
	placer(0.)
	get_viewport().size_changed.connect(suivre)

var rameau:=TextureRect.new()

var trace:=Curve3D.new()
var avance:=0.
var total:=0.
var points:Array[Vector3]=[]
var longueurs:=PackedFloat32Array()

# x, y et largeur mesurés dans les coordonnées d'origine.
func tracer():
	var cles: Array[Vector3]=[
		Vector3(1236,2500,504),Vector3(1222,2400,500),Vector3(1160,2290,488),
		Vector3(1020,2160,460),Vector3(989,2068,439),Vector3(1066,1981,420),
		Vector3(1300,1878,408),Vector3(1528,1780,399),Vector3(1597,1688,391),
		Vector3(1512,1601,385),Vector3(1270,1490,377),Vector3(1148,1383,365),
		Vector3(1110,1260,350),Vector3(1130,1150,335),Vector3(1230,1045,317),
		Vector3(1460,930,291),Vector3(1586,841,265),Vector3(1608,759,243),
		Vector3(1526,688,218),Vector3(1430,613,193),Vector3(1398,542,179),
		Vector3(1390,498,173),Vector3(1342,445,165)]
	for i in cles.size():
		var tangente:Vector3=(cles[mini(i+1,cles.size()-1)]-cles[maxi(0,i-1)])/6.
		trace.add_point(cles[i],-tangente,tangente)
	trace.bake_interval=.75
	var longueur:=0.
	var dernier:=cles[0]
	for p in trace.get_baked_points():
		longueur+=Vector2(p.x-dernier.x,(p.y-dernier.y)/SIN_ANGLE).length()/echelle(p)
		points.append(p)
		longueurs.append(longueur)
		if p.y>=2398: depart=longueur
		if p.y>=506: total=longueur
		dernier=p

func echelle(p:Vector3)->float:
	return p.z*.49/1.36

func repere(m:float)->Vector3:
	var j:=clampi(longueurs.bsearch(m),1,longueurs.size()-1)
	return points[j-1].lerp(points[j],clampf(inverse_lerp(longueurs[j-1],longueurs[j],m),0.,1.))

func monde(p:Vector2)->Vector3:
	return Vector3(p.x,0,p.y/SIN_ANGLE)/METRE

func dessin(p:Vector3)->Vector2:
	return Vector2(p.x,p.z*SIN_ANGLE)*METRE

func placer(dt:float):
	for a in [amie,corps3d]:
		var m:=avance if a==amie else avance-.63
		var p:=repere(m)
		var t:=repere(m+.55)-repere(m-.55)
		var normal:=Vector2(-t.y/SIN_ANGLE,t.x).normalized()
		var pied:=Vector2(p.x,p.y)+normal*Vector2(1.,SIN_ANGLE)*echelle(p)*(-.385 if a==amie else .385)
		var s:=AGRANDISSEMENT*echelle(p)/METRE
		a.scale=Vector3.ONE*s
		if dt==0.: a.position=monde(pied)
		else:
			var cycle:=pas if a==amie else suite
			cycle.avancer(a,amie.mat if a==amie else corps,monde(pied),dt,sprint,s)
	suivre()

func suivre():
	var ecran:=get_viewport().get_visible_rect().size
	var cible:=Vector3.ZERO
	var poids:=0.
	for i in range(-16,17):
		var w:=exp(-.017*i*i)
		cible+=repere(avance+.16*i)*w
		poids+=w
	cible/=poids
	var hauteur:=minf((DIM.x-4.)/ecran.aspect(),cible.z*1.98+608.)
	cadre=Vector2(hauteur*ecran.aspect(),hauteur)
	var arrivee:=smoothstep(total-6.,total,avance)
	var centre:=Vector2(cible.x+88.*arrivee,cible.y)
	origine=(centre-cadre*Vector2(.5,.606)).clamp(Vector2(2.,2.),DIM-cadre-Vector2(2.,2.))
	pont.size=DIM*ecran.y/hauteur
	pont.position=-origine*ecran.y/hauteur
	cam.set_orthogonal(hauteur/METRE,.1,80.)
	cam.position=monde(origine+cadre*.5)+cam.basis.z*40.
	for a in [amie,corps3d]:
		var q:=dessin(a.position)
		var ombre:MeshInstance3D=a.get_meta("ombre")
		ombre.scale=a.scale
		ombre.position=a.position+Vector3(.32*a.scale.x,0.,0.)
		var mat:ShaderMaterial=corps if a==corps3d else amie.mat
		mat.set_shader_parameter("pied",q/DIM)
	# Rameau fixe, limité au coin supérieur gauche même sur un écran large.
	rameau.size=Vector2(260,196)*minf(.113*ecran.x/260.,.15*ecran.y/196.)
	rameau.position=Vector2(-1,-1)

# Le parcours est fixe. Le signe du déplacement du pouce choisit le sens.
func avancer(dt:float):
	var axe:=clampf(-cmd.dir.y,-1.,1.)
	var force:=absf(axe)
	sprint=force>=(.70 if sprint else .85)
	var but:=COURSE if sprint else 2.2*minf(1.,force/.80)
	var restant:=total-avance if axe>0. else avance-depart
	if force<.12: but=0.
	var cible:=signf(axe)*minf(but,sqrt(2.*24.*maxf(0.,restant)))
	vitesse=move_toward(vitesse,cible,26.5*dt)
	avance=clampf(avance+vitesse*dt,depart,total)
	if (avance>=total and vitesse>0.) or (avance<=depart and vitesse<0.):
		vitesse=0.
	placer(dt)

func _process(dt:float):
	var temps:=minf(dt,.15)
	while temps>0.:
		var pas_t:=minf(temps,1./60.)
		avancer(pas_t)
		temps-=pas_t
