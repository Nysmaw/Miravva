extends Node2D

const Style=preload("style.gd")
const Carte=preload("carte.gd")
const Cartes=preload("cartes.gd")
const Duel=preload("duel.gd")
const ELEMENTS=["eau","feu","terre","air"]
const Livre=preload("livre/livre.gd")
const Collection=preload("livre/collection.gd")
var livre
var personnel={}
var choix=["eau","feu"]
var zones=[]
var chargement=false
var attente=[]
var total=0
var erreur=false
var requis={}
var taille:Vector2

func _ready():
	get_window().size_changed.connect(disposer)
	disposer()

func disposer():
	var f=get_window()
	f.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	f.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	f.content_scale_size=Vector2i(780,390) if f.size.x>f.size.y else Vector2i(390,660)
	taille=get_viewport_rect().size
	queue_redraw()

func _draw():
	if not is_processing_input():return
	draw_texture_rect(Duel.PLATEAU,Rect2(Vector2.ZERO,taille),false)
	draw_rect(Rect2(Vector2.ZERO,taille),Color("0b182cbb"))
	var large=taille.x>taille.y
	var w=minf(taille.x-28,640)
	var x=taille.x/2
	var y=taille.y/2
	var hit=44.*Livre.unite(taille)
	var hauteur=354 if large else 536
	draw_style_box(Style.boite(Color("112736f5"),22,Style.OR,2,9),Rect2(x-w/2,y-hauteur/2,w,hauteur))
	Style.texte(self,"M I R A V V A",x,y-hauteur/2+24,13,Style.OR)
	Style.texte(self,"Duel libre",x,y-hauteur/2+56,32,Style.CREME)
	zones.clear()
	for i in 2:
		var ligne=y-hauteur/2+96+i*(91 if large else 177)
		Style.texte(self,["Toi","Adversaire"][i]+"   ·   "+choix[i].capitalize(),x,ligne,17,Style.CREME)
		var cols=4 if large else 2
		var pas=(w-30)/cols
		for k in 4:
			var el=ELEMENTS[k]
			var col=Style.COULEURS[el]
			var centre=Vector2(x+(k%cols-(cols-1)*.5)*pas,ligne+40+floori(float(k)/cols)*64)
			var r=Rect2(centre-Vector2(pas/2-5,maxf(24,hit/2)),Vector2(pas-10,maxf(48,hit)))
			zones.append(r)
			var actif=el in Cartes.elements(choix[i])
			draw_style_box(Style.boite(col if actif else Color("203c4a"),12,col if actif else Color("42606c"),2),r)
			Style.symbole(self,el,centre-Vector2(39,0),12,Style.ENCRE if actif else col,3)
			Style.texte(self,el.capitalize(),centre.x+12,centre.y,19,Style.ENCRE if actif else Style.CREME)
	var bas=y+hauteur/2
	var r=Rect2(x+4,bas-51-maxf(23,hit/2),minf(213,w/2-14),maxf(46,hit))
	zones.append(r)
	draw_style_box(Style.boite(Style.OR,13),r)
	var titre="Réessayer" if erreur else "Lancer le duel"
	if chargement:titre="Cartes  %d / %d" % [requis.size(),total]
	Style.texte(self,titre,r.get_center().x,bas-51,19,Style.BOIS,r.size.x-6)
	var autre=Rect2(x-r.size.x-4,r.position.y,r.size.x,r.size.y)
	zones.append(autre)
	draw_style_box(Style.boite(Style.BOIS,13,Style.OR,1),autre)
	Style.texte(self,"Mes decks",autre.get_center().x,bas-51,18,Style.CREME)
	Style.texte(self,"Connexion interrompue" if erreur else "Choisis 1 ou 2 éléments par joueur   ·   40 cartes",x,bas-14,13,Style.CREME)

func _input(e):
	if livre or chargement or not e is InputEventScreenTouch or not e.pressed:return
	for k in zones.size():
		if not zones[k].has_point(e.position):continue
		get_viewport().set_input_as_handled()
		if k==9:
			livre=Livre.new(Collection.new(true))
			add_child(livre)
			livre.ferme.connect(fermer_livre)
		elif k==8:
			personnel={}
			lancer()
		else:
			var i=k>>2
			var el=ELEMENTS[k%4]
			var es=Cartes.elements(choix[i])
			if es.size()==2:choix[i]=es[1-es.find(el)] if el in es else el
			elif el!=choix[i]:choix[i]=Cartes.fusion(el,choix[i])
			queue_redraw()
		return

func fermer_livre(d):
	livre.queue_free()
	livre=null
	if not d.is_empty():
		personnel=d.cartes
		choix[0]=d.element
		lancer()

func lancer():
	chargement=true
	erreur=false
	requis.clear()
	var noms={}
	for i in 2:
		var el=choix[i]
		var deck=personnel if i==0 and personnel.size() else Cartes.deck(el)
		var formes=Cartes.elements(el).duplicate()
		if el in Cartes.PAIRES:
			formes.append(el)
			for k in Cartes.FORMES:
				if k!="drg" and deck.has(k):noms[k]=true
		for t in formes:
			if t!="eau" and deck.has("parchemin"):noms["parchemin_"+t]=true
			for forme in Cartes.FORMES:
				if not deck.has(forme):continue
				var cle=Carte.visuel(forme+"_"+t)
				if cle!="dos":noms[cle]=true
		for k in deck:
			if not k in ["prospecteur","cristal"] and Cartes.CARTES[k].type=="sort" and not k in Cartes.FORMES:noms[k]=true
	attente=noms.keys()
	total=attente.size()
	queue_redraw()
	if total==0:commencer.call_deferred()
	elif OS.has_feature("web"):
		for i in 4:charger()
	else:
		for k in noms:requis[k]=load("res://duel/illustrations/"+k+".webp")
		commencer.call_deferred()

var actifs=0
func charger():
	if attente.is_empty() or erreur:return
	var k=attente.pop_back()
	var req=HTTPRequest.new()
	add_child(req)
	actifs+=1
	req.timeout=25
	req.request_completed.connect(recu.bind(req,k))
	var base=JavaScriptBridge.eval("new URL('../godot/projet/duel/illustrations/',location.href).href")
	if req.request(base+k+".webp")!=OK:recu(-1,0,[],PackedByteArray(),req,k)

func recu(resultat,code,_entetes,donnees,req,k):
	actifs-=1
	req.queue_free()
	var image=Image.new()
	if resultat!=HTTPRequest.RESULT_SUCCESS or code!=200 or image.load_webp_from_buffer(donnees)!=OK:
		erreur=true
	else:
		if image.get_height()>640:
			image.resize(roundi(640.*image.get_width()/image.get_height()),640,Image.INTERPOLATE_LANCZOS)
		requis[k]=ImageTexture.create_from_image(image)
	queue_redraw()
	if erreur:
		if actifs==0:chargement=false
	elif requis.size()==total:commencer.call_deferred()
	else:charger()

func commencer():
	Carte.illustrations=requis
	get_window().size_changed.disconnect(disposer)
	set_process_input(false)
	queue_redraw()
	var partie=Duel.new()
	partie.personnel=personnel.duplicate()
	partie.mon_element=choix[0]
	partie.rival=choix[1]
	partie.libre_essai=true
	partie.retrait_main=82
	add_child(partie)

func _exit_tree():
	Carte.illustrations={}
