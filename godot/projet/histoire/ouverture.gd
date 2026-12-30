extends Node3D
signal lecon_du_mur

const FICHIER := "user://histoire.cfg"
const ETAPES := ["parchemin","ville","course","camera","objectif","question","saisie","reponse","fin","termine"]
var etape := ""
var prenom := ""
var temps := 0.
var prochain := 0.
var depart_camera := 0.
var frappes := 0
var web
var conversation:=Camera3D.new()
var professeur := preload("res://histoire/professeur.gd").new()
var ui := preload("res://histoire/interface.gd").new()
var dialogue := preload("res://dialogue/dialogue.gd").new()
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
	ui.textes=professeur.texte
	$Socle/Ecran.add_child(ui)
	ui.avance.connect(commencer)
	ui.rejoue.connect(recommencer)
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
		if not reprise in ETAPES: reprise="parchemin"
		if reprise in ["question","saisie","reponse"]:
			placer(academie.to_global(Vector3(0,1.81,-1.7)),academie.rotation.y)
			if prenom.is_empty() and reprise=="reponse": reprise="saisie"
	dialogue.prenom=prenom
	passer(reprise)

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
	if cfg.save(FICHIER)!=OK: push_warning("Échec de sauvegarde de l’ouverture")
	commandes.libre(etape in ["ville","course","camera","objectif","termine"])
	ui.affiche(etape)
	ui.show()
	if etape in ["question","saisie","reponse"]:
		conversation.make_current()
		dialogue.mots.add_theme_constant_override("line_spacing",0)
	match etape:
		"ville":
			frappes=0
			frapper()
		"camera": depart_camera=commandes.yaw
		"objectif": prochain=6.
		"question","reponse":
			dialogue.propose(professeur,"")
			dialogue.ouvre(etape)
		"saisie":
			if OS.has_feature("web"):
				ui.hide()
				web=load("res://histoire/prenom_web.gd").new()
				web.ouvrir(ui.textes,valider)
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
	if lieu==professeur:
		passer("saisie" if etape=="question" else "fin")

func valider(entree:String):
	if etape!="saisie": return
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
	prenom=valeur
	dialogue.prenom=prenom
	ui.show()
	passer("reponse")

func conclure():
	ui.affiche("")
	await fondu(true)
	$Socle.cam.make_current()
	dialogue.mots.remove_theme_constant_override("line_spacing")
	ui.affiche("fin")
	ui.voile.hide()
	await get_tree().create_timer(2.).timeout
	placer($Socle.depart,-.62)
	ui.affiche("")
	await fondu(false)
	passer("termine")
	lecon_du_mur.emit()

func recommencer():
	if dialogue.ligne>=0: return
	prenom=""
	dialogue.prenom=""
	placer($Socle.depart,-.62)
	passer("parchemin")

func cadrer():
	# Décaler la caméra dans la cour pour laisser les visages au-dessus du texte.
	var portrait:=get_viewport().get_visible_rect().size.aspect()<1.
	var pivot:Vector3=professeur.global_position
	var cote:float=1. if academie.to_local(heros.global_position).x<0. else -1.
	var axe:=Vector3(cote*.57,0,.82) if not portrait else Vector3(cote*.32,0,.95)
	conversation.global_position=pivot+academie.global_basis*axe*(5.6 if portrait else 3.7)+Vector3.UP*1.72
	conversation.look_at(pivot+Vector3.UP*(1.12 if portrait else .95))

func _process(dt):
	if conversation.current: cadrer()
	professeur.suivre(heros.global_position,dt)
	if dialogue.ligne>=0:
		ui.hide()
		return
	if etape!="saisie": ui.show()
	temps+=dt
	match etape:
		"ville":
			if frappes<3 and temps>=frappes*1.35: frapper()
			if temps>=4.6: passer("course")
		"course":
			if $Socle.course>.9 and $Socle.sprint: passer("camera")
		"camera":
			if absf(angle_difference(depart_camera,commandes.yaw))>.16: passer("objectif")
		"objectif":
			var cible:Vector3=professeur.global_position
			var local:Vector3=academie.to_local(heros.global_position)
			if local.z>31.: cible=academie.to_global(Vector3(0,0,31))
			elif local.z>14.: cible=academie.to_global(Vector3(0,1.8,14))
			var d:Vector3=(cible-heros.global_position).rotated(Vector3.UP,-commandes.yaw)
			ui.direction=atan2(d.x,-d.z)
			ui.queue_redraw()
			if heros.global_position.distance_to(professeur.global_position)<2.05:
				passer("question")
			elif temps>=prochain:
				frapper()
				prochain=temps+9.
