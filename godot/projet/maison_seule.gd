extends Node3D
# Montre les maisons modèles une par une sur le quai d'essai.
# [scène, nom du bouton, matières peintes]
const MODELES := [["maison", "Maison 1, peinte", true], ["maison", "Maison 1, avant", false], ["maison_tour", "Maison 2", false]]
@export var numero := 0
var maison: Node3D
var bouton := Button.new()

func _ready() -> void:
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.add_theme_font_size_override("font_size", 17)
	bouton.custom_minimum_size = Vector2(0, 46)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(.05, .22, .33, .8); s.set_corner_radius_all(14); s.content_margin_left = 16; s.content_margin_right = 16
	for k in ["normal", "hover", "pressed"]: bouton.add_theme_stylebox_override(k, s)
	bouton.mouse_filter = Control.MOUSE_FILTER_IGNORE   # le doigt est lu dans _input
	$Socle/Ecran.add_child(bouton)
	bouton.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 14)
	bouton.position.x = 50
	montre(int(OS.get_environment("MODELE")) if OS.has_environment("MODELE") else numero)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and bouton.get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		montre((numero + 1) % MODELES.size())

func montre(n: int) -> void:
	# Même maison : on reste sur place, pour bien comparer.
	var pareil: bool = maison != null and MODELES[n][0] == MODELES[numero][0]
	numero = n
	if not pareil:
		if maison: maison.queue_free()
		maison = load("res://" + MODELES[n][0] + ".scn").instantiate()
		add_child(maison)
		var h: CharacterBody3D = $Socle.heros
		h.position = $Socle.depart
		h.reset_physics_interpolation()
	for m in maison.find_children("*", "MeshInstance3D", true, false):
		if m.material_override.get_shader_parameter("p_mur"): m.material_override.set_shader_parameter("peint", 1. if MODELES[n][2] else 0.)
	bouton.text = MODELES[n][1] + "  ›"
