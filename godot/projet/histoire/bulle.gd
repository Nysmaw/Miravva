extends "res://dialogue/dialogue.gd"

# Le dialogue de l'histoire : il peut finir par un bouton à toucher (« Prendre le cristal »).
signal contact

func confirmer(texte: String):
	reponse = texte

func _input(e:InputEvent):
	if e is InputEventScreenTouch and e.pressed: contact.emit()
	if reponse!="" and e is InputEventScreenTouch and e.pressed and _fini():
		if not suite.visible or not suite.get_global_rect().has_point(e.position):
			get_viewport().set_input_as_handled()
			return
	super(e)

func ferme():
	reponse = ""
	super()
