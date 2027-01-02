extends Control

const Livre = preload("res://duel/livre/livre.gd")
const INDICATIONS = ["ville","course","camera","rangement"]
var rayon_fleche := 18.
var centre_fleche := Vector2.ZERO

signal conseil
const OBJECTIFS = ["objectif","retour","marche","maison","prospecteur","binome","retrouvailles","rapport"]
const PAGES = ["lettre","lettre_suite"]
var nom := ""
signal ranger
signal prendre
signal avance
signal rejoue
signal hesite(oui: bool)
signal saisie(valeur: String)

var message := Label.new()
var bouton := Label.new()
var annuler := Label.new()
var champ := LineEdit.new()
var voile := ColorRect.new()
var mode := ""
var direction := 0.
var textes: Dictionary
var papier: Rect2
var encre := Color("492c21")
var or_fin := Color("efbd65")
var bleu := Color("103953")

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_IGNORE
	for l in [message,bouton,annuler]:
		add_child(l)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter=MOUSE_FILTER_IGNORE
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message.clip_text=true
	add_child(champ)
	champ.alignment=HORIZONTAL_ALIGNMENT_CENTER
	champ.add_theme_font_size_override("font_size",24)
	champ.add_theme_color_override("font_color",encre)
	champ.add_theme_color_override("caret_color",encre)
	champ.add_theme_color_override("font_placeholder_color",Color("836344"))
	for etat in ["normal","focus"]:
		var cadre:=StyleBoxFlat.new()
		cadre.bg_color=Color("fff3d4")
		cadre.set_corner_radius_all(14)
		cadre.set_border_width_all(3 if etat=="focus" else 2)
		cadre.border_color=Color("ffcd69") if etat=="focus" else or_fin
		cadre.content_margin_left=12
		cadre.content_margin_right=12
		champ.add_theme_stylebox_override(etat,cadre)
	champ.placeholder_text=textes.prenom
	champ.max_length=16
	champ.text_submitted.connect(func(v):saisie.emit(v))
	champ.hide()
	add_child(voile)
	voile.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	voile.color=Color.BLACK
	voile.mouse_filter=MOUSE_FILTER_IGNORE
	voile.hide()
	resized.connect(dispose)

func affiche(etape:String):
	mode=etape
	message.text=str(textes.get(mode,"")).replace("{nom}",nom)
	bouton.text={"parchemin":textes.depart,"saisie":textes.ok,"termine":textes.rejouer}.get(mode,textes.get(mode+"_bouton",""))
	bouton.visible=bouton.text!=""
	annuler.text=textes.effacer_non
	annuler.visible=mode=="effacer"
	champ.visible=mode=="saisie" and not OS.has_feature("web")
	if mode=="saisie":
		champ.clear()
		message.text=textes.prenom
	dispose()

func dispose():
	var w:=size.x
	var h:=size.y
	var largeur:=minf(568,w-40)
	var hauteur:=minf(h-36,340 if w<500 else 300)
	papier=Rect2((w-largeur)/2,(h-hauteur)/2,largeur,hauteur)
	var b:=mode=="parchemin" or mode in PAGES
	message.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if mode in PAGES else HORIZONTAL_ALIGNMENT_CENTER
	var saisie:=mode=="saisie"
	var fin:=mode=="termine"
	var px:=18 if w>=500 else 16
	message.add_theme_font_size_override("font_size", (23 if w>490 else 18) if b else (29 if mode=="fin" else px))
	message.add_theme_color_override("font_color",encre if b else Color("fff3d4"))
	bouton.add_theme_font_size_override("font_size",13 if fin else 18)
	bouton.add_theme_color_override("font_color",Color("fff3d4"))
	bouton.size=Vector2(184 if fin else 160,40 if fin else 46)
	bouton.position=Vector2((w-bouton.size.x)/2,papier.end.y-76)
	if mode in PAGES:
		var l:=minf(w-(114 if w>h else 36),710)
		var ht:=minf(h-(28 if w>h else 100),588)
		papier=Rect2((w-l)/2,(h-ht)/2,l,ht)
		message.size=Vector2(l-56,ht-129)
		message.position=papier.position+Vector2(28,48)
		var police:=21
		message.add_theme_font_size_override("font_size",police)
		while message.get_line_count()*(message.get_line_height()+3)>message.size.y and police>14:
			police-=1
			message.add_theme_font_size_override("font_size",police)
		bouton.size=Vector2(202,44)
		bouton.position=Vector2((w-202)/2,papier.end.y-69)
	elif b:
		message.size=Vector2(largeur-64,hauteur-125)
		message.position=papier.position+Vector2(32,47)
	elif saisie:
		var y:=clampf(h*.17,54.,116.)
		message.size=Vector2(w-20,48)
		message.position=Vector2(10,y-51)
		champ.size=Vector2(minf(w-32,448),64)
		champ.position=Vector2((w-champ.size.x)/2,y)
		bouton.size.x=201
		bouton.position=Vector2((w-201)/2,champ.get_rect().end.y+14)
	elif mode=="effacer":
		message.size=Vector2(minf(w-60,320),0)
		message.size.y=message.get_line_count()*(message.get_line_height()+4)
		message.position=Vector2((w-message.size.x)/2,h*.5-message.size.y-30)
		var y:=h*.5+4
		for l in [bouton,annuler]:
			l.add_theme_font_size_override("font_size",18)
			l.add_theme_color_override("font_color",Color("fff3d4"))
			l.size=Vector2(230,48)
			l.position=Vector2((w-230)/2,y)
			y+=60
	elif mode in ["trajet","matin","fin"]:
		message.add_theme_font_size_override("font_size",23 if w>540 else 20)
		message.size=Vector2(w-100,h)
		message.position=Vector2(50,0)
	elif mode in OBJECTIFS or mode in INDICATIONS:
		placer_indication(Livre.zone_sure(size),Livre.unite(size))
		if mode=="maison":
			bouton.text=textes.lire
			bouton.size=Vector2(262,48)
			bouton.position=Vector2((w-262)/2,h-102)
	elif mode in ["salle","decouverte","enveloppe"]:
		var port:=h>w
		var k:=minf(w/(390 if port else 740),h/(690 if port else 370))
		var l:=minf(w-44,550*k) if port else minf(minf(w-150,Livre.zone_sure(size).size.x-32),760*k)
		message.add_theme_font_size_override("font_size",roundi(19*k)*(1 if port else 2))
		message.size=Vector2(l,0)
		message.size.y=message.get_line_count()*(message.get_line_height()+(4 if port else 3))
		bouton.add_theme_font_size_override("font_size",roundi(18*k))
		bouton.size=Vector2(240,48)*k
		bouton.position=Vector2((w-bouton.size.x)/2,h-bouton.size.y-(48 if port else 32)*k)
		var y:float=bouton.position.y-message.size.y-24*k if port else maxf(12.,minf(25*k,bouton.position.y-message.size.y-14))
		message.position=Vector2((w-l)*.5,y)
	else:
		var l:=minf(w-52,520)
		message.size=Vector2(l,30)
		message.size.y=maxf(28,message.get_line_count()*(message.get_line_height()+3))
		message.position=Vector2((w-l)/2,66)
		bouton.position=Vector2(10,8 if w>540 else 51)
	queue_redraw()

func placer_indication(zone:Rect2,unite:float):
	var paysage:=size.x>size.y
	var facteur:=maxf(2.,unite) if paysage else unite
	var police:=roundi((18 if paysage else 16)*facteur)
	rayon_fleche=18*facteur
	var lateral:=paysage and mode in OBJECTIFS and zone.size.y<230*facteur
	# Le Livre et les réglages finissent à 72 unités du haut utile.
	var haut:=zone.position.y+94*unite
	var largeur:=minf(zone.size.x-44*unite,320*facteur)
	var x:=zone.get_center().x
	if paysage:
		var libre:=zone.size.x-198*unite
		if libre>=180*facteur:
			haut=zone.position.y+22*unite
			largeur=minf(libre,362*facteur)
			x=minf(x,zone.end.x-172*unite-largeur*.5)
		else:
			largeur=zone.size.x-44*unite
	if lateral:
		var place:=2*rayon_fleche+20*unite
		largeur-=place
		x+=place*.5
	message.add_theme_font_size_override("font_size",police)
	message.size=Vector2(largeur,0)
	message.size.y=message.get_line_count()*(message.get_line_height()+3)
	message.position=Vector2(x-largeur*.5,haut)
	if lateral:
		message.position.y+=maxf(0,rayon_fleche-message.size.y*.5)
		centre_fleche=Vector2(message.position.x-20*unite-rayon_fleche,message.get_rect().get_center().y)
	else:
		centre_fleche=Vector2(x,message.get_rect().end.y+18*unite+rayon_fleche)

func fond(rect:Rect2,c:Color,bord:Color,r:int):
	var s:=StyleBoxFlat.new()
	s.bg_color=c
	s.border_color=bord
	s.set_border_width_all(1)
	s.set_corner_radius_all(r)
	draw_style_box(s,rect)

func _draw():
	if mode=="parchemin" or mode in PAGES:
		draw_rect(Rect2(Vector2.ZERO,size),Color("0b283bea"))
		var p:=papier
		fond(p,Color("f6dfae"),Color("87572c"),9)
		draw_rect(p.grow(-13),Color("ad7944"),false,1.5)
		for y in [p.position.y,p.end.y]:
			fond(Rect2(p.position.x-8,y-7,p.size.x+16,16),Color("d59b55"),Color("744223"),8)
			draw_line(Vector2(p.position.x,y-3),Vector2(p.end.x,y-3),Color("ffdb91"),3.)
		for i in 4:
			var c:=Vector2(size.x/2+(i-1.5)*29,p.position.y+33)
			var col:Color=[Color("b94c29"),bleu,Color("50815b"),Color("65aab1")][i]
			draw_colored_polygon(PackedVector2Array([c+Vector2.UP*8,c+Vector2.RIGHT*6,c+Vector2.DOWN*8,c+Vector2.LEFT*6]),col)
	elif mode in ["trajet","matin","fin"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
	elif mode in ["saisie","effacer"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color("0a203bea"))
	elif message.text!="":
		fond(message.get_rect().grow(10),Color("0b2f48ed"),or_fin,15)
		if mode in OBJECTIFS:
			draw_circle(centre_fleche,rayon_fleche,Color("0b2f48ce"))
			draw_set_transform(centre_fleche,direction,Vector2.ONE*rayon_fleche/18.)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-14),Vector2(10,10),Vector2(0,6),Vector2(-10,10)]),or_fin)
			draw_set_transform(Vector2.ZERO)
	for l in [bouton,annuler]:
		if l.visible: fond(l.get_rect(),bleu,or_fin,18)

func _input(e):
	if not visible or voile.visible or not (e is InputEventScreenTouch and e.pressed):return
	if champ.visible and champ.get_global_rect().has_point(e.position):
		champ.grab_focus()
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
			DisplayServer.virtual_keyboard_show(champ.text,champ.get_global_rect(),DisplayServer.KEYBOARD_TYPE_DEFAULT,16)
		get_viewport().set_input_as_handled()
	elif annuler.visible and annuler.get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		hesite.emit(false)
		affiche("termine")
	elif bouton.visible and bouton.get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		match mode:
			"parchemin": avance.emit()
			"saisie": saisie.emit(champ.text)
			"termine":
				hesite.emit(true)
				affiche("effacer")
			"effacer":
				hesite.emit(false)
				rejoue.emit()
			"salle": ranger.emit()
			"decouverte": prendre.emit()
			"maison","enveloppe","lettre","lettre_suite": conseil.emit()
