extends "res://dialogue/parler.gd"

func _ready():
	dialogue = "res://histoire/avva.json"
	super()
	# Le scénario ouvre les passages automatiquement, sans bouton de proximité.
	set_process(false)
