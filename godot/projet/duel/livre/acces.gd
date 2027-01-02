extends CanvasLayer
# Superposition indépendante des scènes d’exploration de la v26.
const Collection=preload("collection.gd")
const Livre=preload("livre.gd")
const Style=preload("../style.gd")
var options=preload("reglages.gd").new()
var registre
var bouton=Node2D.new()
var zone=Rect2()
var ouvert
var derniere=""
var scene_id=0
var commande
var taille=Vector2.ZERO

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=86
	add_child(bouton)
	add_child(options)
	bouton.hide()
	bouton.draw.connect(dessiner)
	get_tree().scene_changed.connect(suivre)

func suivre():
	options.exploration=false
	var s=get_tree().current_scene
	if not s:return
	bouton.hide()
	derniere=""
	scene_id=0
	if not s.scene_file_path in ["res://histoire/ouverture.tscn","res://route3d/voyage.tscn","res://route3d/mission.tscn"]:return
	scene_id=s.get_instance_id()
	registre=Collection.new()
	options.appliquer_nom()
	# Traiter le toucher avant le joystick.
	get_tree().root.move_child.call_deferred(self,-1)

func _process(_dt):
	if not scene_id or ouvert or get_tree().paused:return
	var s=get_tree().current_scene
	if not is_instance_valid(s) or s.get_instance_id()!=scene_id:
		bouton.hide()
		return
	var route=s.scene_file_path.begins_with("res://route3d/")
	var etape=str(s.cfg.get_value("ouverture","etape","route")) if route else s.etape
	if derniere!=etape:
		derniere=etape
		var cfg=ConfigFile.new()
		if cfg.load(preload("res://comptes/profil.gd").dossier+"histoire.cfg")==OK:registre.reprendre(cfg)
	var libre=false
	if s.scene_file_path.ends_with("mission.tscn"):
		commande=s.cmd
		libre=s.actif and not s.en_transit
	elif route:
		commande=s.cmd
		libre=not s.arrive and not s.replique.visible and not (s.prolongement and s.prolongement.dialogue and s.prolongement.dialogue.visible)
	else:
		commande=s.commandes
		libre=etape in ["ville","objectif","retour","rangement","marche","maison","prospecteur","binome","retrouvailles","rapport","termine"] and not s.en_scene and s.dialogue.ligne<0 and s.ui.mode!="effacer" and not s.ui.voile.visible and not s.texte_scene.visible and not is_instance_valid(s.lecon)
	options.exploration=libre and commande.visible
	bouton.visible=libre and commande.visible and not registre.cartes.is_empty()
	var t=get_viewport().get_visible_rect().size
	if taille!=t:
		taille=t
		var rect=Livre.zone_sure(t)
		var unite=Livre.unite(t)
		zone=Rect2(rect.end.x-146*unite,rect.position.y+26*unite,88*unite,46*unite)
		bouton.queue_redraw()

func dessiner():
	bouton.draw_style_box(Style.boite(Color("102c42ed"),13,Style.OR,1,3),zone)
	Style.texte(bouton,"Livre",zone.get_center().x,zone.get_center().y,roundi(zone.size.y*.37),Style.CREME)

func _input(e):
	if get_tree().paused or ouvert or not bouton.visible or not e is InputEventScreenTouch or not e.pressed or not zone.has_point(e.position):return
	get_viewport().set_input_as_handled()
	commande.libre(false)
	bouton.hide()
	get_tree().paused=true
	ouvert=Livre.new(registre)
	add_child(ouvert)
	ouvert.ferme.connect(func(_d):
		ouvert.queue_free()
		ouvert=null
		get_tree().paused=false
		if is_instance_valid(commande):commande.libre(true))
