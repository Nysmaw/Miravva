extends "res://duel/lecon.gd"

const ENERGIE := "energie_eau"
const PETIT := "pel_eau"
const CARTES_GUIDEES := {
	"energie":ENERGIE, "prospecteur":"prospecteur", "deuxieme":ENERGIE,
	"mur":"mur_eau", "troisieme":ENERGIE, "cristal":"cristal",
	"creature":PETIT, "parchemin":"parchemin", "quatrieme":ENERGIE
}
const SUITE := {
	"intro":"energie", "energie":"prospecteur", "prospecteur":"fin1",
	"pioche":"deuxieme", "deuxieme":"mur", "mur":"fin2",
	"troisieme":"cristal", "cristal":"creature", "creature":"fin3",
	"quatrieme":"parchemin", "parchemin":"attaque"
}
var manche := 1
var ennemi:Regles.Carte

func _ready():
	consigne_longue=true
	super()

func _taille():
	super()
	if couche:
		place[1].barre.size.x=258
		place[1].info.x=207
	else:
		place[0].energies.y=H-215
		place[0].pioche.y=H-215
		place[0].creatures.y-=15
		if R: placer(0)

func nouvelle_partie():
	retrait_main=74
	hud.portrait=Carte.image_de(PETIT)
	hud.moi=preload("images/heros.png")
	hud.adversaire=guide.adversaire
	hud.element="eau"
	R=Regles.new("eau","eau")
	for i in 2:
		var j:=R.j[i]
		j.pioche.clear()
		j.main.clear()
		for cle in ([] if i else [ENERGIE,"prospecteur","mur_eau"]):
			j.main.append(Regles.Carte.new(cle))
		j.taille_main=j.main.size()
	for cle in [ENERGIE,"parchemin",ENERGIE,ENERGIE,PETIT,PETIT,ENERGIE]:
		R.j[0].pioche.push_front(Regles.Carte.new(cle))
	ennemi=Regles.Carte.new(PETIT)
	R.j[1].plateau.append(ennemi)
	hud.vie_max_adverse=ennemi.mh
	pv_vus[1]=ennemi.h
	R.j[1].pv=ennemi.h
	R.debut_tour(0,true)
	guider("intro")
	placer(0)

func etape(id:String):
	if id=="attaque":
		guider(id,R.j[0].plateau[1])
	elif CARTES_GUIDEES.has(id):
		for c in R.j[0].main:
			if c.cle==CARTES_GUIDEES[id]:
				guider(id,c)
				return
		assert(false,"Carte absente : "+id)
	else:
		guider(id)

func boutons() -> Array:
	var b:Dictionary=super()[0]
	if phase in ["intro","pioche"]:
		b.t=guide.continuer
		b.actif=true
	elif phase=="fin3":
		b.actif=true
	elif phase in ["attaque","attaquer"]:
		b.t=guide.bouton_attaque
		b.actif=phase=="attaquer"
	return [b]

func _lache(p:Vector2,annule:bool):
	var valide:=not annule and bouton_en(debut)!="" and bouton_en(p)!=""
	if valide and phase in ["intro","pioche"]:
		etape(SUITE[phase])
	elif phase=="attaque" and not annule and sous==cible and noeuds[cible].contient(p):
		attaquants=[cible]
		guider("attaquer")
	elif valide and phase=="attaquer":
		assaut()
	else:
		if tenue and (p.y<60 or p.x<0 or p.x>W or (couche and p.x<230)):
			annule=true
		super(p,annule)

func poser():
	var carte:=cible
	var suite:String=SUITE[phase]
	guider("")
	passer("moi")
	if carte.m.type=="sort": en_vol=carte
	await jouer(carte)
	en_vol=null
	etape(suite)

func jeter(i:int,c,_cible_sort):
	var n:Carte=noeuds[c]
	n.aller(pos_message,.88,0,.25)
	await attendre(.65)
	noeuds.erase(c)
	n.queue_free()
	R.lancer(i,c)
	await montrer()

func montrer():
	pv_vus[1]=maxi(0,ennemi.h)
	R.j[1].pv=maxi(0,ennemi.h)
	if ennemi.h<=0:R.gagnant=0
	await super()

func professeur():
	guider("")
	tour=1
	R.debut_tour(1,true)
	if manche==1:
		await attendre(.35)
		apres_bloc()
	else:
		assaillants=[ennemi]
		placer()
		await attendre(.55)
		guider("bloc",R.j[0].plateau[0])

func apres_bloc():
	if manche==2:
		var pierre=Regles.Carte.new("cristal")
		var origine=noeuds[ennemi].position
		var n=noeud(pierre,origine)
		n.z_index=65
		n.aller(pos_message,.65,0,.32)
		effets.impact(origine,"eau",.8)
		await attendre(.58)
		R.recevoir(0,pierre)
		await montrer()
		await attendre(.25)
	manche+=1
	tour=0
	R.debut_tour(0)
	await montrer()
	etape({2:"pioche",3:"troisieme",4:"quatrieme"}[manche])

func assaut():
	var c=attaquants.pop_back()
	guider("")
	var n:Carte=noeuds[c]
	n.z_index=45
	var but=noeuds[ennemi].position
	n.aller(but,n.scale.x,0,.32,Tween.TRANS_QUAD)
	await attendre(.32)
	effets.impact(but,"eau",1.2)
	R.frapper(0,c,[ennemi])
	await montrer()

func finir():
	await attendre(.65)
	terminee.emit()
