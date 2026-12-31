extends CanvasLayer
# Un seul geste par réplique, même quand les commandes de course sont suspendues.
signal suite
var panneau:=PanelContainer.new()
var nom:=Label.new()
var phrase:=Label.new()

func _ready():
	layer=30
	add_child(panneau)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("102c42f2")
	style.set_corner_radius_all(14)
	style.set_border_width_all(2)
	style.border_color=Color("eac27a")
	style.set_content_margin_all(12)
	panneau.add_theme_stylebox_override("panel",style)
	var pile:=VBoxContainer.new()
	panneau.add_child(pile)
	pile.add_child(nom)
	pile.add_child(phrase)
	nom.modulate=Color("ffda89")
	phrase.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	phrase.modulate=Color("fff7e6")
	get_viewport().size_changed.connect(disposer)
	hide()

func disposer():
	var e=get_viewport().get_visible_rect().size
	var k=clampf(minf(e.x,e.y)/390.,.78,3.)
	for l in [phrase,nom]:l.add_theme_font_size_override("font_size",roundi(17*k))
	panneau.size=Vector2(minf(e.x*.91,660*k),0)
	panneau.position=Vector2((e.x-panneau.size.x)*.5,e.y*.955-panneau.size.y)

func dire(qui,texte):
	nom.text=qui+"    ›"
	phrase.text=texte
	show()
	disposer()
	await get_tree().process_frame
	disposer()
	await suite
	hide()

func _input(e):
	if visible and e is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if e.pressed:suite.emit()
