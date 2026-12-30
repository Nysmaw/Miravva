extends Node3D
# Montre les maisons modèles une par une sur le quai d'essai.
const MODELES := ["maison", "maison_tour"]
@export var numero := 1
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
	numero = n
	if maison: maison.queue_free()
	maison = load("res://" + MODELES[n] + ".scn").instantiate()
	add_child(maison)
	bouton.text = "Maison %d sur %d  ›" % [n + 1, MODELES.size()]
	var h: CharacterBody3D = $Socle.heros
	h.position = $Socle.depart
	h.reset_physics_interpolation()
