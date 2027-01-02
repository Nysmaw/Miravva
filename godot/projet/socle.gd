extends Node3D
const Dessin = preload("res://shaders/dessin.gd")
# Socle commun à toutes les scènes : héros, caméra, commandes, ciel, mer, lumière.
# Le héros marche sur tout ce qui a un StaticBody3D ; tombé à l'eau, il revient au dernier sol sûr.
const A := "res://assets/"
var corps: ShaderMaterial
# Longueurs d’appui mesurées sur les semelles à l’échelle du modèle (1,55 m).
const PAS := 490. * 1.55 / 912.
const FOULEE := 3.36
const APPUI := 6. / 30. + 1. - .904
var vitesse_depart := 0.
var demande := 0.
var temps := 0.
var vitesse := 0.
var sprint := false
var transition := 0.
var course := 0.
var inclinaison := 0.
var phase_avant := APPUI

var phase := APPUI
var elan := 0.0
var tourne := 0.6
var cible := Vector3.ZERO
var lent := 0.0
var rapide := 0.0
var attente := 0.0
var vue_ville: Viewport
var msaa_avant: Viewport.MSAA
var recul := 9.5
const Appuis = preload("res://appuis_course.gd")
var traces := Appuis.new()
var dynamique := preload("res://camera_course.gd").new()
var allure_camera := 0.
var champ_initial := 0.
var flanc := PhysicsRayQueryParameters3D.new()
var passage:Node
var bras := 1.0   # part du recul réellement utilisée, réduite devant un mur
var bulle := PhysicsShapeQueryParameters3D.new()
var effacees := {}
var boule := PhysicsShapeQueryParameters3D.new()
@onready var cam: Camera3D = $Camera
@export var depart := Vector3.ZERO
var sur := Vector3.ZERO
var pas := Vector3.ZERO
var corps3d := Node3D.new()
var vise := Vector3.ZERO
@onready var heros: CharacterBody3D = $Heros
@onready var cmd: Control = $Ecran/Commandes

func _ready() -> void:
	if not OS.has_environment("OMBRES_TMP") and get_parent().has_node("Place") and get_parent().has_node("QuartierDuPhare"):
		preload("res://ville/ombres.gd").new().installer.call_deferred(self)
		add_child(preload("res://ville/lumiere.gd").new())
	add_to_group("socle")
	traces.installer(self)
	champ_initial = cam.fov
	flanc.collision_mask = 2 | 4
	get_viewport().scaling_3d_scale = .8
	if get_parent().has_node("Place"):
		cmd.activer_zoom(cam)
		vue_ville = get_viewport()
		msaa_avant = vue_ville.msaa_3d
		vue_ville.msaa_3d = Viewport.MSAA_4X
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
	heros.add_child(corps3d)
	heros.position = depart
	boule.shape = SphereShape3D.new()
	boule.shape.radius = .18
	boule.collision_mask = 2
	bulle.shape = SphereShape3D.new()
	bulle.shape.radius = .45
	bulle.collision_mask = 2
	sur = depart
	pas = depart

func _physics_process(dt: float) -> void:
	var d: Vector2 = cmd.dir if cmd.visible else Vector2.ZERO
	var force := d.length()
	var seuil := .70 if sprint else .85
	sprint = force >= seuil or is_equal_approx(force, seuil)
	var cible_vitesse := 5.3 if sprint else 2.2 * minf(force / .8, 1.)
	if force <= .12:
		cible_vitesse = 0.
	else:
		vise = Vector3(d.x, 0, d.y).normalized().rotated(Vector3.UP, cmd.yaw)
	var duree := .2
	if not is_equal_approx(cible_vitesse, demande):
		demande = cible_vitesse
		vitesse_depart = vitesse
		temps = 0.
	temps = minf(temps + dt, duree)
	vitesse = lerpf(vitesse_depart, demande, temps / duree)
	if not cmd.visible:
		vitesse = 0.
		vitesse_depart = 0.
	var origine := heros.position
	var chute := 0. if heros.is_on_floor() else heros.velocity.y - 14. * dt
	var allure:float = vitesse * cmd.multiplicateur() if sprint else vitesse
	heros.velocity = vise * allure + Vector3.UP * chute
	heros.move_and_slide()
	cmd.suivre(dt, heros.position - origine)
	allure_camera = (heros.position - origine).slide(Vector3.UP).length() / dt if sprint else 0.
	var distance := origine.distance_to(heros.position) if heros.is_on_floor() else 0.
	var precedent := course
	transition = move_toward(transition, 1. if sprint and distance > .0001 else 0., dt / duree)
	course = smoothstep(0., 1., transition)
	elan = move_toward(elan, 1. if distance > .0001 else 0., dt / duree)
	if demande == 0.:
		elan = minf(elan, 1. - temps / duree)
	phase_avant = phase
	if distance > .0001:
		# Comme advance() du jeu web, conserver l’ancrage du pied pendant le fondu.
		var longueur := lerpf(PAS, FOULEE, (course + precedent) * .5)
		var ecart := fposmod(phase + .5 * distance / longueur - APPUI + .25, .5) - .25
		var biais := (course - precedent) * (FOULEE - PAS) * ecart * elan
		phase += maxf(0., distance - biais) / longueur
	elif elan == 0.:
		phase = APPUI
		phase_avant = APPUI
	if heros.is_on_floor() and heros.position.y > -.5:
		if heros.position.distance_to(pas) > .8:
			sur = pas
			pas = heros.position
	elif heros.position.y < -1.6:
		heros.position = sur + Vector3(0, .1, 0)
		heros.velocity = Vector3.ZERO
		heros.reset_physics_interpolation()

func _process(dt: float) -> void:
	dt = minf(dt, .06)
	var angle := angle_difference(tourne, atan2(vise.x, vise.z)) if vitesse > 0. else 0.
	var virage := angle  # Le corps prend le cap du déplacement dès cette image.
	tourne += virage
	var penche := clampf(virage / maxf(.001, dt * 12.), -1., 1.) * (.046 + .092 * course)
	inclinaison = lerpf(inclinaison, penche * elan, 1. - exp(-dt * 23.))
	var cycle := lerpf(phase_avant, phase, Engine.get_physics_interpolation_fraction())
	# actor.js : même pied à +0,904. Les poses 3 à 9 sont en contact.
	# Lire ce segment plus vite pour parcourir 3,36 m sans étirer le modèle.
	var appui := fposmod(cycle - APPUI + .25, .5) - .25
	var pente := FOULEE / (1560. * 1.55 / 912.)
	var correction := (pente - 1.) * clampf(appui, -.10, .10)
	correction *= 1. - smoothstep(.10, .25, absf(appui))
	Dessin.regler(corps,"phase_course", fposmod(cycle + .904 + correction, 1.))
	Dessin.regler(corps,"course", course)
	Dessin.regler(corps,"inclinaison", inclinaison)
	corps3d.rotation.y = tourne
	var ou := heros.get_global_transform_interpolated().origin
	var talon := cycle + course * (.904 + correction - 1.10)
	traces.suivre(talon, ou, tourne, sprint and course > .5 and heros.is_on_floor() and cmd.visible, _sol_appui)
	Dessin.regler(corps,"pose", fposmod(cycle, 1.))
	Dessin.regler(corps,"marche", elan)
	RenderingServer.global_shader_parameter_set("heros", ou)
	if vue_ville and passage and passage.is_inside_tree() and cam.is_current() and cmd.visible:
		for m in effacees:
			if is_instance_valid(m):_montre(m,true)
		effacees.clear()
		var manuel: bool = cmd._vue >= 0 or cmd._repos > 0.
		var libre := 1.
		if not manuel and (allure_camera > 2.4 or dynamique.suivi > 0.):
			libre = _espace_course(ou)
		dynamique.avancer(dt, allure_camera, libre, manuel)
		cam.fov = champ_initial + dynamique.champ()
		cible = ou + Vector3.UP * (1.28 - dynamique.baisse())
		# La sonde de quartier et la limite du bassin s'appliquent au bras complet.
		var zoom := minf(9.5, cmd.zoom_ville + dynamique.recul())
		var vue=passage.cadre_quartier(ou,cible,cible,dt,zoom)
		cam.near=.075
		cam.position=vue[0]
		cam.look_at(vue[1],Vector3.UP)
	else:
		if dynamique.suivi > 0.:
			dynamique.avancer(dt, 0., 1., false)
			cam.fov = champ_initial + dynamique.champ()
		_camera_classique(ou,dt)
	$Ciel.position = cam.position
	var ips := Engine.get_frames_per_second()
	cmd.fps.text = "%d images/s" % ips
	if vue_ville:
		_ajuste_finesse(ips, dt)

# Le volume physique du bassin s’arrête sous les jets. Intercepter aussi
# le bras de caméra en plan, sans le recul minimum réservé aux murs.
static func _limite_bassin(depart: Vector3, recul_camera: Vector3) -> float:
	var p := Vector2(depart.x, depart.z)
	var v := Vector2(recul_camera.x, recul_camera.z)
	var longueur := v.length()
	if longueur < .001 or p.dot(v) >= 0.0:
		return 1.0
	var axe := v / longueur
	var lateral := absf(p.cross(axe))
	const RAYON := 2.62 # margelle de 2,52 m et marge pour le plan proche
	if lateral >= RAYON:
		return 1.0
	var entree := -p.dot(axe) - sqrt(RAYON * RAYON - lateral * lateral)
	return clampf(entree / longueur, 0.0, 1.0)

func _exit_tree() -> void:
	if is_instance_valid(vue_ville):
		vue_ville.msaa_3d = msaa_avant

func _ajuste_finesse(ips: float, dt: float) -> void:
	# La mesure vaut zéro avant le premier échantillon de Godot.
	if ips <= 0.0:
		return
	attente = maxf(0.0, attente - dt)
	lent = lent + dt if ips < 40.0 else 0.0
	rapide = rapide + dt if ips > 55.0 else 0.0
	var finesse := vue_ville.scaling_3d_scale
	if lent >= 2.0 and finesse > .701:
		vue_ville.scaling_3d_scale = maxf(.70, finesse - .05)
		lent = 0.0
		attente = 20.0
	elif rapide >= 5.0 and attente <= 0.0 and finesse < .899:
		vue_ville.scaling_3d_scale = minf(.90, finesse + .05)
		rapide = 0.0

# Trop près d'un mur pour reculer : la maison où se trouve la caméra devient invisible, son ombre reste.
func _efface() -> void:
	bulle.transform.origin = cam.position
	var ici := {}
	for t in get_world_3d().direct_space_state.intersect_shape(bulle, 4):
		var m: Node = t.collider.get_parent()
		if m.has_node("Proche") or m.has_node("Facade") or m.has_node("DeLoin"): ici[m] = true
	for m in ici: if not effacees.has(m): _montre(m, false)
	for m in effacees: if not ici.has(m) and is_instance_valid(m): _montre(m, true)
	effacees = ici

func _montre(m: Node, oui: bool) -> void:
	for g in m.get_children():
		if g is GeometryInstance3D and g.name != "Ombre" and g.name != "Portee": g.visible = oui

func _camera_classique(ou:Vector3,dt:float):
	var c := ou + Vector3(0, 1.9, 0)
	cible = c if cible == Vector3.ZERO else cible.lerp(c, 1 - exp(-dt * 7))
	# Dans un virage serré, le lissage peut couper la margelle.
	if vue_ville and Vector2(cible.x, cible.z).length_squared() < 2.67 * 2.67:
		cible = c
	var debout := get_viewport().get_visible_rect().size.aspect() < 1
	var loin := Vector3(0, sin(cmd.pitch), cos(cmd.pitch)).rotated(Vector3.UP, cmd.yaw) * recul * (1.2 if debout else 1.0)
	# La caméra s'arrête devant les murs : vite pour s'approcher, doucement pour reculer.
	boule.transform.origin = cible
	boule.motion = loin
	var limite := maxf(.0, get_world_3d().direct_space_state.cast_motion(boule)[0] - .03)
	var part := maxf(.32, limite)
	bras = lerpf(bras, part, 1 - exp(-dt * (22. if part < bras else 3.5)))
	if vue_ville:
		# Dans les rues mitoyennes, ne jamais laisser le lissage traverser la façade.
		if limite < bras:
			for maison in get_tree().get_nodes_in_group("maisons_rues"):
				if maison.global_position.distance_squared_to(cible)<256.:
					bras = limite
					break
		bras = minf(bras, _limite_bassin(cible, loin))
	cam.position = cible + loin * bras
	# Près de l’eau, compenser le manque de recul en hauteur.
	if vue_ville and bras < .32:
		cam.position.y += 2.7 * (1.0 - smoothstep(.0, .32, bras))
	var regard=cible+Vector3(0,.5-1.6*(1.-bras),0)
	if passage:
		var plan=passage.cadre(ou,cam.position,regard,dt)
		cam.position=plan[0]
		regard=plan[1]
	_efface()
	var haut := Vector3.UP if bras > .001 else Vector3.FORWARD.rotated(Vector3.UP, cmd.yaw)
	cam.look_at(regard, haut)

func _espace_course(ou: Vector3) -> float:
	if passage.actif >= 0:
		return 0.
	var libre := smoothstep(.40, .90, passage.distance / cmd.zoom_ville) if passage.distance > 0. else 1.
	# Mesurer la largeur à hauteur de poitrine, sans modifier la sonde de collision.
	var droite := Vector3.RIGHT.rotated(Vector3.UP, cmd.yaw)
	flanc.from = ou + Vector3.UP * 1.2
	for sens in [-1., 1.]:
		flanc.to = flanc.from + droite * sens * 3.2
		var mur := get_world_3d().direct_space_state.intersect_ray(flanc)
		if not mur.is_empty():
			libre = minf(libre, lerpf(.20, 1., smoothstep(1.05, 3.2, flanc.from.distance_to(mur.position))))
	return libre

func _sol_appui(p: Vector3) -> Vector2:
	var sonde := PhysicsRayQueryParameters3D.create(p + Vector3.UP * .32, p - Vector3.UP * .45, heros.collision_mask, [heros.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(sonde)
	if hit.is_empty(): return Vector2(Appuis.Sol.AUCUN, 0.)
	return Vector2(Appuis.Sol.PAVE, hit.position.y)
