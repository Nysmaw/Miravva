extends Node
# Matin clair en ville, brume marine près de la mer. La mer est au nord (z négatif).
# Le matin clair est réglé dans socle.tscn ; la brume s'y mélange selon la place du héros.
const BRUME := {"soleil":Color("fff0d8"), "force":.67, "ambiance":Color("8db6cc"), "ambiance_force":.78,
	"air":Color("bcd3d6"), "debut":14., "fin":95., "haut":Color("86b0c4"), "nuage":Color("edf2f0")}
var socle: Node3D
var lumiere: DirectionalLight3D
var air: Environment
var ciel: ShaderMaterial
var clair := {}
var brume := -1.

# 0 : plein soleil. 1 : brume. Le port s'embrume dès le chantier naval, l'Académie reste au soleil.
static func cote_mer(p: Vector3) -> float:
	var bord := lerpf(-12., -36., smoothstep(-4., 20., p.x))
	return smoothstep(bord, bord - 30., p.z)

func _ready() -> void:
	socle = get_parent()
	lumiere = socle.get_node("Lumiere")
	# Copies : la route et les autres scènes gardent leurs réglages.
	air = socle.get_node("Air").environment.duplicate()
	socle.get_node("Air").environment = air
	ciel = socle.get_node("Ciel").mesh.material.duplicate()
	socle.get_node("Ciel").material_override = ciel
	ciel.set_shader_parameter("soleil", lumiere.global_basis.z.normalized())

func _process(dt: float) -> void:
	# Attendre le réglage des ombres fixes, qui change la force du soleil.
	if clair.is_empty():
		if lumiere.shadow_enabled: return
		clair = {"soleil":lumiere.light_color, "force":lumiere.light_energy, "ambiance":air.ambient_light_color,
			"ambiance_force":air.ambient_light_energy, "air":air.fog_light_color, "debut":air.fog_depth_begin, "fin":air.fog_depth_end,
			"haut":Color(.133,.455,.749), "nuage":Color(1.,.957,.878)}
	var but := cote_mer(socle.heros.global_position)
	if absf(but - brume) < .003: return
	# Environ quatre secondes pour changer, sauf à l'arrivée dans la ville.
	brume = but if brume < 0. else lerpf(brume, but, 1. - exp(-dt * .7))
	var v := func(cle): return lerp(clair[cle], BRUME[cle], brume)
	lumiere.light_color = v.call("soleil")
	lumiere.light_energy = clair.force * lerpf(1., BRUME.force, brume)
	air.ambient_light_color = v.call("ambiance")
	air.ambient_light_energy = v.call("ambiance_force")
	air.fog_light_color = v.call("air")
	air.background_color = air.fog_light_color
	air.fog_depth_begin = v.call("debut")
	air.fog_depth_end = v.call("fin")
	ciel.set_shader_parameter("bas", air.fog_light_color)
	ciel.set_shader_parameter("haut", v.call("haut"))
	ciel.set_shader_parameter("nuage", v.call("nuage"))
	ciel.set_shader_parameter("brume", brume)
