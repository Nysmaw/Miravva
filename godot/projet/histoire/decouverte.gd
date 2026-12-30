extends Control
# Carte de collection uniquement. Le duel ne connaît pas ce parchemin.
signal suite
var textes: Dictionary
var image := TextureRect.new()
var titre := Label.new()
var effet := Label.new()
var collection := Label.new()
var bouton := Label.new()

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	image.texture=preload("parchemin-eau-229.webp")
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(image)
	for l in [titre,effet,collection,bouton]:
		add_child(l)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		if l!=bouton: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.clip_text=true
		l.add_theme_color_override("font_color",Color("ffcc72") if l==titre else Color("fff3db"))
	titre.text=textes.titre
	effet.text=textes.effet
	collection.text=textes.collection
	bouton.text=textes.suite
	resized.connect(dispose)
	dispose()

func dispose():
	var large := size.x>size.y
	var k := minf(size.x/(740 if large else 380),size.y/(370 if large else 720))
	var centre := size * Vector2(.68 if large else .5,.5)
	var hauteur := (250 if large else 288)*k
	image.size=Vector2(1122./1402.,1)*hauteur
	image.position=size*Vector2(.255 if large else .5,.43)-image.size*.5
	var i:=0
	for l in [titre,effet,collection,bouton]:
		l.add_theme_font_size_override("font_size",roundi([25,20,18,18][i]*k))
		l.size=Vector2(200 if i==3 else 334,[72,62,60,48][i])*k
		var y:float=[-107,-30,42,110][i]*k if large else size.y*[.16,.693,.79,.893][i]-centre.y
		l.position=centre+Vector2(0,y)-l.size*.5
		i+=1
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("071d32f5"))
	var bord := StyleBoxFlat.new()
	bord.bg_color=Color("113f60")
	bord.border_color=Color("f4bd63")
	bord.set_border_width_all(2)
	bord.set_corner_radius_all(18)
	draw_style_box(bord,bouton.get_rect())
	draw_rect(image.get_rect().grow(3),Color("f4bd63"),false,3)

func _input(e):
	if e is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if e.pressed and bouton.get_global_rect().has_point(e.position):
			set_process_input(false)
			suite.emit()
