extends Node3D
signal lecon_du_mur

const DECALAGE_PORTE := Vector3(-9,0,34)
const FICHIER := "user://histoire.cfg"
const CONSEIL := ["rapport_1","rapport_2","rapport_3"]
var conseil
var rapport_fait := false
var second_rapport := false
var mission_finie := false
const ETAPES := ["promenade","depart_fort","matin","retrouvailles","porte_pluie","exercice","bilan_pluie","gain_pluie","epilogue","parchemin","ville","course","camera","objectif","question","saisie","reponse","retour","lecon","apres_mur","punition","trajet","salle","rangement","decouverte","carte_avva","invitation","lecon_pluie","apres_pluie","carte_pluie","marche","maison","enveloppe","lettre","lettre_suite","prospecteur","accueil","explication","remise","cristal","binome","rencontre","course_pont","presentation","passage","chemin","elementaire","combat","dissolution","victoire","gain","rapport","fin","termine"]
var amie
const PAYSAGE="res://route3d/sol_pays/paysage.scn"
var texte_scene=preload("res://histoire/replique.gd").new()
var chargement=false
var en_scene=false
var elementaire_gagne := false
var recompense
var binome := ""
var etape := ""
var mur_appris := false
var parchemin_pris := false
var pluie_apprise := false
var cristal_pris := false
const BULLES_SUD = ["accueil","explication","remise"]
@onready var prospecteur = $Sud/Prospecteur
@onready var lettre = $Sud/Lettre
@onready var marchande = $Marche/Marchande
var touche := false
var gouttes := AudioStreamPlayer.new()
var salle
var carte_avva

const Lecon = preload("res://duel/lecon.gd")
var lecon
var prenom := ""
var temps := 0.
var prochain := 0.
var depart_camera := 0.
var frappes := 0
var web
var conversation:=Camera3D.new()
var professeur := preload("res://histoire/professeur.gd").new()
var ui := preload("res://histoire/interface.gd").new()
var dialogue := preload("res://histoire/bulle.gd").new()
@onready var commandes = $Socle.cmd
@onready var heros = $Socle.heros
@onready var academie = $Academie

func _enter_tree():
	# Réserver la première sonnerie au geste du joueur.
	get_tree().set_meta("cloche_academie",true)

func _ready():
	$Socle.add_child(texte_scene)
	academie.get_node("Professeur").add_child(professeur)
	add_child(conversation)
	conversation.fov=43.
	conversation.near=.1
	var cloche := AudioStreamPlayer3D.new()
	cloche.stream=preload("res://histoire/cloche.wav")
	cloche.unit_size=8.
	cloche.max_distance=115.
	cloche.max_db=-3.
	academie.get_node("Cloche").add_child(cloche)
	academie.sonnerie=cloche
	gouttes.stream=preload("res://histoire/gouttes.wav")
	add_child(gouttes)
	dialogue.contact.connect(premier_contact,CONNECT_ONE_SHOT)
	ui.textes=professeur.texte
	prospecteur.texte=ui.textes
	ui.conseil.connect(suite_conseil)
	$Socle/Ecran.add_child(ui)
	ui.avance.connect(commencer)
	ui.ranger.connect(func(): passer("rangement"))
	ui.prendre.connect(prendre)
	ui.rejoue.connect(recommencer)
	ui.hesite.connect(func(oui):
		commandes.libre(not oui)
		dialogue.set_process_input(not oui))
	ui.saisie.connect(valider)
	dialogue.name="Dialogue"
	dialogue.commandes=commandes
	$Socle/Ecran.add_child(dialogue)
	dialogue.termine.connect(apres_dialogue)
	var cfg:=ConfigFile.new()
	var reprise:="parchemin"
	if cfg.load(FICHIER)==OK:
		reprise=cfg.get_value("ouverture","etape","parchemin")
		prenom=cfg.get_value("ouverture","prenom","")
		mur_appris=cfg.get_value("ouverture","mur_appris",false)
		parchemin_pris=cfg.get_value("ouverture","parchemin_eaux",false)
		pluie_apprise=cfg.get_value("ouverture","pluie_apprise",false)
		cristal_pris=cfg.get_value("ouverture","cristal_appel",false)
		elementaire_gagne=cfg.get_value("ouverture","elementaire_gagne",false)
		binome=cfg.get_value("ouverture","binome","")
		mission_finie=cfg.get_value("ouverture","rapport_fort",false)
		second_rapport=cfg.get_value("ouverture","eaux_claires",false) and not mission_finie
		if reprise=="promenade" and second_rapport:reprise="rapport"
		rapport_fait=cfg.get_value("ouverture","rapport_fait",false)
		if reprise in ["termine","epilogue"] and pluie_apprise:
			reprise="depart_fort"
		if reprise in ["fin","termine"] and not cfg.has_section_key("ouverture","matin_v28"):
			reprise="matin"
			rapport_fait=true
			elementaire_gagne=true
		if reprise in ["rangement","decouverte"]: reprise="salle"
		if reprise in ["invitation","lecon_pluie","apres_pluie","carte_pluie"]: reprise="binome"
		if reprise in ["chemin","elementaire","combat","dissolution","victoire","gain"]: reprise="passage"
		if reprise in CONSEIL: reprise="rapport_1"
		if reprise in ["binome","rencontre","course_pont","presentation","passage"]: precharger()
		if reprise not in ETAPES and reprise not in CONSEIL: reprise="parchemin"
		if reprise in ["question","saisie","reponse","apres_mur","lecon","punition","trajet","salle","carte_avva","invitation","lecon_pluie","apres_pluie","carte_pluie","marche"]:
			placer(academie.to_global(Vector3(0,1.81,-1.7)),academie.rotation.y)
			if prenom.is_empty() and reprise=="reponse": reprise="saisie"
		elif reprise in ["maison","enveloppe","lettre","lettre_suite","prospecteur"]:
			devant_maison()
		elif reprise in ["accueil","explication","remise","cristal"] or (reprise=="binome" and cristal_pris):
			placer(Vector3(52.4,0,15.4),PI)
		elif reprise=="binome":
			placer(academie.to_global(Vector3(0,1.81,-1.7)),academie.rotation.y)
		elif reprise in ["rencontre","course_pont","presentation","passage"]:
			placer(DECALAGE_PORTE+Vector3(7.7,0,48.6),PI)
		elif reprise=="rapport":
			placer(DECALAGE_PORTE+Vector3(7,0,50),0.)
		elif reprise in ["matin","retrouvailles"]:
			devant_maison()
		elif reprise in ["depart_fort","porte_pluie","exercice","bilan_pluie","gain_pluie","epilogue","termine"]:
			placer(DECALAGE_PORTE+Vector3(7.7,0,48.6),PI)
		elif reprise in CONSEIL:
			placer($HotelDeVille.to_global(Vector3(0,0,2.1)),$HotelDeVille.rotation.y)
	dialogue.prenom=prenom
	# Les enfants de la ville doivent avoir terminé leur initialisation.
	if reprise in ["salle","carte_avva"]:
		commandes.libre(false)
		ui.voile.show()
		await get_tree().process_frame
		installer_salle()
		if reprise=="carte_avva": ui.voile.hide()
	var retour=cfg.get_value("retour","porte","")
	if retour=="est":placer(Vector3(72.,.1,14.5),PI/2)
	elif retour=="ouest":placer(Vector3(-74.,.1,16.),-PI/2)
	elif retour=="sud" or reprise=="promenade":placer(Vector3(-2,0,82),0.)
	passer(reprise)

func premier_contact():
	if not touche:
		touche=true
		if etape=="apres_pluie": gouttes.play()

func placer(p:Vector3,angle:float):
	heros.position=p
	heros.velocity=Vector3.ZERO
	heros.reset_physics_interpolation()
	$Socle.sur=p
	$Socle.pas=p
	$Socle.cible=Vector3.ZERO
	commandes.yaw=angle
	commandes.pitch=.30
	$Socle.tourne=angle+PI

func passer(nouvelle:String):
	etape=nouvelle
	temps=0.
	var cfg:=ConfigFile.new()
	# Garder les gains du pays sans réimporter les portes ou excursions.
	if etape!="parchemin" and cfg.load(FICHIER)==OK:
		for section in ["retour","excursion"]:
			if cfg.has_section(section):cfg.erase_section(section)
	cfg.set_value("ouverture","rapport_fort",mission_finie)
	cfg.set_value("ouverture","etape",etape)
	cfg.set_value("ouverture","matin_v28",true)
	cfg.set_value("ouverture","prenom",prenom)
	cfg.set_value("ouverture","mur_appris",mur_appris)
	cfg.set_value("ouverture","parchemin_eaux",parchemin_pris)
	cfg.set_value("ouverture","carte_avva",parchemin_pris)
	cfg.set_value("ouverture","pluie_apprise",pluie_apprise)
	cfg.set_value("ouverture","cristal_appel",cristal_pris)
	cfg.set_value("ouverture","binome",binome)
	cfg.set_value("ouverture","elementaire_gagne",elementaire_gagne)
	cfg.set_value("ouverture","prospecteur",elementaire_gagne)
	cfg.set_value("ouverture","rapport_fait",rapport_fait)
	if cfg.save(FICHIER)!=OK: push_warning("Échec de sauvegarde de l’ouverture")
	commandes.libre(etape in ["promenade","ville","course","camera","objectif","retour","rangement","termine","marche","maison","prospecteur","binome","retrouvailles","chemin","rapport"])
	ui.nom=prenom
	ui.affiche(etape)
	ui.show()
	if etape in ["question","saisie","reponse","apres_mur","punition","invitation","apres_pluie"]:
		cadrer()   # avant d'afficher, sinon la première image montre le sol
		conversation.make_current()
	match etape:
		"ville":
			frappes=0
			frapper()
		"camera": depart_camera=commandes.geste_droit
		"objectif","retour": prochain=6.
		"question","reponse","apres_mur","punition","invitation","apres_pluie":
			if etape in ["punition","invitation"]: dialogue.confirmer(ui.textes[etape+"_bouton"])

			dialogue.propose(professeur,"")
			dialogue.ouvre(etape)
		"binome":
			preparer_amie()
			$Socle.cam.make_current()
			guider_porte()
		"rencontre","course_pont":
			preparer_amie()
			amie.regarder(heros.position)
			cadrer()
			conversation.make_current()
			dialogue.propose(amie,"")
			dialogue.ouvre(etape)
		"passage": partir()
		"saisie","presentation":
			var libelles:=ui.textes.duplicate()
			if etape=="presentation":
				preparer_amie()
				amie.regarder(heros.position)
				cadrer()
				conversation.make_current()
				libelles.prenom=ui.textes.son_prenom
				libelles.ok=ui.textes.partir
				ui.affiche("saisie")
				ui.message.text=libelles.prenom
				ui.bouton.text=libelles.ok
			ui.champ.placeholder_text=libelles.prenom
			if OS.has_feature("web"):
				ui.hide()
				web=load("res://histoire/prenom_web.gd").new()
				web.ouvrir(libelles,valider)
		"lecon": lancer_lecon()
		"rapport":
			installer_conseil()
			guider_rapport()
		"rapport_1": audience()
		"carte_pluie": apprendre(true)
		"marche","maison","prospecteur":
			$Socle.cam.make_current()
			guider_sud()
		"accueil","explication","remise":
			conversation.make_current()
			cadrer()
			if etape=="remise": dialogue.confirmer(ui.textes.remise_bouton)
			dialogue.propose(prospecteur,"")
			dialogue.ouvre(etape)
		"cristal":
			$Socle.cam.make_current()
			await montrer_carte("cristal",ui.textes.reception_cristal)
			passer("binome")
		"trajet": aller_bibliotheque()
		"salle": fondu(false)
		"rangement": salle.actif=true
		"carte_avva": montrer_parchemin()
		"fin","matin": lendemain()
		"retrouvailles":
			attendre_porte()
			ui.affiche("retrouvailles")
			commandes.libre(true)
			guider_matin()
		"porte_pluie","exercice","bilan_pluie","gain_pluie": sequence_pluie()
		"depart_fort","epilogue":
			$Socle.corps3d.show()
			if professeur.get_parent()==self:
				professeur.reparent(academie.get_node("Professeur"),false)
				professeur.position=Vector3.ZERO
			partir(true)

func frapper():
	academie.sonner()
	frappes+=1

func fondu(noir:bool):
	commandes.libre(false)
	ui.voile.modulate.a=0. if noir else 1.
	ui.voile.show()
	var anim:=create_tween()
	anim.tween_property(ui.voile,"modulate:a",1. if noir else 0.,.48)
	await anim.finished
	if not noir: ui.voile.hide()

func commencer():
	# La première frappe est déclenchée directement pendant le toucher.
	passer("ville")
	await fondu(false)
	commandes.libre(true)

func apres_dialogue(lieu):
	if lieu==amie and amie:
		match etape:
			"rencontre": passer("course_pont")
			"course_pont":
				# Une pensée du héros, sans la bulle qui désigne le binôme.
				commandes.libre(false)
				await texte_scene.dire(prenom,"(Elle est nouvelle à l'Académie… C'est quoi son nom, déjà ?)")
				passer("presentation")
		return
	if lieu==marchande and etape=="marche":
		passer("maison")
	elif lieu==prospecteur and etape in BULLES_SUD:
		match etape:
			"accueil": passer("explication")
			"explication": passer("remise")
			"remise":
				cristal_pris=true
				passer("cristal")
	if lieu==professeur:
		match etape:
			"question": passer("saisie")
			"reponse": passer("lecon")
			"apres_mur": apprendre()
			"punition": passer("trajet")
			"invitation": passer("binome")
			"apres_pluie": passer("carte_pluie")

func valider(entree:String):
	if etape in ["course","camera","objectif","retour","binome","retrouvailles","rapport","promenade"] and franchir_porte():return
	if etape not in ["saisie","presentation"]: return
	var valeur:=entree.strip_edges()
	var regle:=RegEx.create_from_string("^[\\p{L}][\\p{L}\\p{M} ’'-]{0,15}$")
	if not regle.search(valeur):
		ui.message.text=ui.textes.erreur
		return
	if web:
		web.fermer_champ()
		web=null
	if ui.champ.has_focus(): ui.champ.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()
	if etape=="presentation":
		binome=valeur
		passer("passage")
		return
	prenom=valeur
	dialogue.prenom=prenom
	ui.show()
	passer("reponse")

func lancer_lecon():
	await fondu(true)
	var f := get_window()
	var mode := f.content_scale_mode
	var aspect := f.content_scale_aspect
	var taille := f.content_scale_size
	var fps := Engine.max_fps
	var sans_3d := f.disable_3d
	var traitement := process_mode
	var couches := []
	for c in find_children("*","CanvasLayer",true,false):
		if c.visible:
			couches.append(c)
			c.hide()
	# La branche ville ne reçoit plus de toucher ni de mise à jour.
	process_mode=Node.PROCESS_MODE_DISABLED
	f.disable_3d=true
	var plateau := CanvasLayer.new()
	plateau.layer=50
	plateau.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(plateau)
	var pluie:=etape=="exercice"
	lecon=preload("res://duel/pluie.gd").new() if pluie else Lecon.new()
	lecon.guide=ui.textes.guide.merged(ui.textes.guide_pluie,true) if pluie else ui.textes.guide
	plateau.add_child(lecon)
	if etape=="lecon": lecon_du_mur.emit()
	await lecon.terminee
	lecon.set_process_input(false)
	var noir := ColorRect.new()
	plateau.add_child(noir)
	noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	noir.color=Color(0,0,0,0)
	var disparition := plateau.create_tween()
	disparition.tween_property(noir,"color:a",1.,.45)
	await disparition.finished
	# Déconnecter le redimensionnement du duel avant de rétablir la fenêtre.
	plateau.free()
	lecon=null
	f.content_scale_size=taille
	f.content_scale_aspect=aspect
	f.content_scale_mode=mode
	Engine.max_fps=fps
	f.disable_3d=sans_3d
	process_mode=traitement
	for c in couches: c.show()
	conversation.make_current()
	cadrer()
	await fondu(false)
	passer("bilan_pluie" if pluie else "apres_mur")

func apprendre(pluie:=false):
	commandes.libre(false)
	ui.hide()
	var carte := preload("res://histoire/apprentissage.gd").new()
	carte.cle="pluie" if pluie else "mur_eau"
	carte.guide=ui.textes.guide_pluie if pluie else ui.textes.guide
	$Socle/Ecran.add_child(carte)
	await carte.appris
	carte.queue_free()
	if pluie:
		pluie_apprise=true
		passer("depart_fort")
	else:
		mur_appris=true
		passer("punition")

func aller_bibliotheque():
	ui.affiche("")
	await fondu(true)
	ui.affiche("trajet")
	ui.voile.hide()
	installer_salle()
	await get_tree().create_timer(1.8).timeout
	passer("salle")

func installer_salle():
	salle=preload("res://histoire/bibliotheque.tscn").instantiate()
	add_child(salle)
	salle.trouvaille.connect(func(): passer("decouverte"))

func prendre():
	parchemin_pris=true
	passer("carte_avva")

func montrer_carte(cle:String,guide:Dictionary):
	ui.hide()
	recompense=preload("res://histoire/apprentissage.gd").new()
	recompense.cle=cle
	recompense.guide=guide
	if cle=="parchemin": carte_avva=recompense
	$Socle/Ecran.add_child(recompense)
	await recompense.appris
	recompense.queue_free()
	recompense=null
	carte_avva=null
	ui.show()

func montrer_parchemin():
	precharger()
	await montrer_carte("parchemin",ui.textes.trouvaille)
	ui.affiche("")
	salle.set_process(false)
	placer(Vector3(-.85,.05,1.5),.50-PI)
	salle.ombre.position=Vector3(-.72,.05,1.5)
	preparer_amie()
	amie.position=Vector3(0,.04,4.52)
	amie.regarder(heros.position)
	var papier=salle.rayons.cachette
	papier.position=Vector3(-.54,1.,1.95)
	papier.show()
	var porte=salle.rayons.porte()
	conversation.make_current()
	conversation.position=Vector3(-1.32,1.68,-1.35)
	conversation.look_at(Vector3(-.13,.77,3))
	await create_tween().tween_property(porte,"rotation:y",1.58,.22).finished
	var pas=create_tween()
	pas.tween_method(func(t):
		amie.position.z=lerpf(4.52,2.88,t)
		amie.Dessin.regler(amie.mat,"marche",sin(t*PI))
		amie.Dessin.regler(amie.mat,"pose",t),0.,1.,.72)
	await pas.finished
	await texte_scene.dire("Binôme","Laisse tes livres, on a une mission !")
	await texte_scene.dire("Binôme","Il se passe quelque chose à la carrière. On y va tout de suite !")
	amie.regarder(papier.position)
	await create_tween().tween_property(amie,"rotation:x",.16,.27).finished
	await texte_scene.dire("Binôme","C'est quoi, ça ?")
	await texte_scene.dire(prenom,"Je l'ai trouvé derrière une pile.")
	amie.rotation.x=0.
	amie.regarder(heros.position)
	await texte_scene.dire("Binôme","On se retrouve à la porte sud. Si tu arrives à me suivre !")
	await fondu(true)
	amie.position=DECALAGE_PORTE+Vector3(7,0,50.4)
	salle.quitter()
	salle=null
	await fondu(false)
	passer("binome")

func devant_maison():
	var facade: Vector3 = $Sud/ChezToi.global_basis.z.normalized()
	placer(lettre.global_position + facade * 1.35, $Sud/ChezToi.global_rotation.y + PI * .5)

func lendemain():
	en_scene=true
	if etape=="fin":await fondu(true)
	quitter_conseil()
	devant_maison()
	$Socle.cam.make_current()
	ui.affiche("matin")
	ui.voile.hide()
	await get_tree().create_timer(1.7).timeout
	ui.affiche("")
	await fondu(false)
	en_scene=false
	passer("retrouvailles")

func attendre_porte():
	preparer_amie()
	amie.position=DECALAGE_PORTE+Vector3(6.52,0,50.4)
	if professeur.get_parent()!=self:professeur.reparent(self,false)
	professeur.position=DECALAGE_PORTE+Vector3(8.15,0,50.4)
	professeur.rotation.y=PI
	amie.regarder(heros.position)

func guider_matin():
	amie.regarder(heros.position)
	var cible=DECALAGE_PORTE+Vector3(7.35,0,50.4)
	var d:Vector3=(prochain_point(heros.position,trajet(etape))-heros.position).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()
	if heros.position.distance_to(cible)<2.45:passer("porte_pluie")

func sequence_pluie():
	attendre_porte()
	placer(DECALAGE_PORTE+Vector3(7.7,0,48.6),PI)
	$Socle.corps3d.hide()
	amie.regarder(DECALAGE_PORTE+Vector3(7.35,0,49.25))
	cadrer()
	conversation.make_current()
	match etape:
		"porte_pluie":
			var lignes=ui.textes.passages.porte_pluie.lignes
			await texte_scene.dire(lignes[0][0],lignes[0][1])
			var groupe=Node3D.new()
			add_child(groupe)
			var t=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
			for i in 3:
				var eau=Node3D.new()
				groupe.add_child(eau)
				preload("res://histoire/goutte.gd").modeler(eau)
				eau.position=DECALAGE_PORTE+Vector3(6.65+.70*i,.04,49.55-.18*(i%2))
				eau.scale=Vector3(.48,.04,.48)
				t.tween_property(eau,"scale",Vector3.ONE*.41,.75).set_delay(i*.14)
				t.tween_property(eau,"position:y",.38,.75).set_delay(i*.14)
			gouttes.play()
			await t.finished
			await texte_scene.dire(lignes[1][0],lignes[1][1])
			passer("exercice")
			await get_tree().create_timer(.52).timeout
			groupe.queue_free()
		"exercice": lancer_lecon()
		"bilan_pluie":
			var l=ui.textes.passages.apres_pluie.lignes[0]
			await texte_scene.dire(l[0],l[1])
			passer("gain_pluie")
		"gain_pluie": apprendre(true)

func recommencer():
	chemins_guides.clear()
	if dialogue.ligne>=0: return
	quitter_conseil()
	mission_finie=false
	second_rapport=false
	rapport_fait=false
	elementaire_gagne=false
	binome=""
	cristal_pris=false
	pluie_apprise=false
	gouttes.stop()
	parchemin_pris=false
	mur_appris=false
	prenom=""
	dialogue.prenom=""
	placer($Socle.depart,-.62)
	passer("parchemin")

func cadrer():
	# Décaler la caméra dans la cour pour laisser les visages au-dessus du texte.
	var portrait:=get_viewport().get_visible_rect().size.aspect()<1.
	if etape in ["porte_pluie","exercice","bilan_pluie","gain_pluie"]:
		conversation.position=DECALAGE_PORTE+Vector3(7.35,1.85,43.3 if portrait else 46.05)
		conversation.look_at(DECALAGE_PORTE+Vector3(7.35,.76 if portrait else .31,50.2))
		return
	if conseil and conseil.visible:
		# Sous la ligne des épaules, dans l’axe de la travée centrale.
		conversation.global_position=$HotelDeVille.to_global(Vector3(0,.13,15.55 if portrait else 14.43))
		conversation.look_at($HotelDeVille.to_global(Vector3(0,4.17,4.3)))
		return
	if etape in ["rencontre","course_pont","presentation"]:
		var p:Vector3=amie.global_position
		var vers:Vector3=(heros.position-p).normalized().rotated(Vector3.UP,.76)
		conversation.global_position=p+vers*2.85+Vector3.UP*1.41
		conversation.look_at(p+Vector3(0,.84 if portrait else .97,0))
		return
	if etape in BULLES_SUD:
		var p:Vector3=prospecteur.global_position
		var face=$Sud/MaisonProspecteur.global_basis
		conversation.global_position=p+face*Vector3(-3.25 if portrait else -3.0,1.66,2.1)
		conversation.look_at(p+face*Vector3(0,1.22 if portrait else 1.03,.08 if portrait else -.05))
		return
	var pivot:Vector3=professeur.global_position
	var cote:float=1. if academie.to_local(heros.global_position).x<0. else -1.
	var axe:=Vector3(cote*.57,0,.82) if not portrait else Vector3(cote*.32,0,.95)
	conversation.global_position=pivot+academie.global_basis*axe*(5.6 if portrait else 3.7)+Vector3.UP*1.72
	conversation.look_at(pivot+Vector3.UP*(1.12 if portrait else .95))

func franchir_porte():
	if commandes.dir.length()<=.12 or heros.position.y>2.2:return false
	var direction=Vector3(commandes.dir.x,0,commandes.dir.y).rotated(Vector3.UP,commandes.yaw)
	var porte=""
	for nom in $Muraille.plan.portes:
		if nom=="sud" and etape!="promenade":continue
		var seuil=$Muraille.seuil(nom)
		var p=seuil.affine_inverse()*heros.position
		if absf(p.x)<2.4 and p.z>=-1.55 and p.z<0. and direction.dot(seuil.basis.z)>.1:
			porte=nom
			break
	if porte.is_empty():return false
	var cfg=ConfigFile.new()
	cfg.load(FICHIER)
	if porte=="sud" and (pluie_apprise or etape=="promenade"):
		cfg.set_value("ouverture","etape","libre_sud" if mission_finie else "route_fort")
	else:cfg.set_value("excursion","porte",porte)
	if cfg.save(FICHIER)!=OK:return false
	en_scene=true
	commandes.libre(false)
	get_tree().change_scene_to_file("res://route3d/voyage.tscn")
	return true

func _process(dt):
	if en_scene:
		if conseil and conseil.visible and conversation.current: cadrer()
		return
	if salle:
		if etape=="rangement" and salle.restantes.is_empty(): ui.hide()
		return
	if conversation.current and etape!="passage": cadrer()
	professeur.suivre(heros.global_position,dt)
	if dialogue.ligne>=0:
		ui.hide()
		return
	if etape in ["course","camera","objectif","retour","binome","retrouvailles","rapport","promenade"] and franchir_porte():return
	if etape not in ["saisie","presentation"] and not recompense: ui.show()
	temps+=dt
	match etape:
		"ville":
			if frappes<3 and temps>=frappes*1.35: frapper()
			if temps>=4.6: passer("course")
		"rapport": guider_rapport()
		"binome": guider_porte()
		"retrouvailles": guider_matin()
		"marche","maison","prospecteur": guider_sud()
		"course":
			if $Socle.course>.9 and $Socle.sprint: passer("camera")
		"camera":
			if absf(angle_difference(depart_camera,commandes.geste_droit))>.16: passer("objectif")
		"objectif","retour":
			var cible:=prochain_point(heros.global_position,trajet(etape))
			var d:Vector3=(cible-heros.global_position).rotated(Vector3.UP,-commandes.yaw)
			ui.direction=atan2(d.x,-d.z)
			ui.queue_redraw()
			if heros.global_position.distance_to(professeur.global_position)<2.05:
				if etape=="retour":
					passer("binome" if parchemin_pris else ("punition" if mur_appris else "lecon"))
				else: passer("question")
			elif temps>=prochain:
				frapper()
				prochain=temps+9.

func suite_conseil():
	match etape:
		"maison":
			if heros.global_position.distance_to(lettre.global_position)<1.9: passer("enveloppe")
		"enveloppe": passer("lettre")
		"lettre": passer("lettre_suite")
		"lettre_suite": passer("prospecteur")

# Chaque branche passe par les deux culées. On vise toujours le tronçon
# suivant et non la destination à vol d'oiseau.
var chemins_guides:Dictionary={}
func trajet(dest:String)->Array:
	if not chemins_guides.has(dest): chemins_guides[dest]=preparer_trajet(dest)
	return chemins_guides[dest]

func preparer_trajet(dest:String)->Array:
	var escalier:Array[Vector3]=[]
	for z in [-2,6,13,16,18.5]:
		escalier.append(academie.to_global(Vector3(0,1.8 if z<14 else 0.,z)))
	var nord:Array[Vector3]=[Vector3(26.8,0,-13),Vector3(20.3,0,-9.85),Vector3(8,0,-3.9),Vector3(4,0,-1.9),Vector3(4,0,2)]
	var rue:Array[Vector3]=[Vector3(3,0,10),Vector3(4,0,15.8),Vector3(6,0,24.4),Vector3(8,0,36),Vector3(7,0,47.5)]
	var sud:Array[Vector3]=[Vector3(4.9,0,55),Vector3(1.8,0,63),Vector3(-1,0,74),Vector3(-2,0,84.4)]
	# La bifurcation vers la porte sud est après le croisement du marché.
	var maison:Array[Vector3]=[lettre.global_position,Vector3(48,0,60),Vector3(43.3,0,58.7),Vector3(37.5,0,56.2),Vector3(31.5,0,52.9),Vector3(27.3,0,49),Vector3(23.5,0,45),Vector3(20,0,42.8)]
	var marche:Array[Vector3]=[Vector3(7,0,47.5),Vector3(20,0,42.8),Vector3(27.8,0,33),Vector3(33.2,0,29.6),Vector3(43,0,23),Vector3(49.5,0,23),Vector3(49.5,0,marchande.global_position.z),marchande.global_position-Vector3.RIGHT*1.35]
	match dest:
		"objectif","retour":
			nord.reverse()
			escalier.reverse()
			return [Vector3(-3,0,4),Vector3(0,0,4)]+nord+escalier+[professeur.global_position]
		"marche":
			return escalier+[Vector3(29,0,-9),Vector3(34,0,.4),Vector3(44,0,-1.5),Vector3(45.8,0,9),Vector3(47,0,15)]+marche.slice(4)
		"maison":
			marche.reverse()
			maison.reverse()
			return marche.slice(0,marche.size()-1)+maison.slice(1)
		"prospecteur":
			return maison+marche.slice(2,5)+[Vector3(47,0,15.4),prospecteur.global_position]
		"binome":
			if cristal_pris:
				var retour=marche.slice(0,5)
				retour.reverse()
				return [prospecteur.global_position,Vector3(47,0,15.4)]+retour+sud
		"retrouvailles": return maison+[marche[0]]+sud
		"rapport":
			sud.reverse()
			rue.reverse()
			return sud+rue+[Vector3(-1,0,7),Vector3(-5,0,2.7),Vector3(-6,0,-1.7),Vector3(-10,0,-3.6),$HotelDeVille.to_global(Vector3(0,0,5)), $HotelDeVille/Entree.global_position]
	return escalier+nord+rue+sud

func guider_sud():
	var p:Vector3=heros.global_position
	if etape=="prospecteur" and p.distance_to(prospecteur.global_position)<2.05:
		passer("accueil")
		return
	if etape=="maison":
		ui.bouton.visible=p.distance_to(lettre.global_position)<1.9
	var d:=(prochain_point(p,trajet(etape))-p).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()

var detour=preload("res://ville/detour.gd").new()

# Chercher le tronçon le plus proche, y compris si le joueur revient sur ses pas.
func prochain_point(p:Vector3,chemin:Array)->Vector3:
	p.y=0
	var distance:=INF
	var but:=chemin.back() as Vector3
	for i in range(1,chemin.size()):
		var b:Vector3=chemin[i]
		var a:Vector3=chemin[i-1]
		a.y=0
		b.y=0
		var q:=Geometry3D.get_closest_point_to_segment(p,a,b)
		if p.distance_squared_to(q)<distance:
			distance=p.distance_squared_to(q)
			but=q.move_toward(b,2.4)
			if q.distance_to(b)<.85 and i+1<chemin.size(): but=b.move_toward(chemin[i+1],1.6)
	if distance>4.: return detour.rejoindre(p,but)
	return but

func preparer_amie():
	if amie: return
	amie=preload("res://histoire/binome.gd").new()
	amie.texte=ui.textes.duplicate(true)
	amie.charger($Socle.corps)
	add_child(amie)
	amie.position=DECALAGE_PORTE+Vector3(7,0,50.4)

func guider_porte():
	amie.regarder(heros.position)
	var d:Vector3=(prochain_point(heros.position,trajet(etape))-heros.position).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()
	if heros.position.distance_to(amie.position)<2.12: passer("rencontre")

func partir(vers_fort:=false):
	precharger()
	en_scene=true
	preparer_amie()
	amie.rotation.y=0
	conversation.global_position=DECALAGE_PORTE+Vector3(7,2.1,44)
	conversation.look_at(DECALAGE_PORTE+Vector3(7,1.7,53))
	conversation.make_current()
	await $Sud.ouvrir()
	await fondu(true)
	if chargement:
		while ResourceLoader.load_threaded_get_status(PAYSAGE)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		var reserve=ResourceLoader.load_threaded_get(PAYSAGE)
		if reserve:get_tree().set_meta("paysage_sud",reserve)
	if vers_fort:
		var progression=ConfigFile.new()
		progression.load(FICHIER)
		progression.set_value("ouverture","etape","route_fort")
		progression.save(FICHIER)
	else:passer("chemin")
	get_tree().change_scene_to_file("res://route3d/voyage.tscn")

func precharger():
	if not chargement:
		chargement=ResourceLoader.load_threaded_request(PAYSAGE)==OK

func installer_conseil():
	if conseil: return
	conseil=preload("res://histoire/conseil.gd").new()
	conseil.texte=ui.textes
	$HotelDeVille.add_child(conseil)
	conseil.position=Vector3(.61,6.02,4.23)
	preparer_amie()
	amie.position=$HotelDeVille.to_global(Vector3(1.34,0,4.28))
	amie.show()
	amie.regarder(heros.position)

func quitter_conseil():
	if conseil:
		conseil.queue_free()
		conseil=null
	if amie:
		amie.queue_free()
		amie=null

func guider_rapport():
	amie.regarder(heros.position)
	var p:Vector3=heros.position
	var chemin:=trajet("rapport")
	var d:=(prochain_point(p,chemin)-p).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()
	if p.distance_to($HotelDeVille/Entree.global_position)<.92:
		passer("rapport_1")

func lever_tetes(angle:float):
	for mat in [$Socle.corps,amie.mat]:
		preload("res://shaders/dessin.gd").regler(mat,"regard_haut",angle)

func audience():
	en_scene=true
	installer_conseil()
	ui.affiche("")
	var hotel=$HotelDeVille
	var second=preload("res://histoire/conseil.gd").new()
	hotel.add_child(second)
	second.position=Vector3(-.61,6.02,4.23)
	placer(hotel.to_global(Vector3(-.42,0,12.0)),hotel.rotation.y)
	amie.position=hotel.to_global(Vector3(.42,0,12.0))
	amie.regarder(conseil.global_position)
	lever_tetes(.51)
	cadrer()
	conversation.make_current()
	if second_rapport:
		for ligne in ui.textes.fort.rapport:
			await texte_scene.dire(binome if ligne[0]=="Binôme" else ligne[0],ligne[1])
		await fondu(true)
		lever_tetes(0.)
		second.queue_free()
		quitter_conseil()
		placer(hotel.to_global(Vector3(0,0,6.)),hotel.rotation.y-PI/2)
		$Socle.cam.make_current()
		mission_finie=true
		second_rapport=false
		await fondu(false)
		en_scene=false
		passer("promenade")
		return
	var lignes=ui.textes.passages
	for id in ["rapport_1","rapport_2"]:
		await texte_scene.dire("Le Conseil",lignes[id].lignes[0][1])
	await texte_scene.dire(binome,"Oui. Pourquoi ?")
	for membre in [conseil,second]:
		membre.set_process(false)
		create_tween().tween_property(membre,"rotation:y",1.15 if membre==second else -1.15,.42)
	await get_tree().create_timer(1.05).timeout
	for membre in [conseil,second]: membre.set_process(true)
	await texte_scene.dire("Le Conseil","Et vous n'avez rien remarqué d'autre ?")
	lever_tetes(0.)
	amie.regarder(heros.position)
	$Socle.tourne=hotel.rotation.y+PI/2
	await get_tree().create_timer(.9).timeout
	amie.regarder(conseil.global_position)
	$Socle.tourne=hotel.rotation.y+PI
	await texte_scene.dire(binome,"Non, rien.")
	lever_tetes(.51)
	for ligne in lignes.rapport_3.lignes:
		await texte_scene.dire(ligne[0].replace("{nom}",prenom),ligne[1])
	await fondu(true)
	lever_tetes(0.)
	second.queue_free()
	conseil.hide()
	placer(hotel.to_global(Vector3(-.62,0,5.25)),hotel.rotation.y-PI/2)
	amie.position=hotel.to_global(Vector3(.7,0,5.25))
	amie.regarder(heros.position)
	conversation.position=hotel.to_global(Vector3(.08,1.56,8.35))
	conversation.look_at(hotel.to_global(Vector3(.05,.81,5.25)))
	await fondu(false)
	await texte_scene.dire(binome,"Pourquoi ils n'envoient pas des Sentinelles de la ville pour ce genre de mission ?")
	await texte_scene.dire(prenom,"…")
	rapport_fait=true
	en_scene=false
	passer("fin")
