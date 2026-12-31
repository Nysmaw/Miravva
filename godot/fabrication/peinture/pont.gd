extends Node3D
const Dessin = preload("res://shaders/dessin.gd")
const A := "res://assets/"
const FOCALE := 620.
const HAUT := 1.30 / .536
const DEBUT := -FOCALE * HAUT / (880. - 278.)
const FIN := -FOCALE * HAUT / (360. - 278.)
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
	var image := Image.new()
	image.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://pont.bin"))
	image.generate_mipmaps()
	pont.texture = ImageTexture.create_from_image(image)
	pont.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	var monde := WorldEnvironment.new()
	monde.environment = env
	add_child(monde)
	cam.position.y = HAUT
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
	var boite := VBoxContainer.new()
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
	fini = false
	noir.hide()
	cmd.libre(true)
	vitesse = 0.
	sprint = false
	pas = Pas.new()
	suite = Pas.new()
	suite.decalage = .5
	corps3d.position = Vector3(-ECART/2,0,DEBUT)
	amie.position = Vector3(ECART/2,0,DEBUT)
	for acteur in [corps3d,amie]:
		acteur.rotation.y = PI
	cadrer()
	avancer(0.)

func _input(e):
	if fini and noir.modulate.a >= 1. and e is InputEventScreenTouch and not e.pressed and bouton.get_global_rect().has_point(e.position):
		depart()

func cadrer():
	var ecran := get_viewport().get_visible_rect().size
	var k := maxf(ecran.x/1672.,ecran.y/941.)
	var cadre := ecran/k
	largeur = cadre.x
	pont.size = Vector2(1672,941)*k
	pont.position = Vector2((ecran.x-pont.size.x)*.5,ecran.y-pont.size.y)
	# Plan du pont à y=0. L'horizon décentré reste à la ligne 278 du dessin.
	var n := .1
	cam.set_frustum(cadre.y*n/FOCALE,Vector2(0,(278.-941.+cadre.y*.5)*n/FOCALE),n,50.)
	corps3d.position = placer(corps3d.position)
	amie.position = corps3d.position+Vector3.RIGHT*ECART
	
func ligne(z:float) -> float:
	return 278.-FOCALE*HAUT/z

func placer(p:Vector3):
	# Bords du repère ramenés de 1536x864 à 1672x941. Marge pour les semelles.
	var y := ligne(p.z)
	var t := (y-330.)/570.
	var gauche := lerpf(791.,390.,t)-836.
	var droite := lerpf(891.,1284.,t)-836.
	var min_x := maxf(gauche,-largeur*.5)*(-p.z)/FOCALE+.29
	var max_x := minf(droite,largeur*.5)*(-p.z)/FOCALE-.29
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
	p.z = clampf(p.z,FIN,DEBUT)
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
	if p.z <= FIN + .00001:
		fini = true
		cmd.libre(false)
		noir.modulate.a = 0.
		noir.show()
		create_tween().tween_property(noir,"modulate:a",1.,.75)

func _process(dt):
	if not fini:
		avancer(minf(dt,.08))
