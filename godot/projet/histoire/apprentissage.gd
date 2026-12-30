extends Control

signal appris
const Carte = preload("res://duel/carte.gd")
const Regles = preload("res://duel/regles.gd")
const Style = preload("res://duel/style.gd")
const Hud = preload("res://duel/hud.gd")
var guide: Dictionary
var cle := "mur_eau"
var carte: Carte
var bouton: Dictionary

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	carte=Carte.new(Regles.Carte.new(cle))
	add_child(carte)
	resized.connect(dispose)
	dispose()

func dispose():
	var large := size.x > size.y
	var k := minf(size.y / 390 if large else size.x / 390, size.x / 740 if large else size.y / 650)
	carte.position = size * Vector2(.27 if large else .5, .5 if large else .43)
	carte.scale = Vector2.ONE * (1.13 if large else 1.26) * k
	var centre := size * Vector2(.71 if large else .5, .5 if large else .43)
	var y := 55. if large else 248.
	bouton = {"fort":true, "t":guide.apprendre, "r":Rect2(centre / k + Vector2(-110,y),Vector2(220,54))}
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("081c31eb"))
	var k := carte.scale.x / (1.13 if size.x > size.y else 1.26)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*k)
	var centre: Vector2 = bouton.r.get_center()
	var large := size.x > size.y
	Style.texte(self,guide.titre,centre.x,centre.y-(152 if large else 511),29,Style.OR)
	Style.texte(self,guide.deck,centre.x,centre.y-(92 if large else 64),21)
	Hud.bouton(self,bouton)

func _input(e):
	if e is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		var k := carte.scale.x / (1.13 if size.x > size.y else 1.26)
		if e.pressed and bouton.r.has_point(e.position/k):
			set_process_input(false)
			appris.emit()
