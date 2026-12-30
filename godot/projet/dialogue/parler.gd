extends Node3D
# Un endroit où l'on peut parler. S'approcher fait apparaître un bouton, qui ouvre le dialogue.
@export_file("*.json") var dialogue := ""
@export var action := "Parler"
@export var rayon := 1.9
var fenetre: Control
var texte: Dictionary
var vu := false

func _ready() -> void:
	texte = JSON.parse_string(FileAccess.get_file_as_string(dialogue))

func _process(_dt: float) -> void:
	var socle := get_tree().get_first_node_in_group("socle")
	if socle == null: return
	if fenetre == null:
		fenetre = socle.get_node("Ecran").get_node_or_null("Dialogue")
		if fenetre == null:
			fenetre = load("res://dialogue/dialogue.gd").new()
			fenetre.name = "Dialogue"
			socle.get_node("Ecran").add_child(fenetre)
			fenetre.commandes = socle.cmd
	var pres: bool = socle.heros.global_position.distance_to(global_position) < rayon
	if pres: fenetre.propose(self, action)
	else: fenetre.retire(self)
