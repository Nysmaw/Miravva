extends CanvasLayer
# Un seul geste par réplique, même quand les commandes de course sont suspendues.
signal suite
var boite := Boite.new()

func _ready():
	layer=30
	add_child(boite)
	get_viewport().size_changed.connect(disposer)
	hide()

func disposer():
	boite.place(get_viewport().get_visible_rect().size)

func dire(qui,texte):
	boite.dit(qui,texte)
	show()
	disposer()
	await suite
	hide()

func _input(e):
	if visible and e is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if e.pressed:suite.emit()
