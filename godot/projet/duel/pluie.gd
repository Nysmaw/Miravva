extends "res://duel/duel.gd"

signal terminee
var guide: Dictionary
var pluie_en_main: Regles.Carte
var gouttes := AudioStreamPlayer.new()

func _taille() -> void:
	doigt=-1
	sous=null
	tenue=null
	super()
	if couche:
		place[1].info.x=169
		retrait_main=70
	else:
		place[1].info.x=W-155
	if R:placer(0)

func nouvelle_partie() -> void:
	hud.portrait=preload("images/professeur.png")
	hud.moi=preload("images/heros.png")
	hud.adversaire=guide.professeur
	hud.element="eau"
	gouttes.stream=preload("res://histoire/gouttes.wav")
	add_child(gouttes)
	R=Regles.new("eau","eau")
	for j in R.j:
		j.pioche.clear()
		j.main.clear()
	var moi=R.j[0]
	for k in ["energie_eau","prospecteur","cristal","parchemin"]:
		moi.main.append(Regles.Carte.new(k))
	# Les recherches et le recyclage ne peuvent pas piocher la Pluie en avance.
	for k in ["mur_eau","pel_eau","energie_eau","pel_eau","energie_eau","energie_eau"]:
		moi.pioche.append(Regles.Carte.new(k))
	for i in 3:
		moi.energies.append(Regles.Carte.new("energie_eau"))
		var cible=Regles.Carte.new("pel_eau")
		cible.m=cible.m.duplicate()
		cible.m.nom="Élémentaire d’exercice"
		cible.m.h=1
		cible.neuve()
		R.j[1].plateau.append(cible)
	for k in ["mur_eau","pel_eau"]:
		var allie=Regles.Carte.new(k)
		allie.h-=1
		moi.plateau.append(allie)
	R.debut_tour(0,true)
	passer("moi")
	placer(0)

func attaquer() -> void:
	# Le professeur laisse passer l'attaque pour garder les trois cibles.
	var assaut=attaquants.duplicate()
	attaquants.clear()
	attaque_faite=true
	passer("attente")
	await resoudre(0,assaut.map(func(a):return [a,[]]))
	passer("moi")

func finir_tour() -> void:
	passer("attente")
	tour=1
	R.debut_tour(1,true)
	await attendre(.65)
	tour=0
	attaque_faite=true
	pluie_en_main=Regles.Carte.new("pluie")
	R.j[0].pioche.append(pluie_en_main)
	R.debut_tour(0)
	await montrer()
	passer("moi")
	message(guide.consigne,1e8)

func halo_de(c,i:int) -> Color:
	if pluie_en_main:return Style.OR if c==pluie_en_main else Color.TRANSPARENT
	return super(c,i)

func boutons() -> Array:
	if pluie_en_main and zoom==null:return []
	return super()

func _appui(p:Vector2) -> void:
	super(p)
	if pluie_en_main and sous!=pluie_en_main:sous=null

func toucher(c,p:Vector2) -> void:
	if not pluie_en_main:super(c,p)
	elif c==pluie_en_main and etat=="moi":jouer(c)

func jouer(c,recycle:=false,option:Dictionary={}) -> void:
	if not pluie_en_main:
		await super(c,recycle,option)
		return
	if c!=pluie_en_main or etat!="moi":return
	texte_message=""
	passer("attente")
	get_tree().create_timer(.55,false).timeout.connect(gouttes.play)
	await jeter(0,c,null)
	await attendre(.55)
	terminee.emit()
