extends Node3D
# Socle commun à toutes les scènes : héros, caméra, commandes, ciel, mer, lumière.
# Le héros marche sur tout ce qui a un StaticBody3D ; tombé à l'eau, il revient au dernier sol sûr.
const A := "res://assets/"
var corps: ShaderMaterial
var phase := 0.0
var elan := 0.0
var tourne := 0.6
var cible := Vector3.ZERO
var lent := 0.0
var recul := 9.5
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
	add_to_group("socle")
	get_viewport().scaling_3d_scale = .8
	corps = ShaderMaterial.new()
	corps.shader = load("res://shaders/heros.gdshader")
	corps.set_shader_parameter("visage", load(A + "visage.png"))
	corps.set_shader_parameter("poses", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(A + "heros_pos.bin"))))
	corps.set_shader_parameter("normales", ImageTexture.create_from_image(Image.create_from_data(1024, 326, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(A + "heros_nor.bin"))))
	var s: Node = load(A + "heros.glb").instantiate()
	var i := MeshInstance3D.new()
	i.mesh = s.find_children("*", "MeshInstance3D", true, false)[0].mesh
	s.free()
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
	heros.velocity = Vector3(vise.x * 3.4, 0.0 if heros.is_on_floor() else heros.velocity.y - 14.0 * dt, vise.z * 3.4)
	heros.move_and_slide()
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
	var d: Vector2 = cmd.dir
	var v := Vector3(d.x, 0, d.y).rotated(Vector3.UP, cmd.yaw)
	var f := v.length()
	vise = v if f > .12 else Vector3.ZERO
	if f > .12:
		tourne = lerp_angle(tourne, atan2(v.x, v.z), 1 - exp(-dt * 12))
		phase = fmod(phase + dt * 1.25 * f, 1.0)
	elan = move_toward(elan, 1.0 if f > .12 else 0.0, dt * 6)
	corps3d.rotation.y = tourne
	var ou := heros.get_global_transform_interpolated().origin
	corps.set_shader_parameter("pose", phase)
	corps.set_shader_parameter("marche", elan)
	RenderingServer.global_shader_parameter_set("heros", ou)
	var c := ou + Vector3(0, 1.9, 0)
	cible = c if cible == Vector3.ZERO else cible.lerp(c, 1 - exp(-dt * 7))
	var debout := get_viewport().get_visible_rect().size.aspect() < 1
	var loin := Vector3(0, sin(cmd.pitch), cos(cmd.pitch)).rotated(Vector3.UP, cmd.yaw) * recul * (1.2 if debout else 1.0)
	# La caméra s'arrête devant les murs : vite pour s'approcher, doucement pour reculer.
	boule.transform.origin = cible
	boule.motion = loin
	var part := maxf(.32, get_world_3d().direct_space_state.cast_motion(boule)[0] - .03)
	bras = lerpf(bras, part, 1 - exp(-dt * (22. if part < bras else 3.5)))
	cam.position = cible + loin * bras
	_efface()
	cam.look_at(cible + Vector3(0, .5 - 1.6 * (1.0 - bras), 0))
	$Ciel.position = cam.position
	cmd.fps.text = "%d images/s" % Engine.get_frames_per_second()
	# L'image baisse un peu de finesse tant que l'iPhone n'atteint pas 55 images par seconde.
	if Engine.get_process_frames() > 180:
		lent = lent + dt if Engine.get_frames_per_second() < 55 else 0.0
		var w := get_viewport()
		if lent > 2.0 and w.scaling_3d_scale > .56:
			w.scaling_3d_scale = maxf(.55, w.scaling_3d_scale - .05)
			lent = 0

# Trop près d'un mur pour reculer : la maison où se trouve la caméra devient invisible, son ombre reste.
func _efface() -> void:
	bulle.transform.origin = cam.position
	var ici := {}
	for t in get_world_3d().direct_space_state.intersect_shape(bulle, 4):
		var m: Node = t.collider.get_parent()
		if m.has_node("DeLoin"): ici[m] = true
	for m in ici: if not effacees.has(m): _montre(m, false)
	for m in effacees: if not ici.has(m) and is_instance_valid(m): _montre(m, true)
	effacees = ici

func _montre(m: Node, oui: bool) -> void:
	for g in m.get_children():
		if g is GeometryInstance3D and g.name != "Ombre" and g.name != "Portee": g.visible = oui
