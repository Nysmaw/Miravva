extends Node2D
const Aspect=preload("aspect.gd")
var globe
signal ferme(deck)
const S=preload("../style.gd")
const C=preload("../cartes.gd")
const Carte=preload("../carte.gd")
const Collection=preload("collection.gd")
const Images=preload("images.gd")
const NUIT=Color("102c42")
const PAIN=Color("f7e5be")
const BRUN=Color("492c21")
const GOLD=Color("f4c872")
const BLEU=Color("206278")
const TYPES=["creature","sort","energie"]
const FILTRES=["Créatures","Sorts","Énergies"]
var stock
var cache=Images.new()
var W:float
var H:float
var page="cartes"
var filtre=""
var index=0
var selection=""
var formes=[]
var numero=0
var choix=[]
var boutons=[]
var champ=LineEdit.new()
var colonnes=[]
var zones=[[],[]]
var defile=[0.,0.]
var max_y=[0.,0.]
var doigt=-1
var debut=Vector2.ZERO
var origine=0.
var colonne=-1
var glisse=false
var note=""
var delai=0.

static func unite(t):
	if OS.has_feature("web"):
		return t.x/maxf(1,JavaScriptBridge.eval("window.innerWidth"))
	if OS.has_feature("ios"):return t.x*DisplayServer.screen_get_scale()/DisplayServer.window_get_size().x
	return maxf(1,minf(t.x/844,t.y/390))

static func zone_sure(t):
	var rect=Rect2(Vector2.ZERO,t)
	if OS.has_feature("web"):
		var marges=JSON.parse_string(JavaScriptBridge.eval("""(()=>{const n=document.createElement('div');n.style.cssText='position:fixed;visibility:hidden;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';document.body.appendChild(n);const s=getComputedStyle(n),a=['Top','Right','Bottom','Left'].map(k=>parseFloat(s['padding'+k])||0);n.remove();return JSON.stringify(a)})()"""))
		var u=unite(t)
		rect=rect.grow_individual(-u*marges[3],-u*marges[0],-u*marges[1],-u*marges[2])
	elif OS.has_feature("ios"):
		var r=DisplayServer.get_display_safe_area()
		var ratio=t/Vector2(DisplayServer.window_get_size())
		rect=Rect2(Vector2(r.position)*ratio,Vector2(r.size)*ratio)
	return rect

func _init(registre):
	stock=registre
	process_mode=Node.PROCESS_MODE_ALWAYS
	z_index=100
	if stock.essai:page="decks"

func _ready():
	add_child(cache)
	cache.disponible.connect(actualiser)
	for i in 2:
		var col=Control.new()
		col.clip_contents=true
		col.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(col)
		colonnes.append(col)
		col.draw.connect(contenu.bind(i))
	champ.max_length=20
	champ.alignment=HORIZONTAL_ALIGNMENT_CENTER
	champ.add_theme_font_size_override("font_size",19)
	champ.text_submitted.connect(func(_t):agir("valider_nom"))
	add_child(champ)
	champ.hide()
	get_viewport().size_changed.connect(disposer)
	disposer()

func disposer():
	var t=get_viewport_rect().size
	var r=zone_sure(t)
	var u=maxf(unite(t),minf(r.size.x/960,r.size.y/460))
	position=r.position
	scale=Vector2.ONE*u
	W=r.size.x/u
	H=r.size.y/u
	champ.size=Vector2(minf(W-36,390),48)
	champ.position=Vector2((W-champ.size.x)/2,H*.35)
	actualiser()

func actualiser():
	queue_redraw()
	for col in colonnes:col.queue_redraw()

func changer(p):
	page=p
	defile=[0.,0.]
	filtre=""
	note=""
	champ.visible=p=="nom"
	if champ.visible:
		champ.text=stock.decks[index].nom
		champ.grab_focus()
		champ.select_all()
	else:champ.release_focus()
	actualiser()

func texte(t,x,y,size_=16,col=BRUN,w=0.,alignement=.5):
	S.texte(self,t,x,y,size_,col,w,0,alignement)

func bouton(id,t,x,y,w,actif=false,h=44):
	var r=Rect2(x,y,w,h)
	draw_style_box(S.boite(GOLD if actif else NUIT,10,Color("c69c58"),1),r)
	texte(t,x+w/2,y+h/2,16,BRUN if actif else S.CREME,w-9)
	boutons.append([r,id])

func _draw():
	boutons.clear()
	cache.debut()
	for col in colonnes:col.hide()
	draw_rect(Rect2(-position/scale,get_viewport_rect().size/scale),Color("061827"))
	if page=="globe":
		bouton("retour","Retour",8,5,80)
		bouton("eau","Eau",W/2-39,5,78,true)
		bouton("fermer","Fermer",W-88,5,80)
		globe.position=Vector2(0,53)
		globe.size=Vector2(W,H-83)
		texte("Glisser pour tourner   ·   Pincer pour zoomer",W/2,H-16,14,GOLD,W-18)
		return
	if page=="dos":
		bouton("retour","Retour",8,5,80)
		texte("Dos de carte",W/2,27,19,GOLD,W-186)
		bouton("fermer","Fermer",W-88,5,80)
		var nx=4 if W>H else 2
		var dx=minf(178,W/nx)
		var dy=(H-85)/(8./nx)
		for j in 8:
			var k=Aspect.DOS[j]
			var a=Rect2(W/2+(j%nx-nx*.5)*dx+4,55+floori(j/float(nx))*dy,dx-8,dy-5)
			var sel=k==Aspect.choix
			draw_style_box(S.boite(GOLD if sel else NUIT,10,GOLD,1),a)
			var h=minf(a.size.y-34,a.size.x*1.1)
			var element_apercu=stock.decks[index].element if index<stock.decks.size() else "eau"
			draw_texture_rect(Aspect.dos(element_apercu,k),Rect2(a.get_center().x-h*.35,a.position.y+6,h*.7,h),false)
			texte("MIR" if k=="mir" else k.capitalize(),a.get_center().x,a.end.y-14,16,BRUN if sel else S.CREME)
			boutons.append([a,"dos:"+k])
		texte("Auto · Fusion à deux éléments, MIR sinon",W/2,H-16,15,GOLD,W-20)
		return
	if W<550 or W<H:
		bouton("globe","Carte d’Avva",W/2-92,H/2-90,184)
		bouton("aspect","Dos de carte",W/2-92,H/2+104,184)

		texte("Tourne ton téléphone",W/2,H/2,23,S.CREME)
		bouton("fermer","Fermer",W/2-55,H/2+40,110)
		return
	draw_style_box(S.boite(Color("6d432a"),16,GOLD,2),Rect2(5,55,W-10,H-61))
	for i in 2:
		var x=12+i*(W/2-12)
		draw_style_box(S.boite(PAIN,10,Color("e9c78e"),2),Rect2(x,59,W/2-12,H-72))
		for j in 15:
			draw_line(Vector2(W/2+(j+1)*(i*2-1),64),Vector2(W/2+(j+1)*(i*2-1),H-18),Color(.24,.11,.06,.17*(1-j/15.)),1)
	if page in ["cartes","decks","bloque"]:
		bouton("cartes","Mes cartes",13,6,123,page=="cartes")
		bouton("decks","Mes decks",142,6,119,page!="cartes")
		bouton("globe","Carte d’Avva",267,6,minf(153,W-385))
	else:
		bouton("retour","Retour",14,6,95)
		if page=="edition":
			var d=stock.decks[index]
			texte(d.nom,120,28,18,S.CREME,W-490,0)
			texte("%d / 40   ·   %d énergies"%[stock.total(d),stock.energies(d)],W-242,28,17,GOLD,206)
		else:texte({"detail":"Mes cartes","nouveau":"Nouveau deck","nom":"Renommer","supprimer":"Effacer un deck"}.get(page,""),W/2,28,20,GOLD)
	bouton("fermer","Fermer",W-111,6,98)
	match page:
		"cartes","edition":grille()
		"detail":detail()
		"decks":mes_decks()
		"options":options()
		"bloque":
			texte("Mes decks",W*.25,H*.45,26)
			bouton("aspect","Dos de carte",W*.25-94,H*.45+35,188)
			texte("Il te manque encore des cartes",W*.75,H*.46,18,BRUN,W*.44)
			texte("pour créer ton deck.",W*.75,H*.46+25,18)
		"nouveau":
			texte("Un ou deux éléments",W*.25,106,20,BRUN,W*.44)
			for i in 4:
				var el=C.ORDRE[i]
				bouton("el:"+el,el.capitalize(),W*.25+(i%2-1)*113+3,136+floori(i/2.)*52,107,el in choix)
			if choix.size():
				texte(element().capitalize(),W*.75,H*.47,26)
				bouton("creer","Créer",W*.75-78,H*.57,156,true)
		"nom","supprimer":
			draw_style_box(S.boite(PAIN,12,GOLD,2,6),Rect2(W/2-220,75,440,H-106))
			if page=="supprimer":texte("Effacer « "+stock.decks[index].nom+" » ?",W/2,H*.45,21,BRUN,406)
			bouton("decks","Annuler",W/2-158,H*.60,146)
			bouton("valider_"+page,"Effacer" if page=="supprimer" else "Enregistrer",W/2+12,H*.60,146,true)
	if stock.erreur:texte("Sauvegarde impossible",W/2,28,16,Color.SALMON)

func mes_decks():
	bouton("aspect","Dos de carte",W*.25-94,224,188)
	texte("Mes decks",W*.25,110,27)
	texte("%d sur 3"%stock.decks.size(),W*.25,146,17)
	if stock.decks.size()<3:bouton("nouveau","Créer un deck",W*.25-94,173,188,true)
	if stock.decks.is_empty():
		texte("Aucun deck enregistré",W*.75,H*.54,18,BRUN,W*.44)
		return
	for i in stock.decks.size():
		var d=stock.decks[i]
		var y=76+i*minf(67,(H-92)/3)
		var x=W/2+16
		bouton("ed:"+str(i),d.nom+"   "+str(stock.total(d))+"/40",x,y,W/2-130,i==index)
		bouton("opt:"+str(i),"Options",W-108,y,82)

func element():
	return choix[0] if choix.size()==1 else C.fusion(choix[0],choix[1])

func grille():
	var ed=page=="edition"
	var largeur=W/2-42 if ed else minf(390,W-60)
	for i in 3:
		var k=TYPES[i]
		bouton("filtre:"+k,FILTRES[i],22+i*largeur/3,67,largeur/3-5,filtre==k)
	if ed:
		var d=stock.decks[index]
		var n=stock.energies(d)
		var msg="Conseil · 15 à 20 énergies" if n<15 or n>20 else d.element.capitalize()
		texte(note if note else msg,W*.75,84,15,BRUN,W*.44)
		var w=W/2-44
		bouton("completer","Compléter",W/2+20,H-66,w*.51,true)
		if stock.essai and stock.jouable(d):bouton("jouer","Jouer",W/2+26+w*.51,H-66,w*.49-6,true)
		else:texte("Prêt" if stock.jouable(d) else "Incomplet",W*.75+w*.25,H-44,16,BRUN,w*.45)
	else:
		texte("Toutes les cartes" if stock.essai else "%d / %d découvertes"%[stock.cartes.size(),Collection.CHAPITRE.size()],W-26,88,16,BRUN,W*.35,1)
	for i in 2:
		var col=colonnes[i]
		col.position=Vector2(18+i*W/2,100 if ed and i else 117)
		col.size=Vector2(W/2-36,H-col.position.y-(72 if ed and i else 20))
		col.show()
		col.queue_redraw()

func donnees(i):
	if page=="edition" and i:return stock.decks[index].cartes.keys()
	var liste=stock.liste()
	if page=="edition":liste=liste.filter(func(k):return stock.limite(k,stock.decks[index].element)>0)
	if filtre!="":liste=liste.filter(func(k):return C.CARTES[k].type==filtre)
	if page=="cartes":
		var milieu=ceili(liste.size()/2.)
		return liste.slice(0,milieu) if not i else liste.slice(milieu)
	return liste

func connue(k):
	return stock.essai or k in stock.cartes or k=="energie_eau"

func miniature(k):
	if not stock.essai and (k in C.FORMES or k=="parchemin"):return k+"_eau"
	return k

func illustration(ci,k,r):
	var m=C.CARTES[k]
	if m.type=="energie":
		ci.draw_texture_rect(Carte._degrade(m.el),r,false)
		S.symbole(ci,m.el,r.get_center(),r.size.x*.29,Color.WHITE,3)
		return
	var img=cache.obtenir(k)
	ci.draw_texture_rect(img if img else preload("../images/dos.webp"),r,false)

func contenu(i):
	zones[i]=[]
	if not page in ["cartes","edition"]:return
	var col=colonnes[i]
	var liste=donnees(i)
	var ed=page=="edition"
	var nb=1 if ed else maxi(2,floori(col.size.x/89))
	var pas=col.size.x/nb
	var h=53 if ed else minf(157,pas*1.52)
	max_y[i]=maxf(0,ceili(float(liste.size())/nb)*h-col.size.y)
	defile[i]=clampf(defile[i],0,max_y[i])
	for j in liste.size():
		var y=floori(float(j)/nb)*h-defile[i]
		if y+h<=0 or y>=col.size.y:continue
		var k=liste[j]
		var x=pas*(j%nb)
		var m=C.CARTES[k]
		var r=Rect2(x+3,y+1,pas-7,h-4)
		var visible_=connue(k)
		var q="∞" if m.type=="energie" else str(1 if k=="drg" else 2)
		if ed:
			var d=stock.decks[index]
			var compte=d.cartes.get(k,0)
			col.draw_style_box(S.boite(NUIT if i else Color("f1d39c"),8,Color("c69758"),1),r)
			illustration(col,miniature(k),Rect2(x+7,y+3,32,45))
			var couleur=S.CREME if i else BRUN
			S.texte(col,m.nom,x+46,y+16,16,couleur,pas-104,0,0)
			var info=m.el.capitalize() if m.el!="" else "Neutre"
			if m.type!="energie":info+="  ·  "+str(m.cout)
			S.texte(col,info,x+46,y+34,13,GOLD if i else BRUN,pas-103,0,0)
			S.texte(col,("− "+str(compte) if i else "+ "+(str(compte)+"/"+q if q!="∞" else q)),pas-33,y+25,15,couleur,50)
		else:
			var a=Rect2(x+7,y+2,pas-14,h-29)
			col.draw_style_box(S.boite(NUIT,6,GOLD,1,2),a.grow(2))
			if visible_:
				illustration(col,miniature(k),a)
				col.draw_style_box(S.boite(NUIT,6,GOLD,1),Rect2(a.end.x-31,a.end.y-23,32,23))
				S.texte(col,"×"+q,a.end.x-15,a.end.y-12,14,GOLD)
				S.texte(col,m.nom,a.get_center().x,a.end.y+13,14,BRUN,pas-5)
			else:col.draw_texture_rect(preload("../images/dos.webp"),a,false)
		if visible_:zones[i].append([r,k])
	if max_y[i]>0:
		var l=col.size.y*col.size.y/(max_y[i]+col.size.y)
		col.draw_rect(Rect2(col.size.x-3,defile[i]/max_y[i]*(col.size.y-l),3,l),Color("ae7748"))

func detail():
	var k=formes[numero]
	var m=C.CARTES[k]
	var h=minf(H-111,(W/2-65)*1.42)
	var r=Rect2(W*.25-h*.35,70,h*.7,h)
	draw_style_box(S.boite(NUIT,9,GOLD,2,5),r.grow(4))
	illustration(self,k,r)
	texte(m.nom,W*.25,r.end.y+15,17,BRUN,W*.46)
	var x=W*.75
	var w=W/2-46
	var stats="Énergie" if m.type=="energie" else ("Coût "+str(m.cout) if k!="sei" else "Coût 2 Terre + X")
	if m.type=="creature":stats+="     ATQ "+str(m.a)+"     PV "+str(m.h)
	texte(stats,x,89,18,NUIT,w)
	var lignes=Carte.couper(C.texte(k).replace("🪨🪨","2 Terre"),16,w)
	var y=119
	for l in lignes:
		texte(l,x,y,16,BRUN,w)
		y+=20
	var lieu="Duel libre" if stock.essai else {"sve":"Fort sud · Sentinelle","pes":"Hameau sud","pluie":"Porte sud · Leçon de la Pluie","mur":"Académie · Leçon du Mur","parchemin":"Bibliothèque","prospecteur":"Carrière","cristal":"Carrière","pel":"Carrière","energie_eau":"Port-Écume"}.get(selection,"Chapitre 1")
	texte(lieu,x,H-92,15,BLEU,w)
	if formes.size()>1:
		bouton("prec","‹",W/2+19,H-68,54)
		texte(m.el.capitalize(),x,H-46,17,NUIT,w-120)
		bouton("suiv","›",W-74,H-68,54)

func options():
	var d=stock.decks[index]
	texte(d.nom,W*.25,H*.45,24,NUIT,W*.44)
	texte("%s   ·   %d / 40"%[d.element.capitalize(),stock.total(d)],W*.25,H*.45+34,17)
	for i in 3:
		if i==1 and stock.decks.size()==3:continue
		bouton(["nom","copier","supprimer"][i],["Renommer","Copier","Effacer"][i],W*.75-98,H*.53-74+i*52,196)

func ouvrir_carte(k):
	selection=k
	formes=[k]
	if k in C.FORMES or k=="parchemin":
		formes=stock.elements_permis().map(func(t):return k+"_"+t)
	numero=0
	page="detail"
	actualiser()

func agir(id):
	var valeur=id.get_slice(":",1)
	match id.get_slice(":",0):
		"globe":
			globe=preload("globe.gd").new()
			add_child(globe)
			changer("globe")
		"eau":globe.eau()
		"aspect":changer("dos")
		"dos":
			Aspect.choix=valeur
			Aspect.garder()
		"fermer":ferme.emit({})
		"retour":
			if page=="globe":
				globe.queue_free()
				globe=null
				changer("cartes")
			elif page=="dos":changer("decks" if stock.ouvert() else "bloque")
			elif page=="detail":
				page="cartes"
				actualiser()
			else:changer("decks")
		"cartes":changer("cartes")
		"decks":changer("decks" if stock.ouvert() else "bloque")
		"filtre":
			filtre="" if filtre==valeur else valeur
			defile[0]=0
			if page=="cartes":defile[1]=0
		"prec","suiv":numero=posmod(numero+(1 if id=="suiv" else -1),formes.size())
		"nouveau":
			choix=[]
			if stock.essai:changer("nouveau")
			else:
				index=stock.creer("eau")
				changer("edition")
		"el":
			if valeur in choix:choix.erase(valeur)
			elif choix.size()<2:choix.append(valeur)
			else:choix=[valeur]
		"creer":
			index=stock.creer(element())
			if index>=0:changer("edition")
		"ed","opt":
			index=int(valeur)
			changer("edition" if id.begins_with("ed:") else "options")
		"supprimer":changer(id)
		"nom":
			if OS.has_feature("web"):
				var nom=JavaScriptBridge.eval("window.prompt('Nom du deck',"+JSON.stringify(stock.decks[index].nom)+")",true)
				if nom is String:stock.renommer(index,nom)
				changer("decks")
			else:changer("nom")
		"copier":
			stock.copier(index)
			index=stock.decks.size()-1
			changer("decks")
		"valider_nom":
			stock.renommer(index,champ.text)
			changer("decks")
		"valider_supprimer":
			stock.effacer(index)
			index=0
			changer("decks")
		"completer":
			stock.completer(index)
			note=""
		"jouer":
			if stock.essai and stock.jouable(stock.decks[index]):ferme.emit(stock.decks[index].duplicate(true))
	actualiser()

func _process(dt):
	if note!="":
		delai-=dt
		if delai<=0:
			note=""
			queue_redraw()

func _input(e):
	if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		agir("fermer")
		return
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag):return
	var p=to_local(e.position)
	if globe and (globe.doigts.has(e.index) or p.y>=53 and doigt==-1):
		globe.geste(e,p-globe.position)
		get_viewport().set_input_as_handled()
		return
	if champ.visible and Rect2(champ.position,champ.size).has_point(p):return
	get_viewport().set_input_as_handled()
	if e is InputEventScreenTouch and e.pressed and doigt==-1:
		doigt=e.index
		debut=p
		glisse=false
		colonne=-1
		for i in 2:
			if colonnes[i].visible and colonnes[i].get_rect().has_point(p):
				colonne=i
				origine=defile[i]
		return
	if e.index!=doigt:return
	if p.distance_to(debut)>9:glisse=true
	if e is InputEventScreenDrag:
		if colonne>=0 and glisse:
			defile[colonne]=clampf(origine+debut.y-p.y,0,max_y[colonne])
			actualiser()
		return
	doigt=-1
	if e.canceled:return
	if glisse:
		if page=="detail" and abs(p.x-debut.x)>45:agir("suiv" if p.x<debut.x else "prec")
		return
	for b in boutons:
		if b[0].has_point(p) and b[0].has_point(debut):
			agir(b[1])
			return
	if colonne>=0:
		for item in zones[colonne]:
			if item[0].has_point(p-colonnes[colonne].position):
				if page=="cartes":ouvrir_carte(item[1])
				elif page=="edition":
					if not stock.changer(index,item[1],1 if colonne==0 else -1):
						note="Deck complet" if stock.total(stock.decks[index])==40 else "Limite atteinte"
						delai=1.5
					else:note=""
					actualiser()
				return
