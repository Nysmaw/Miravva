extends CanvasLayer

signal termine
const FILM := "res://histoire/retour_carriere.ogv"
var video := VideoStreamPlayer.new()
var passer := Button.new()
var ferme := false
var attente := 0.
var position_precedente := 0.

func _ready():
	layer=100
	process_mode=Node.PROCESS_MODE_ALWAYS
	var fond:=ColorRect.new()
	fond.color=Color.BLACK
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(video)
	video.expand=true
	video.finished.connect(fin)
	passer.text="Passer  ›"
	passer.add_theme_font_size_override("font_size",17)
	passer.add_theme_color_override("font_color",Color("fff3db"))
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("102438bb")
	style.set_corner_radius_all(18)
	passer.add_theme_stylebox_override("normal",style)
	passer.pressed.connect(fin)
	add_child(passer)
	get_viewport().size_changed.connect(disposer)
	disposer()

func disposer():
	var taille:=get_viewport().get_visible_rect().size
	video.size=Vector2(16,9)*minf(taille.x/16.,taille.y/9.)
	video.position=(taille-video.size)*.5
	passer.size=Vector2(112,44)
	passer.position=Vector2(taille.x-112-maxf(20,taille.x*.07),maxf(14,taille.y*.06))

func lire():
	video.stream=load(FILM)
	if video.stream:
		video.play()
	else:
		fin.call_deferred()

func _input(e):
	if e is InputEventScreenTouch and e.pressed and passer.get_global_rect().has_point(e.position) or e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		fin()

func _process(dt):
	# Éviter un écran noir persistant si le décodeur ne démarre pas.
	if video.stream_position>position_precedente:
		position_precedente=video.stream_position
		attente=0.
	else:
		attente+=dt
		if attente>5.: fin()

func fin():
	if ferme: return
	ferme=true
	video.stop()
	video.hide()
	passer.hide()
	termine.emit()
	queue_free()
