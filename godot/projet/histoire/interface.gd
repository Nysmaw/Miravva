extends Control

signal conseil
const OBJECTIFS = ["objectif","retour","marche","maison","prospecteur","binome"]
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
	champ.add_theme_font_size_override("font_size",20)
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
	elif mode=="cristal":
		bouton.size=Vector2(194,46)
		bouton.position=Vector2((w-194)/2,h-75)
	elif b:
		message.size=Vector2(largeur-64,hauteur-125)
		message.position=papier.position+Vector2(32,47)
	elif saisie:
		var y:=minf(h*.25,116)
		message.size=Vector2(w-20,48)
		message.position=Vector2(10,y-51)
		champ.size=Vector2(minf(w-48,300),44)
		champ.position=Vector2((w-champ.size.x)/2,y)
		bouton.size.x=201
		bouton.position=Vector2((w-201)/2,y+58)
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
	elif mode in ["trajet","fin"]:
		message.add_theme_font_size_override("font_size",23 if w>540 else 20)
		message.size=Vector2(w-100,h)
		message.position=Vector2(50,0)
	elif mode in ["salle","decouverte","rangement","enveloppe"]:
		var port:=h>w
		var k:=minf(w/(390 if port else 740),h/(690 if port else 370))
		var l:=minf(w-(44 if port else 122),550*k)
		message.add_theme_font_size_override("font_size",roundi(19*k))
		message.size=Vector2(l,0)
		message.size.y=message.get_line_count()*(message.get_line_height()+4)
		bouton.add_theme_font_size_override("font_size",roundi(18*k))
		bouton.size=Vector2(240,48)*k
		bouton.position=Vector2((w-bouton.size.x)/2,h-bouton.size.y-(48 if port else 32)*k)
		var y:float=(80 if port else 21)*k if mode=="rangement" else bouton.position.y-message.size.y-24*k
		message.position=Vector2((w-l)*.5,y)
		if not port:
			if mode=="rangement":
				message.size.x=305*k
				message.position.x=64*k
			else:
				message.position.y=25*k
	else:
		var l:=minf(w-52,520 if mode not in OBJECTIFS else 242)
		message.size=Vector2(l,30)
		message.size.y=maxf(28,message.get_line_count()*(message.get_line_height()+3))
		message.position=Vector2((w-l)/2,66)
		bouton.position=Vector2(10,8 if w>540 else 51)
		if mode=="maison":
			bouton.text=textes.lire
			bouton.size=Vector2(262,48)
			bouton.position=Vector2((w-262)/2,h-102)
	queue_redraw()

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
	elif mode in ["trajet","fin"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
	elif mode=="cristal":
		dessiner_cristal()
	elif mode in ["saisie","effacer"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color("0a203bea"))
	elif message.text!="":
		fond(message.get_rect().grow(10),Color("0b2f48ed"),or_fin,15)
		if mode in OBJECTIFS:
			var centre:=Vector2(size.x*.5,message.get_rect().end.y+38)
			draw_circle(centre,18,Color("0b2f48ce"))
			draw_set_transform(centre,direction)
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
			"maison","enveloppe","lettre","lettre_suite","cristal": conseil.emit()

func dessiner_cristal():
	# La fenêtre peut être minuscule au lancement. resized relance le dessin.
	if size.x<80 or size.y<140: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("081c31f1"))
	var k:=minf((size.y-108.)/384.,minf(1.3,(size.x-52.)/310.))
	var rect:=Rect2((size-Vector2(310,384)*k-Vector2(0,68))/2,Vector2(310,384)*k)
	fond(rect,bleu,or_fin,16)
	var art:=preload("res://histoire/cristal219.webp")
	draw_texture_rect(art,Rect2(rect.position+Vector2(10,83)*k,Vector2(290,193)*k),false)
	var font:=get_theme_default_font()
	for ligne in [[textes.nom_cristal,39,26],[textes.cout_cristal,68,19],[textes.effet_cristal,329,19]]:
		draw_string(font,rect.position+Vector2(0,ligne[1]*k),ligne[0],HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,roundi(ligne[2]*k),or_fin if ligne[1]==68 else Color("fff3db"))
