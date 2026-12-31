extends Node3D
signal lecon_du_mur

const FICHIER := "user://histoire.cfg"
const CONSEIL := ["rapport_1","rapport_2","rapport_3"]
var conseil
var rapport_fait := false
var sentinelles_vues := false
const ETAPES := ["parchemin","ville","course","camera","objectif","question","saisie","reponse","retour","lecon","apres_mur","punition","trajet","salle","rangement","decouverte","carte_avva","invitation","lecon_pluie","apres_pluie","carte_pluie","marche","maison","enveloppe","lettre","lettre_suite","prospecteur","accueil","explication","remise","cristal","binome","rencontre","course_pont","presentation","passage","chemin","elementaire","combat","dissolution","victoire","gain","rapport","retour_carriere","sentinelles","fin","termine"]
var amie
var carriere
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
var lecon: Lecon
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
	dialogue.heros=heros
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
		if reprise in ["termine","fin"] and cristal_pris and binome.is_empty():
			reprise="binome"
		if reprise in ["termine","fin"] and not cristal_pris:
			reprise="marche" if pluie_apprise else "retour"
		if reprise in ["termine","fin"] and not elementaire_gagne: reprise="elementaire"
		if reprise in ["rangement","decouverte"]: reprise="salle"
		rapport_fait=cfg.get_value("ouverture","rapport_fait",false)
		if reprise in ["termine","fin"] and not rapport_fait: reprise="rapport"
		sentinelles_vues=cfg.get_value("ouverture","sentinelles_vues",false)
		if reprise in ["fin","termine"] and rapport_fait and not sentinelles_vues:
			reprise="retour_carriere"
		if reprise not in ETAPES and reprise not in CONSEIL: reprise="parchemin"
		if reprise in ["question","saisie","reponse","apres_mur","lecon","punition","trajet","salle","carte_avva","invitation","lecon_pluie","apres_pluie","carte_pluie","marche"]:
			placer(academie.to_global(Vector3(0,1.81,-1.7)),academie.rotation.y)
			if prenom.is_empty() and reprise=="reponse": reprise="saisie"
		elif reprise=="maison":
			placer($Marche.to_global(Vector3(-9.7,0,0)),1.1)
		elif reprise in ["enveloppe","lettre","lettre_suite","prospecteur"]:
			placer(Vector3(2.5,0,41),-PI/2 if reprise=="prospecteur" else PI/2)
		elif reprise in BULLES_SUD or reprise in ["cristal","binome"]:
			placer(Vector3(9.56,0,41),-PI/2)
		elif reprise in ["rencontre","course_pont","presentation","passage"]:
			placer(Vector3(7.7,0,48.6),PI)
		elif reprise in ["chemin","elementaire","combat","dissolution","victoire","gain"]:
			await get_tree().process_frame
			preparer_amie()
			installer_carriere()
			if reprise!="chemin":
				placer(Vector3(9,0,64),PI)
				amie.position=Vector3(9.12,0,66.55)
				amie.regarder(heros.position)
				if reprise in ["victoire","gain"]: carriere.liberer()
				$Socle.corps3d.hide()
		elif reprise in ["retour_carriere","sentinelles"]:
			await get_tree().process_frame
			preparer_amie()
			installer_carriere()
			carriere.liberer()
		elif reprise=="rapport":
			placer(Vector3(7,0,50),0.)
		elif reprise in ["fin","termine"] and sentinelles_vues:
			placer(Vector3(7,0,50),0.)
		elif reprise in CONSEIL or reprise in ["fin","termine"]:
			placer($HotelDeVille.to_global(Vector3(-.57,0,4.48)),$HotelDeVille.rotation.y)
	dialogue.prenom=prenom
	# Les enfants de la ville doivent avoir terminé leur initialisation.
	if reprise in ["salle","carte_avva"]:
		commandes.libre(false)
		ui.voile.show()
		await get_tree().process_frame
		installer_salle()
		if reprise=="carte_avva": ui.voile.hide()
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
	cfg.set_value("ouverture","etape",etape)
	cfg.set_value("ouverture","prenom",prenom)
	cfg.set_value("ouverture","mur_appris",mur_appris)
	cfg.set_value("ouverture","parchemin_eaux",parchemin_pris)
	cfg.set_value("ouverture","carte_avva",parchemin_pris)
	cfg.set_value("ouverture","pluie_apprise",pluie_apprise)
	cfg.set_value("ouverture","cristal_appel",cristal_pris)
	cfg.set_value("ouverture","binome",binome)
	cfg.set_value("ouverture","elementaire_gagne",elementaire_gagne)
	cfg.set_value("ouverture","rapport_fait",rapport_fait)
	cfg.set_value("ouverture","sentinelles_vues",sentinelles_vues)
	if cfg.save(FICHIER)!=OK: push_warning("Échec de sauvegarde de l’ouverture")
	commandes.libre(etape in ["ville","course","camera","objectif","retour","rangement","termine","marche","maison","prospecteur","binome","chemin","rapport","retour_carriere"])
	ui.nom=prenom
	ui.affiche(etape)
	ui.show()
	if etape in ["question","saisie","reponse","apres_mur","punition","invitation","apres_pluie"]:
		cadrer()   # avant d'afficher, sinon la première image montre le sol
		conversation.make_current()
		dialogue.professeur = professeur
	match etape:
		"ville":
			frappes=0
			frapper()
		"camera": depart_camera=commandes.geste_droit
		"objectif","retour": prochain=6.
		"question","reponse","apres_mur","punition","invitation","apres_pluie":
			if etape in ["punition","invitation"]: dialogue.confirmer(ui.textes[etape+"_bouton"])
			if etape=="apres_pluie" and touche: gouttes.play()
			dialogue.propose(professeur,"")
			dialogue.ouvre(etape)
		"binome":
			preparer_amie()
			$Socle.cam.make_current()
			guider_porte()
		"rencontre","course_pont","elementaire","victoire":
			preparer_amie()
			if etape in ["elementaire","victoire"]:
				$Socle.corps3d.hide()
				amie.visible=true
				amie.position=Vector3(9.12,0,66.55)
				amie.texte.passages[etape].lignes[0][0]=binome
				dialogue.confirmer(ui.textes.suite_carriere)
			amie.regarder(heros.position)
			dialogue.professeur=amie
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
		"lecon","lecon_pluie","combat": lancer_lecon()
		"dissolution":
			cadrer()
			conversation.make_current()
			await carriere.dissoudre()
			passer("victoire")
		"gain":
			cadrer()
			conversation.make_current()
			await montrer_carte("pel_eau",ui.textes.guide_gain)
			elementaire_gagne=true
			await fondu(true)
			carriere.quitter()
			carriere=null
			$Sud.fermer()
			$Socle.corps3d.show()
			dialogue.professeur=professeur
			placer(Vector3(7,0,50),0.)
			$Socle.cam.make_current()
			passer("rapport")
			await fondu(false)
			commandes.libre(true)
		"rapport":
			installer_conseil()
			guider_rapport()
		"rapport_1","rapport_2","rapport_3":
			installer_conseil()
			dialogue.professeur=conseil
			$Socle.corps3d.hide()
			cadrer()
			conversation.make_current()
			if etape=="rapport_3": dialogue.confirmer(ui.textes.conseil_ok)
			dialogue.propose(conseil,"")
			dialogue.ouvre(etape)
		"carte_pluie": apprendre(true)
		"marche","maison","prospecteur":
			$Socle.cam.make_current()
			guider_sud()
		"accueil","explication","remise":
			dialogue.professeur=prospecteur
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
		"sentinelles": jouer_retour()
		"fin": conclure()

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
	if conseil and lieu==conseil:
		if etape=="rapport_3":
			rapport_fait=true
			retourner_carriere()
		else:
			passer(CONSEIL[CONSEIL.find(etape)+1])
		return
	if lieu==amie and amie:
		match etape:
			"rencontre": passer("course_pont")
			"course_pont": passer("presentation")
			"elementaire": passer("combat")
			"victoire": passer("gain")
		return
	if lieu==marchande and etape=="marche":
		passer("maison")
	elif lieu==prospecteur and etape in BULLES_SUD:
		match etape:
			"accueil": passer("explication")
			"explication": passer("remise")
			"remise":
				cristal_pris=true
				dialogue.professeur=professeur
				passer("cristal")
	if lieu==professeur:
		match etape:
			"question": passer("saisie")
			"reponse": passer("lecon")
			"apres_mur": apprendre()
			"punition": passer("trajet")
			"invitation": passer("lecon_pluie")
			"apres_pluie": passer("carte_pluie")

func valider(entree:String):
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
	var combat:=etape=="combat"
	lecon=preload("res://duel/carriere.gd").new() if combat else Lecon.new()
	var pluie:=etape=="lecon_pluie"
	lecon.pluie=pluie
	lecon.guide=ui.textes.guide.merged(ui.textes.guide_pluie,true) if pluie else ui.textes.guide
	if combat: lecon.guide=ui.textes.guide.merged(ui.textes.guide_combat,true)
	plateau.add_child(lecon)
	if etape=="lecon": lecon_du_mur.emit()
	await lecon.terminee
	if pluie: touche=true # Le dernier geste a lancé le sort.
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
	passer("dissolution" if combat else ("apres_pluie" if pluie else "apres_mur"))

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
		passer("marche")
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
	await montrer_carte("parchemin",ui.textes.trouvaille)
	await fondu(true)
	salle.quitter()
	salle=null
	conversation.make_current()
	cadrer()
	await fondu(false)
	passer("invitation")

func conclure():
	ui.affiche("")
	await fondu(true)
	quitter_conseil()
	$Socle.corps3d.show()
	dialogue.professeur=professeur
	$Socle.cam.make_current()
	ui.affiche("fin")
	ui.voile.hide()
	await get_tree().create_timer(2.).timeout
	ui.affiche("")
	await fondu(false)
	passer("termine")

func recommencer():
	if dialogue.ligne>=0: return
	if carriere:
		carriere.quitter()
		carriere=null
		$Sud.fermer()
	quitter_conseil()
	rapport_fait=false
	sentinelles_vues=false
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
	if conseil:
		conversation.global_position=$HotelDeVille.to_global(Vector3(-.38 if portrait else -1.32,1.96,8.48 if portrait else 6.65))
		conversation.look_at($HotelDeVille.to_global(Vector3(-.06 if portrait else -1.38,1.49,2.8)))
		return
	if etape in ["rencontre","course_pont","presentation"]:
		var p:Vector3=amie.global_position
		var vers:Vector3=(heros.position-p).normalized().rotated(Vector3.UP,.76)
		conversation.global_position=p+vers*2.85+Vector3.UP*1.41
		conversation.look_at(p+Vector3(0,.84 if portrait else .97,0))
		return
	if carriere:
		conversation.global_position=Vector3(9.61 if portrait else 8.7,1.55,60.25)
		conversation.look_at(Vector3(9.6 if portrait else 8.87,.85,67))
		return
	if etape in BULLES_SUD:
		var p:Vector3=prospecteur.global_position
		conversation.global_position=p+Vector3(-2.1,1.66,-3.25 if portrait else -3.0)
		conversation.look_at(p+Vector3(-.08 if portrait else .05,1.22 if portrait else 1.03,0))
		return
	var pivot:Vector3=professeur.global_position
	var cote:float=1. if academie.to_local(heros.global_position).x<0. else -1.
	var axe:=Vector3(cote*.57,0,.82) if not portrait else Vector3(cote*.32,0,.95)
	conversation.global_position=pivot+academie.global_basis*axe*(5.6 if portrait else 3.7)+Vector3.UP*1.72
	conversation.look_at(pivot+Vector3.UP*(1.12 if portrait else .95))

func _process(dt):
	if salle:
		if etape=="rangement" and salle.restantes.is_empty(): ui.hide()
		return
	if conversation.current and etape!="passage": cadrer()
	if carriere:
		if heros.position.distance_to(carriere.ENTREE)<4.25:
			if etape=="chemin": passer("elementaire")
			elif etape=="retour_carriere": passer("sentinelles")
		return
	professeur.suivre(heros.global_position,dt)
	if dialogue.ligne>=0:
		ui.hide()
		return
	if etape not in ["saisie","presentation"] and not recompense: ui.show()
	temps+=dt
	match etape:
		"ville":
			if frappes<3 and temps>=frappes*1.35: frapper()
			if temps>=4.6: passer("course")
		"rapport": guider_rapport()
		"binome": guider_porte()
		"marche","maison","prospecteur": guider_sud()
		"course":
			if $Socle.course>.9 and $Socle.sprint: passer("camera")
		"camera":
			if absf(angle_difference(depart_camera,commandes.geste_droit))>.16: passer("objectif")
		"objectif","retour":
			var cible:Vector3=professeur.global_position
			var local:Vector3=academie.to_local(heros.global_position)
			if local.z>31.: cible=academie.to_global(Vector3(0,0,31))
			elif local.z>14.: cible=academie.to_global(Vector3(0,1.8,14))
			var d:Vector3=(cible-heros.global_position).rotated(Vector3.UP,-commandes.yaw)
			ui.direction=atan2(d.x,-d.z)
			ui.queue_redraw()
			if heros.global_position.distance_to(professeur.global_position)<2.05:
				if etape=="retour":
					passer("invitation" if parchemin_pris else ("punition" if mur_appris else "lecon"))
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

func guider_sud():
	var p:Vector3=heros.global_position
	var cible:Vector3=prospecteur.global_position
	if etape=="prospecteur":
		if p.distance_to(cible)<2.05:
			passer("accueil")
			return
	else:
		var chemin:Array[Vector3]=[]
		if etape=="marche":
			for z in [-2,10,20,32]:
				chemin.append(academie.to_global(Vector3(0,0,z)))
			chemin.append_array([Vector3(6,0,-3),Vector3(4,0,3.8),Vector3(5,0,9.8)])
		else:
			ui.bouton.visible=p.distance_to(lettre.global_position)<1.9
			chemin.append_array([lettre.global_position,Vector3(7,0,41),Vector3(6,0,26),Vector3(3.4,0,15),Vector3(2.5,0,10)])
		chemin.append_array([Vector3(10,0,10.1),$Marche.to_global(Vector3(-32.4,0,0)),$Marche.to_global(Vector3(-15,0,0)),marchande.global_position])
		if etape=="maison": chemin.reverse()
		cible=prochain_point(p,chemin)
	var d:Vector3=(cible-p).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()

# Chercher le tronçon le plus proche, y compris si le joueur revient sur ses pas.
func prochain_point(p:Vector3,chemin:Array[Vector3])->Vector3:
	p.y=0
	var distance:=INF
	var but:=chemin.back() as Vector3
	for i in range(1,chemin.size()):
		var b:=chemin[i]
		var q:=Geometry3D.get_closest_point_to_segment(p,chemin[i-1],b)
		if p.distance_squared_to(q)<distance:
			distance=p.distance_squared_to(q)
			but=q.move_toward(b,2.4)
			if q.distance_to(b)<.85 and i+1<chemin.size(): but=b.move_toward(chemin[i+1],1.6)
	return but

func preparer_amie():
	if amie: return
	amie=preload("res://histoire/binome.gd").new()
	amie.texte=ui.textes.duplicate(true)
	amie.charger($Socle.corps)
	add_child(amie)
	amie.position=Vector3(7,0,50.4)

func guider_porte():
	amie.regarder(heros.position)
	var d:Vector3=(amie.position-heros.position).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()
	if d.length()<2.12: passer("rencontre")

func partir():
	preparer_amie()
	amie.rotation.y=0
	conversation.global_position=Vector3(7,2.1,44)
	conversation.look_at(Vector3(7,1.7,53))
	conversation.make_current()
	await $Sud.ouvrir()
	await fondu(true)
	installer_carriere()
	await fondu(false)
	passer("chemin")

func installer_carriere():
	carriere=preload("res://histoire/carriere.tscn").instantiate()
	add_child(carriere)

func installer_conseil():
	if conseil: return
	conseil=preload("res://histoire/conseil.gd").new()
	conseil.texte=ui.textes
	$HotelDeVille.add_child(conseil)
	conseil.position=Vector3(-.57,.48,2.85)
	preparer_amie()
	amie.position=$HotelDeVille.to_global(Vector3(.61,.48,2.85))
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
	var chemin:Array[Vector3]=[Vector3(7,0,50),Vector3(7,0,35),Vector3(6,0,26),
		Vector3(3.4,0,15),Vector3(-1,0,7),Vector3(-5,0,2.7),Vector3(-6,0,-1.7),Vector3(-10,0,-3.6),
		$HotelDeVille.to_global(Vector3(-.57,0,4.5)),conseil.global_position]
	var d:=(prochain_point(p,chemin)-p).rotated(Vector3.UP,-commandes.yaw)
	ui.direction=atan2(d.x,-d.z)
	ui.queue_redraw()
	if p.distance_to(conseil.global_position)<1.85 and $HotelDeVille.to_local(p).z>2.42:
		passer("rapport_1")

# Après le rapport, ellipse jusqu'au pont. Le trajet reste jouable.
func retourner_carriere():
	await fondu(true)
	# Le binôme reste dans l'arbre et accompagne le héros jusqu'à la mine.
	conseil.queue_free()
	conseil=null
	$Socle.corps3d.show()
	dialogue.professeur=professeur
	preparer_amie()
	installer_carriere()
	carriere.liberer()
	passer("retour_carriere")
	await fondu(false)
	commandes.libre(true)

func jouer_retour():
	var film:=preload("res://histoire/retour_carriere.gd").new()
	add_child(film)
	var vue:=get_viewport()
	var sans_3d:=vue.disable_3d
	vue.disable_3d=true
	get_tree().paused=true
	film.lire()
	await film.termine
	vue.disable_3d=sans_3d
	get_tree().paused=false
	sentinelles_vues=true
	carriere.quitter()
	carriere=null
	$Sud.fermer()
	placer(Vector3(7,0,50),0.)
	passer("fin")
