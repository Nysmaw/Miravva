extends Node3D
# Une paire de touches réutilisées par coureur, sans émetteur de particules.
enum Sol { PAVE, TERRE, HERBE, AUCUN }
const DUREE := .235
const PEINTURE := preload("res://appuis_course.gdshader")
var touches: Array[MeshInstance3D] = []
var ages := [DUREE, DUREE]
var precedent := 0.
var origine := Vector3.ZERO
var actif := false

func installer(parent: Node3D, leger := false) -> void:
	# Vieillir les touches précédentes avant de créer celles de cette image.
	process_priority = parent.process_priority - 1
	parent.add_child(self)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var plaque := QuadMesh.new()
	for i in 2:
		var touche := MeshInstance3D.new()
		touche.mesh = plaque
		touche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = PEINTURE
		mat.set_shader_parameter("force_effet", .71 if leger else 1.)
		mat.set_shader_parameter("sens", -1. if i == 0 else 1.)
		touche.material_override = mat
		touche.hide()
		add_child(touche)
		touches.append(touche)
	set_process(false)

func _process(dt: float) -> void:
	var visible_encore := false
	for i in 2:
		if ages[i] >= DUREE: continue
		ages[i] += dt
		if ages[i] >= DUREE:
			touches[i].hide()
		else:
			touches[i].material_override.set_shader_parameter("age", ages[i] / DUREE)
			visible_encore = true
	set_process(visible_encore)

# Repère continu des talons, commun au son et à la pose affichée.
# Pose 3 à gauche du modèle, 18 à droite. Les semelles des deux modèles
# ont leur centre à ±7,4 cm et leur bord arrière à 16 cm devant le pivot.
func suivre(repere: float, p: Vector3, cap: float, court: bool, sol: Callable) -> void:
	var indice := floori(repere * 2.)
	if court and actif and indice > floori(precedent * 2.) and p.distance_squared_to(origine) < 4. and p != origine:
		var pied := indice & 1
		var part := inverse_lerp(precedent, repere, indice * .5)
		var talon := origine.lerp(p, part) + Vector3(.074 if pied else -.074, 0., .16).rotated(Vector3.UP, cap)
		var surface: Vector2 = sol.call(talon)
		if int(surface.x) != Sol.AUCUN:
			talon.y = surface.y + .012
			var touche := touches[pied]
			touche.position = talon
			touche.material_override.set_shader_parameter("sol", int(surface.x))
			touche.material_override.set_shader_parameter("age", 0.)
			ages[pied] = 0.
			touche.show()
			set_process(true)
	origine = p
	precedent = repere
	actif = court
