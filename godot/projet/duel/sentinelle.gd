extends "res://duel/hameau.gd"

var esprit=false
var guide:Dictionary
var exemple
var essai

func nouvelle_partie():
	afficher_aide=false
	var deck=HEROS.duplicate()
	if esprit:deck.pes=2
	R=Regles.new("eau","eau",graine,deck)
	# Quatre cartes, deux énergies déjà sur table de chaque côté.
	# La carte prêtée au héros reste hors de la pioche jusqu'à son tour.
	for i in 2:
		var j=Regles.Joueur.new()
		R.j[i]=j
		var cartes=HEROS if i else deck
		for k in cartes:
			for n in cartes[k]:
				var c=Regles.Carte.new(k)
				if k=="energie_eau" and n<2:j.energies.append(c)
				else:j.pioche.append(c)
		j.taille_main=4
		R.distribuer(j)
	exemple=Regles.Carte.new("sve")
	R.j[1].main.append(exemple)
	rival="eau"
	hud.element="eau"
	hud.adversaire=guide.nom
	hud.portrait=Carte.image_de("sve")
	hud.moi=preload("images/heros.png")
	R.debut_tour(0,true)
	passer("moi")

func tour_adverse() -> void:
	if not exemple:
		await super()
		return
	# Dire la phrase avant de lever la carte qui recouvre la bulle.
	message(guide.exemple,2.4)
	await attendre(2.4)
	await reveler(exemple,"")
	await jeter(1,exemple,null)
	exemple=null
	essai=Regles.Carte.new("sve")
	R.j[0].pioche.append(essai)

func finir_tour() -> void:
	if essai:return
	await super()
	if essai:message(guide.essai,1e8)

func halo_de(c,i:int)->Color:
	if essai:return Style.OR if c==essai else Color.TRANSPARENT
	return super(c,i)

func placer(duree:=.32)->void:
	super(duree)
	if essai and noeuds.has(essai) and tenue!=noeuds[essai]:
		var n=noeuds[essai]
		n.z_index=35
		n.aller(Vector2(W*.76,H-95.) if couche else Vector2(W-132.,H-181.),.61,0.,duree)

func boutons()->Array:
	return [] if essai else super()

func _appui(p:Vector2)->void:
	super(p)
	if essai and sous!=essai:sous=null

func toucher(c,p:Vector2)->void:
	if not essai:super(c,p)
	elif c==essai and etat=="moi":jouer(c)

func jouer(c,recycle:=false,option:Dictionary={})->void:
	if essai:
		if c!=essai or etat!="moi":return
		essai=null
		texte_message=""
	await super(c,recycle,option)
