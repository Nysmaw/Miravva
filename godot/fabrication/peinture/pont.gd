extends Node3D
const A := "res://assets/"
const COURSE := 5.3
const ACCELERATION := .2
const DUREE := 15.
# Départ et freinage inclus dans les quinze secondes à pleine commande.
const LONGUEUR := COURSE*(DUREE-ACCELERATION)
const DEPART := Vector3(-.49,0,0)
const FORMATION := Vector3(.98,0,1.05)
var corps: ShaderMaterial
var corps3d := Node3D.new()
var fille := preload("res://histoire/binome.gd").new()
var cmd := preload("res://commandes.gd").new()
var peinture := ShaderMaterial.new()
var cam := Camera3D.new()
var vitesse := 0.
var sprint := false
var distance := 0.
var demande := 0.
var initiale := 0.
var temps := 0.

var angle := 0.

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
	func avancer(acteur:Node3D, mat:ShaderMaterial, cible:Vector3, dt:float, court:bool):
		var trajet := cible - acteur.position
		var distance := trajet.length()
		var avant := smoothstep(0.,1.,transition)
		transition = move_toward(transition, 1. if court and distance > .00001 else 0., dt/.2)
		var course := smoothstep(0.,1.,transition)
		elan = move_toward(elan, 1. if distance > .00001 else 0., dt/.16)
		if distance > .00001:
			acteur.rotation.y = lerp_angle(acteur.rotation.y,atan2(trajet.x,trajet.z),1.-exp(-dt*23.))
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
	add_child(cam)
	var soleil := DirectionalLight3D.new()
	add_child(soleil)
	soleil.light_color = Color("ffe6be")
	soleil.look_at(Vector3(1,-1.45,.38))
	add_child(corps3d)
	charger()
	add_child(fille)
	fille.charger(corps)
	fille.mat.next_pass = null
	for acteur in [corps3d,fille]:
		var mat:ShaderMaterial = corps if acteur == corps3d else fille.mat
		mat.set_shader_parameter("cheveux_mats",true)
	var panneau := CanvasLayer.new()
	add_child(panneau)
	panneau.add_child(cmd)
	cmd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for enfant in cmd.get_children():
		enfant.hide()

	cmd.libre(true)
	fille.position = DEPART
	corps3d.position = DEPART+FORMATION
	fille.rotation.y = PI
	corps3d.rotation.y = PI
	suite.decalage = .32
	cmd.yaw = 0.
	cmd.pitch = .18
	cam.fov = 49.
	var fond := MeshInstance3D.new()
	var ecran := QuadMesh.new()
	ecran.size = Vector2(2.,2.)
	fond.mesh = ecran
	fond.extra_cull_margin = 160.
	fond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	peinture.shader = preload("res://shaders/tour.gdshader")
	for nom in ["cylindre","sol"]:
		var img := Image.new()
		img.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://"+nom+".bin"))
		img.generate_mipmaps()
		peinture.set_shader_parameter(nom,ImageTexture.create_from_image(img))
	fond.material_override = peinture
	cam.add_child(fond)
	suivre(0.)

func suivre(_dt:float):
	angle = cmd.yaw
	var centre := (fille.position+corps3d.position)*.5
	var inclinaison:float = cmd.pitch-.06
	cam.rotation = Vector3(-inclinaison,angle,0)
	cam.position = centre+Vector3.UP*1.95+cam.basis.z*6.7
	peinture.set_shader_parameter("pieds",Vector4(fille.position.x,fille.position.z,corps3d.position.x,corps3d.position.z))

func _process(dt:float):
	avancer(dt)

func avancer(dt:float):
	# Le pouce gauche règle uniquement l'allure. Seule la caméra utilise yaw.
	var force := clampf(-cmd.dir.y,0.,1.)
	sprint = force >= (.70 if sprint else .85)
	var cible := COURSE if sprint else 2.2*minf(force/.8,1.)
	if force <= .12: cible = 0.
	if not is_equal_approx(cible,demande):
		initiale = vitesse
		demande = cible
		temps = 0.
	var rampe := minf(dt,ACCELERATION-temps)
	temps += rampe
	var avant := vitesse
	vitesse = lerpf(initiale,demande,temps/ACCELERATION)
	var avance := (avant+vitesse)*.5*rampe + vitesse*(dt-rampe)
	# Freinage progressif sur les 53 derniers centimètres.
	var restant := LONGUEUR-distance
	var frein := COURSE/ACCELERATION
	var limite := sqrt(maxf(0.,2.*frein*restant))
	if vitesse > 0. and restant-avance < vitesse*vitesse/(2.*frein):
		var entree := maxf(0.,(restant-vitesse*vitesse/(2.*frein))/vitesse)
		var sortie := maxf(0.,minf(limite,vitesse)-frein*(dt-entree))
		avance = restant-sortie*sortie/(2.*frein)
		sprint = false
	distance = clampf(distance+avance,0.,LONGUEUR)
	var p := DEPART+Vector3.FORWARD*distance
	pas.avancer(fille,fille.mat,p,dt,sprint)
	suite.avancer(corps3d,corps,p+FORMATION,dt,sprint)
	suivre(dt)
