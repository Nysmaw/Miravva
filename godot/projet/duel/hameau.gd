extends "res://duel/duel.gd"

signal resultat(victoire:bool)
const HEROS={"energie_eau":12,"mur":2,"parchemin":2,"prospecteur":2,"cristal":2,"pel":2,"pluie":2}
const ESPRIT={"energie_eau":12,"pes":6,"pel":6}
var graine=-1

static func partie(seed_duel=-1):
	var r=Regles.new("eau","eau",seed_duel,HEROS)
	var adversaire=Regles.Joueur.new()
	adversaire.maximum=10
	adversaire.pv=10
	r.j[1]=adversaire
	for cle in ESPRIT:
		for i in ESPRIT[cle]:adversaire.pioche.append(Regles.Carte.new(cle))
	r.distribuer(adversaire)
	while adversaire.taille_main>4 and (r.nb_energies(adversaire)<2 or r.nb_energies(adversaire)>5):
		r.reprendre(1)
	return r

func nouvelle_partie():
	afficher_aide=false
	R=partie(graine)
	rival="eau"
	hud.element="eau"
	hud.adversaire="Petit esprit"
	hud.portrait=Carte.image_de("pes_eau")
	hud.moi=preload("images/heros.png")
	pv_vus[1]=10.
	passer("debut")

func _taille():
	super()
	place[1].info.x=164 if couche else W-154
	retrait_main=69.
	if R:placer(0)

func garder():
	passer("attente")
	await attendre(.35)
	R.debut_tour(0,true)
	passer("moi")

func finir():
	etat="fin"
	texte_message=""
	await attendre(.8)
	resultat.emit(R.gagnant==0)
