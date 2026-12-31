extends Node3D
const Dessin = preload("res://shaders/dessin.gd")
const A := "res://assets/"
const TABLEAUX := ["1-pont","2-campagne","3-carriere"]
const Retour := preload("res://histoire/retour_carriere.gd")
var images: Array[Texture2D] = []
var plans: Dictionary
var numero := 0
var focale: float
var fuite: float
var hauteur: float
var debut_z: float
var fin_z: float
var bords: Array
var transition_en_cours := false
var film: CanvasLayer
var boite := VBoxContainer.new()
const ECART := .76
var corps: ShaderMaterial
var corps3d := Node3D.new()
var amie := preload("res://histoire/binome.gd").new()
var cmd := preload("res://commandes.gd").new()
var cam := Camera3D.new()
var pont := TextureRect.new()
var noir := ColorRect.new()
var bouton := Button.new()
var vitesse := 0.
var sprint := false
var direction := Vector2.UP
var fini := false
var largeur := 1672.

# Longueurs d'appui et correction de phase du socle. Le trajet réellement
# parcouru par chaque modèle pilote les deux passes, trait compris.
class Pas:
	const PAS := 490. * 1.55 / 912.
	const FOULEE := 3.36
	const APPUI := 6. / 30. + 1. - .904
	var decalage := 0.
	var phase := APPUI
	var elan := 0.
	var transition := 0.
	func avancer(acteur:Node3D, mat:ShaderMaterial, cible:Vector3, dt:float, court:bool):
		var trajet := cible - acteur.position
		var distance := trajet.length()
		var avant := smoothstep(0.,1.,transition)
		transition = move_toward(transition, 1. if court and distance > .00001 else 0., dt/.2)
		var course := smoothstep(0.,1.,transition)
		elan = move_toward(elan, 1. if distance > .00001 else 0., dt/.16)
		if distance > .00001:
			acteur.rotation.y = atan2(trajet.x,trajet.z)
			var longueur := lerpf(PAS,FOULEE,(avant+course)*.5)
			var ecart := fposmod(phase+.5*distance/longueur-APPUI+.25,.5)-.25
			phase += maxf(0.,distance-(course-avant)*(FOULEE-PAS)*ecart*elan)/longueur
		elif elan == 0.:
			phase = APPUI
		var appui := fposmod(phase-APPUI+.25,.5)-.25
		var correction := (FOULEE/(1560.*1.55/912.)-1.)*clampf(appui,-.10,.10)
		correction *= 1.-smoothstep(.10,.25,absf(appui))
		Dessin.regler(mat,"phase_course",fposmod(phase+decalage+.904+correction,1.))
		Dessin.regler(mat,"course",course)
		Dessin.regler(mat,"pose",fposmod(phase+decalage,1.))
		Dessin.regler(mat,"marche",elan)
		acteur.position = cible

var pas := Pas.new()
var suite := Pas.new()

func charger():
	corps = ShaderMaterial.new()
	corps.shader = load("res://shaders/heros.gdshader")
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
	Dessin.tracer(corps)
	i.material_override = corps
	i.custom_aabb = AABB(Vector3(-1, -.2, -1), Vector3(2, 2.2, 2))
	corps3d.add_child(i)

func _ready():
	var fond := CanvasLayer.new()
	fond.layer = -2
	add_child(fond)
	fond.add_child(pont)
	plans = JSON.parse_string(FileAccess.get_file_as_string("res://chemins.json"))
	for nom in TABLEAUX:
		var image := Image.new()
		var err := image.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://"+nom+".bin"))
		if err != OK:
			push_error("Image illisible "+nom)
			return
		image.generate_mipmaps()
		images.append(ImageTexture.create_from_image(image))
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
	for acteur in [corps3d,amie]:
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
			ALPHA=.39*(1.-smoothstep(.21,1.,r))+.42*(1.-smoothstep(.12,1.,d));
		}"""
		ombre.material_override = m
		add_child(ombre)
		acteur.set_meta("ombre",ombre)
	var panneau := CanvasLayer.new()
	add_child(panneau)
	panneau.add_child(cmd)
	cmd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for enfant in cmd.get_children():
		enfant.hide()
	panneau.add_child(noir)
	noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	noir.color = Color.BLACK
	noir.add_child(boite)
	boite.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	boite.grow_horizontal = Control.GROW_DIRECTION_BOTH
	boite.grow_vertical = Control.GROW_DIRECTION_BOTH
	boite.add_theme_constant_override("separation",24)
	var titre := Label.new()
	titre.text = "Fin de l’essai"
	titre.add_theme_font_size_override("font_size",30)
	boite.add_child(titre)
	bouton.text = "Recommencer"
	bouton.custom_minimum_size = Vector2(185,54)
	boite.add_child(bouton)
	bouton.pressed.connect(depart)
	get_viewport().size_changed.connect(cadrer)
	depart()

func depart():
	show()
	pont.show()
	fini = false
	transition_en_cours = false
	noir.hide()
	boite.hide()
	cmd.libre(true)
	vitesse = 0.
	sprint = false
	direction = Vector2.UP
	pas = Pas.new()
	suite = Pas.new()
	suite.decalage = .5
	tableau(0)
	avancer(0.)

func tableau(index:int):
	numero = index
	var plan:Dictionary = plans[TABLEAUX[index]]
	focale = plan.focale
	fuite = plan.fuite
	bords = plan.bords
	# La projection d'un modèle de 1,30 m vaut 320 px à la ligne 880.
	hauteur = 1.30*(880.-fuite)/320.
	debut_z = -focale*hauteur/(plan.depart-fuite)
	fin_z = -focale*hauteur/(plan.sortie-fuite)
	cam.position.y = hauteur
	pont.texture = images[index]
	corps3d.position = Vector3(-ECART/2,0,debut_z)
	amie.position = Vector3(ECART/2,0,debut_z)
	for acteur in [corps3d,amie]:
		acteur.rotation.y = PI
		acteur.get_meta("ombre").position = acteur.position+Vector3(.36,0,0)
	cadrer()

func _input(e):
	if fini and noir.modulate.a >= 1. and e is InputEventScreenTouch and not e.pressed and bouton.get_global_rect().has_point(e.position):
		depart()

func cadrer():
	if bords.is_empty(): return
	var ecran := get_viewport().get_visible_rect().size
	var k := maxf(ecran.x/1672.,ecran.y/941.)
	var cadre := ecran/k
	largeur = cadre.x
	pont.size = Vector2(1672,941)*k
	pont.position = Vector2((ecran.x-pont.size.x)*.5,ecran.y-pont.size.y)
	# Ligne de fuite propre au tableau, même après rotation de l’écran.
	var n := .1
	cam.set_frustum(cadre.y*n/focale,Vector2(0,(fuite-941.+cadre.y*.5)*n/focale),n,50.)
	corps3d.position = placer(corps3d.position)
	amie.position = corps3d.position+Vector3.RIGHT*ECART
	
func ligne(z:float) -> float:
	return fuite-focale*hauteur/z

func placer(p:Vector3):
	# Interpolation entre les deux lignes du repère qui encadrent les pieds.
	var y := ligne(p.z)
	var i := 1
	while i < bords.size()-1 and y < bords[i][0]:
		i += 1
	var a:Array = bords[i-1]
	var b:Array = bords[i]
	var t := clampf(inverse_lerp(a[0],b[0],y),0.,1.)
	var gauche := lerpf(a[1],b[1],t)-836.
	var droite := lerpf(a[2],b[2],t)-836.
	var min_x := maxf(gauche,-largeur*.5)*(-p.z)/focale+.29
	var max_x := minf(droite,largeur*.5)*(-p.z)/focale-.29
	p.x = clampf(p.x,min_x,maxf(min_x,max_x-ECART))
	return p

func avancer(dt:float):
	var force:float = cmd.dir.length()
	sprint = force >= (.70 if sprint else .85)
	var cible := 5.3 if sprint else 2.2*minf(force/.8,1.)
	if force <= .12:
		cible = 0.
	else:
		direction = cmd.dir.normalized()
	vitesse = move_toward(vitesse,cible,dt*26.5)
	var p := corps3d.position+Vector3(direction.x,0,direction.y)*vitesse*dt
	p.z = clampf(p.z,fin_z,debut_z)
	p = placer(p)
	pas.avancer(corps3d,corps,p,dt,sprint)
	# Léger retard longitudinal. La seconde voie évite tout croisement lors des demi-tours.
	var voisin := p+Vector3.RIGHT*ECART
	voisin.z = move_toward(amie.position.z,p.z,maxf(vitesse,1.3)*dt*(.76 if absf(p.z-amie.position.z)<.17 else 1.))
	voisin.z = clampf(voisin.z,p.z-.18,p.z+.18)
	voisin.x = placer(voisin-Vector3.RIGHT*ECART).x+ECART
	suite.avancer(amie,amie.mat,voisin,dt,sprint)
	for acteur in [corps3d,amie]:
		acteur.get_meta("ombre").position = acteur.position+Vector3(.36,0,0)
	if p.z <= fin_z + .00001:
		sortir()

func sortir():
	transition_en_cours = true
	noir.modulate.a = 0.
	noir.show()
	await create_tween().tween_property(noir,"modulate:a",1.,.24).finished
	if numero+1 < TABLEAUX.size():
		# Conserver le toucher, la vitesse et la phase d'appui entre les plans.
		tableau(numero+1)
		transition_en_cours = false
		await create_tween().tween_property(noir,"modulate:a",0.,.24).finished
		noir.hide()
		return
	cmd.libre(false)
	hide()
	pont.hide()
	film = Retour.new()
	add_child(film)
	film.termine.connect(fin)
	film.lire()

func fin():
	film = null
	fini = true
	boite.show()

func _process(dt):
	if not transition_en_cours:
		avancer(minf(dt,.08))
