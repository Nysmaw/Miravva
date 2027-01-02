extends CanvasLayer
const A=preload("aspect.gd")
const S=preload("../style.gd")
const Livre=preload("livre.gd")
var vue=Node2D.new()
var page=""
var duel
var gestes
var exploration=false
var mesure=null
var gear=Rect2()
var t=Vector2.ZERO
var echelle=1.
var aire=Rect2()
var boutons={}
var champ=LineEdit.new()
var erreur=""
var route=false
var precedent=false
var ips=-1
var resolution=-1
var cachees=[]

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=100
	add_child(vue)
	vue.draw.connect(dessiner)
	vue.add_child(champ)
	champ.hide()
	champ.max_length=16
	champ.add_theme_font_size_override("font_size",19)
	champ.text_submitted.connect(renommer)
	A.lire()
	son()
	get_tree().scene_changed.connect(scene)
	get_viewport().size_changed.connect(disposer)
	disposer()

func scene():
	route=get_tree().current_scene.scene_file_path.begins_with("res://route3d/")
	son()
	get_tree().root.move_child.call_deferred(get_parent(),-1)

func son():
	AudioServer.set_bus_mute(0,not A.sons)
	if OS.has_feature("web") and route:
		var ambiance=JavaScriptBridge.get_interface("paysageSonore")
		if ambiance:ambiance.pause(not A.sons or is_instance_valid(duel))

func disposer():
	t=get_viewport().get_visible_rect().size
	echelle=Livre.unite(t)
	aire=Livre.zone_sure(t)
	vue.scale=Vector2.ONE*echelle
	vue.position=aire.position
	aire=Rect2(Vector2.ZERO,aire.size/echelle)
	placer()

func placer():
	var combat=is_instance_valid(duel)
	var marge=76 if combat and aire.size.x>aire.size.y else 4
	gear=Rect2(aire.size.x-46-marge,5 if combat else 26,46,46)
	champ.position=Vector2(aire.size.x*.5-124,aire.size.y*.48-24)
	champ.size=Vector2(248,48)
	vue.queue_redraw()

func _process(_dt):
	if page!="":return
	var d=get_tree().get_first_node_in_group("duel_actif")
	if d!=duel or (not d and precedent):
		duel=d
		precedent=d!=null
		placer()
	vue.visible=(exploration or is_instance_valid(duel)) and not get_tree().paused

	if A.afficher_fps and vue.visible:
		var actuel=Engine.get_frames_per_second()
		var echelle_3d=roundi(get_viewport().scaling_3d_scale*100) if not d and get_tree().has_group("masquage_ville") else 0
		if actuel!=ips or resolution!=echelle_3d:
			ips=actuel
			resolution=echelle_3d
			vue.queue_redraw()

func titre(s,x,y,tai=17,col=S.CREME,l=0):
	S.texte(vue,s,x,y,tai,col,l)

func bouton(k,s,x,y,w,actif=false):
	var r=Rect2(x-w/2.,y-22,w,44)
	boutons[k]=r
	vue.draw_style_box(S.boite(S.OR if actif else Color("193c54"),12,S.OR,1),r)
	titre(s,x,y,16,S.BOIS if actif else S.CREME,w-12)

func dessiner():
	boutons.clear()
	var p=gear.get_center()
	var x=aire.size.x*.5
	var y=aire.size.y*.5
	if page=="":
		if A.afficher_fps and ips>=0:
			var valeur="%d FPS"%ips
			if resolution>0:valeur+="  ·  3D %d %%"%resolution
			var rect=Rect2(aire.size.x-146,2,142,22)
			if duel:rect=Rect2(gear.position.x-33,gear.end.y+2,79,22)
			vue.draw_style_box(S.boite(Color("081e30eb"),7,S.OR,0),rect)
			titre(valeur,rect.get_center().x,rect.get_center().y,14,S.CREME,rect.size.x-6)
		vue.draw_circle(p,21,Color("102c42ee"))
		for i in 8:
			var v=Vector2.RIGHT.rotated(i*PI/4)
			vue.draw_line(p+9*v,p+14*v,S.OR,4,true)
		vue.draw_circle(p,10,S.OR,true,-1,true)
		vue.draw_circle(p,5,Color("102c42"),true,-1,true)
		return
	if page=="main":
		bouton("fermer","Montrer ma main",x,y,198,true)
		return
	vue.draw_rect(Rect2(-vue.position/echelle,t/echelle),Color("061525c8"))
	var grand=aire.size.x>555
	var w=minf(aire.size.x-22,542 if grand else 338)
	var h=minf(aire.size.y-10,320 if grand else 476)
	vue.draw_style_box(S.boite(Color("0c2336"),19,S.OR,2,8),Rect2(x-w/2,y-h/2,w,h))
	var haut=y-h/2+29
	var bas=y+h/2-31
	titre({"vitesse":"Test de vitesse","menu":"Réglages","guide":"Comment jouer","nom":"Mon prénom","reset":"Recommencer l’histoire ?"}[page],x,haut,21,S.OR,w-14)
	if page=="menu":
		var items=[["sons","Sons",A.sons],["aide","Bulles d’aide",A.aide],["guide","Comment jouer",false],["nom","Changer mon prénom",false],["reset","Recommencer l’histoire",false]]
		if not duel and get_tree().has_group("masquage_ville"): items.append(["masquage","Masquer les maisons cachées",A.masquage])
		if duel and not duel.zoom and duel.apercus.is_empty():items.append(["main","Masquer ma main",false])
		items.append(["fps","Compteur FPS",A.afficher_fps])
		if test_disponible():items.append(["vitesse","Test de vitesse",false])
		var largeur=(w-42)/2 if grand else w-32
		for i in items.size():
			var it=items[i]
			var px=x+(i%2-.5)*(largeur+10) if grand else x
			var py=lerpf(haut,bas,(1.+(i/2 if grand else i))/(ceilf(items.size()/2.)+1 if grand else items.size()+1.))
			bouton(it[0],it[1]+("  ·  Oui" if it[2] else "  ·  Non") if it[0] in ["sons","aide","masquage","fps"] else it[1],px,py,largeur,it[2])
		bouton("fermer","Reprendre",x,bas,172,true)
	elif page=="vitesse":
		bouton("marche","En marchant · 2 tours",x,y-32,232,true)
		bouton("fixe","Comparer les réglages",x,y+32,232)
		bouton("menu","Retour",x,bas,144)
	elif page=="guide":
		var phrases=["Pose une énergie à chaque tour.","Touche une carte pour la lire et la jouer.","Deux éléments permettent une fusion.","Choisis tes attaquants, puis attaque.","En défense, associe bloqueur et attaquant.","Réduis les PV adverses à zéro pour gagner."]
		for i in phrases.size():titre(phrases[i],x,lerpf(haut+32,bas-34,i/5.),16,S.CREME,w-26)
		bouton("menu","Retour",x,bas,144)
	elif page=="nom":
		titre(erreur,x,y+43,14,S.OR,w-16)
		bouton("menu","Annuler",x-70,bas,128)
		bouton("ok","Valider",x+70,bas,128,true)
	else:
		titre("La progression de l’histoire et les cartes",x,y-26,17,S.CREME,w-26)
		titre("gagnées seront effacées.",x,y,17,S.CREME,w-26)
		titre("Tes decks libres seront conservés.",x,y+32,15,S.OR,w-26)
		bouton("menu","Annuler",x-73,bas,126,true)
		bouton("confirmer","Recommencer",x+66,bas,144)

func _input(e):
	if is_instance_valid(mesure):return
	if not vue.visible:return
	if page!="" and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		fermer()
		return
	if not e is InputEventScreenTouch or not e.pressed:return
	var p=vue.to_local(e.position)
	if page=="":
		if not gear.has_point(p):return
		get_viewport().set_input_as_handled()
		if duel and (duel.tenue or duel.doigt>=0):return
		if not duel:
			gestes=get_parent().commande
			gestes.libre(false)
		get_tree().paused=true
		page="menu"
		vue.queue_redraw()
		return
	for k in boutons:
		if boutons[k].has_point(p):
			get_viewport().set_input_as_handled()
			agir(k)
			return

func fermer():
	for n in cachees:
		if is_instance_valid(n):n.queue_free()
	cachees.clear()
	page=""
	champ.hide()
	get_tree().paused=false
	if is_instance_valid(gestes):gestes.libre(true)
	gestes=null
	vue.queue_redraw()

func agir(k):
	var s=get_tree().current_scene
	match k:
		"fermer":fermer()
		"vitesse":
			page="vitesse"
			vue.queue_redraw()
		"fixe","marche":
			if not test_disponible() or is_instance_valid(mesure):return
			fermer()
			mesure=preload("res://diagnostic/vitesse.gd").new()
			get_tree().root.add_child(mesure)
			mesure.demarrer.call_deferred(s,k=="marche")
		"fps":
			A.afficher_fps=not A.afficher_fps
			A.garder()
		"masquage":
			A.masquage=not A.masquage
			A.garder()
			get_tree().call_group("masquage_ville","activer",A.masquage)
		"sons":
			A.sons=not A.sons
			son()
			A.garder()
		"aide":
			A.aide=not A.aide
			A.garder()
		"main":
			for c in duel.R.j[0].main:
				if not duel.noeuds.has(c):continue
				var n=duel.noeuds[c]
				var masque=Sprite2D.new()
				masque.texture=A.dos(duel.mon_element)
				masque.scale=Vector2(204,288)/masque.texture.get_size()
				masque.z_index=5
				n.add_child(masque)
				cachees.append(masque)
			page="main"
		"menu","guide","reset":
			champ.hide()
			page=k
		"nom":
			erreur=""
			champ.text=s.prenom if "prenom" in s else A.prenom
			if OS.has_feature("web"):
				var val=JavaScriptBridge.eval("window.prompt('Ton prénom',"+JSON.stringify(champ.text)+")",true)
				if val is String:renommer(val)
			else:
				page="nom"
				champ.show()
				champ.grab_focus()
				champ.select_all()
		"ok":renommer(champ.text)
		"confirmer":
			fermer()
			A.prenom=""
			A.garder()
			var cfg=ConfigFile.new()
			cfg.set_value("ouverture","etape","parchemin")
			Livre.Collection.new().reprendre(cfg)
			get_window().disable_3d=false
			get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
			get_tree().scene_changed.connect(repartir,CONNECT_ONE_SHOT)
			get_tree().change_scene_to_file("res://histoire/ouverture.tscn")
	vue.queue_redraw()

func repartir():
	get_tree().current_scene.recommencer()

func renommer(val):
	var nom=val.strip_edges()
	if not RegEx.create_from_string("^[\\p{L}][\\p{L}\\p{M} ’'-]{0,15}$").search(nom):
		erreur="De 1 à 16 lettres"
		page="nom"
		champ.show()
		champ.grab_focus()
		vue.queue_redraw()
		return
	A.prenom=nom
	A.garder()
	appliquer_nom()
	agir("menu")

func appliquer_nom():
	var s=get_tree().current_scene
	if "prenom" in s and s.prenom!="" and A.prenom!="":
		s.prenom=A.prenom
		s.ui.nom=A.prenom
		s.dialogue.prenom=A.prenom

func test_disponible():
	return not OS.has_feature("web") and (OS.has_feature("testflight") or (OS.is_debug_build() and "--test-vitesse" in OS.get_cmdline_user_args())) and not duel and get_tree().has_group("masquage_ville")
