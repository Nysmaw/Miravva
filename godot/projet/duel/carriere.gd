extends "res://duel/lecon.gd"

const ENERGIE := "energie_eau"
const PETIT := "pel_eau"
const CARTES_GUIDEES := {
	"energie":ENERGIE, "prospecteur":"prospecteur", "deuxieme":ENERGIE,
	"mur":"mur_eau", "troisieme":ENERGIE, "cristal":"cristal",
	"creature":PETIT, "parchemin":"parchemin", "quatrieme":ENERGIE, "pluie":"pluie"
}
const SUITE := {
	"intro":"energie", "energie":"prospecteur", "prospecteur":"fin1",
	"pioche":"deuxieme", "deuxieme":"mur", "mur":"fin2",
	"troisieme":"cristal", "cristal":"creature", "creature":"fin3",
	"parchemin":"quatrieme", "quatrieme":"pluie", "pluie":"attaque"
}
var manche := 1
var averse := false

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
		for cle in ([ENERGIE,PETIT] if i else [ENERGIE,"prospecteur","mur_eau","cristal"]):
			j.main.append(Regles.Carte.new(cle))
		j.taille_main=j.main.size()
	for cle in [ENERGIE,ENERGIE,"parchemin","pluie",PETIT,PETIT,ENERGIE]:
		R.j[0].pioche.push_front(Regles.Carte.new(cle))
	R.j[1].pv=1
	pv_vus[1]=1.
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

# La pioche ne déclenche pas l'animation de pluie du duel normal.
func jeter(i:int,c,cible_sort):
	if c.cle=="pluie":
		averse=true
		await super(i,c,cible_sort)
		averse=false
		return
	var n:Carte=noeuds[c]
	n.aller(pos_message,.88,0,.25)
	await attendre(.65)
	noeuds.erase(c)
	n.queue_free()
	R.lancer(i,c)
	await montrer()

func montrer():
	if averse:
		effets.pluie(Rect2(0,0,W,H),"eau",1.5)
	await super()
	if averse: await attendre(.76)

func professeur():
	guider("")
	tour=1
	R.debut_tour(1,true)
	var autre:=R.j[1]
	if manche==1:
		var e:=autre.main[0]
		noeud(e,place[1].portrait)
		R.poser_energie(1,e)
		placer()
		await attendre(.65)
		var petit:=autre.main[0]
		await reveler(petit,"")
		await arriver(1,petit)
		await attendre(.45)
		apres_bloc()
	else:
		assaillants=[autre.plateau[0]]
		placer()
		await attendre(.55)
		guider("bloc",R.j[0].plateau[0])

func apres_bloc():
	manche+=1
	tour=0
	R.debut_tour(0)
	await montrer()
	etape({2:"pioche",3:"troisieme",4:"parchemin"}[manche])

func assaut():
	var c=attaquants.pop_back()
	guider("")
	var n:Carte=noeuds[c]
	n.z_index=45
	n.aller(place[1].portrait,n.scale.x,0,.32,Tween.TRANS_QUAD)
	# Une rotation peut annuler le tween, elle ne doit pas annuler le coup.
	await attendre(.32)
	effets.impact(place[1].portrait,"eau",1.2)
	R.frapper(0,c,[])
	await montrer()

func finir():
	await attendre(.65)
	terminee.emit()
