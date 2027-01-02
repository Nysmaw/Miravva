extends "res://route3d/sol_pays/sud.gd"

const FICHIER="user://histoire.cfg"
var cfg=ConfigFile.new()
var replique=preload("res://histoire/replique.gd").new()
var goutte=Node3D.new()
var flaque:MeshInstance3D
var prospecteur
var plateau:CanvasLayer
var lecon
var carte
var partenaire="Binôme"
var textes
var centre:Vector3
var arrive=false
var sud
var exploration=false

func _ready():
	super()
	if DisplayServer.get_name()!="headless":preparer_rendu.call_deferred()
	if OS.has_feature("web"):
		ambiance=JavaScriptBridge.get_interface("paysageSonore")
		if ambiance:ambiance.pause(false)
	cfg.load(FICHIER)
	partenaire=cfg.get_value("ouverture","binome","Binôme")
	if partenaire.is_empty():partenaire="Binôme"
	textes=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json"))
	add_child(replique)
	var entree=cfg.get_value("excursion","porte","")
	if entree in ["est","ouest","sud"]:
		exploration=true
		if cfg.get_value("ouverture","eaux_claires",false):
			var cour=preload("res://route3d/cour.gd").new()
			add_child(cour)
			cour.installer(self)
		prolongement.dit=true
		goutte.free()
		var p=seuils[entree][0]
		var direction=seuils[entree][1]
		var q=p+direction*3.1
		amie.position=pos(q.x,q.y)
		corps3d.position=pos(p.x+direction.x*1.6,p.y+direction.y*1.6)
		cmd.yaw=atan2(-direction.x,direction.y)
		for a in [amie,corps3d]:a.rotation.y=cmd.yaw+PI
		trace.clear()
		cadrer()
		return
	var etape=cfg.get_value("ouverture","etape","")
	if etape in preload("res://route3d/detour.gd").ETAPES:
		detour=true
		goutte.free()
		prolongement.dit=true
		sud=preload("res://route3d/detour.gd").new()
		add_child(sud)
		sud.installer(self,etape)
		return
	centre=pos(69.,rails(69.))
	prospecteur=preload("res://ville/prospecteur.gd").new()
	add_child(prospecteur)
	prospecteur.position=pos(69.4,rails(68.)-3.5)
	prospecteur.rotation.y=-PI/2
	prospecteur.scale.y=.68
	add_child(goutte)
	preload("res://histoire/goutte.gd").modeler(goutte)
	goutte.rotation.y=PI/2
	goutte.position=centre
	goutte.hide()
	flaque=eau_sol(centre,1.42,.97)
	for i in 12:
		var x=61.+i*.93
		eau_sol(pos(x,rails(x)+sin(4.5*i)*1.69),.38+.17*cos(i),.3+.16*sin(i))

func eau_sol(p,rayon,largeur):
	var nappe=MeshInstance3D.new()
	nappe.mesh=SphereMesh.new()
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("498da1")
	mat.roughness=.18
	mat.metallic=.23
	nappe.material_override=mat
	nappe.scale=Vector3(rayon*2.,.09,largeur*2.)
	nappe.position=p+Vector3.UP*.021
	add_child(nappe)
	return nappe

func rentrer():
	var p=distance_sol(amie.position)
	if cmd.dir.length()<=.12:return false
	var d=Vector3(cmd.dir.x,0,cmd.dir.y).rotated(Vector3.UP,cmd.yaw)
	for porte in seuils:
		var delta=p-seuils[porte][0]
		var axe=seuils[porte][1]
		if delta.dot(axe)>1.55 or delta.dot(axe)<0. or absf(delta.cross(axe))>2.4:continue
		if distance_sol(d).dot(axe)>=-.1:continue
		cfg.load(FICHIER)
		if exploration:cfg.erase_section("excursion")
		elif detour and sud.retour() and not sud.libre():
			cfg.set_value("ouverture","etape","rapport")
		else:cfg.set_value("ouverture","etape","promenade" if detour else "binome")
		cfg.set_value("retour","porte",porte)
		if cfg.save(FICHIER)!=OK:return false
		if ambiance:ambiance.pause(true)
		set_process(false)
		get_tree().change_scene_to_file("res://histoire/ouverture.tscn")
		return true
	return false

func _process(dt):
	if not arrive and rentrer():return
	if exploration:
		super(dt)
		return
	if detour:
		if not arrive:
			super(dt)
			sud.suivre()
		return
	if arrive:
		temps+=dt
		if goutte.visible and goutte.scale.y>.999:goutte.position.y=centre.y+.91+.08*sin(temps*3.)
		return
	super(dt)
	if amie.position.distance_to(centre)<4.:
		arrive=true
		rencontre()

func cadrage(p,cible):
	cam.position=p
	cam.fov=49. if get_viewport().size.x>get_viewport().size.y else 69.
	cam.look_at(cible)

func rencontre():
	cmd.libre(false)
	prolongement.dialogue.hide()
	if ambiance:ambiance.pause(true)
	amie.position=pos(65.4,rails(65.4)+.74)
	corps3d.position=pos(65.7,rails(65.7)-.84)
	for acteur in [amie,corps3d]:acteur.rotation.y=PI/2
	for m in [amie.mat,corps]:
		m.set_shader_parameter("marche",0.)
		m.set_shader_parameter("course",0.)
	cadrer()
	cadrage(centre+Vector3(-6.3,2.4,-2.62),centre+Vector3(-.75,.48,.54))
	await replique.dire(partenaire,"Qu'est-ce qu'il se passe ici ?")
	cadrage(centre+Vector3(-3.6,1.95,.36),centre+Vector3(0,1.13,3.38))
	var t=create_tween().set_parallel()
	t.tween_property(prospecteur,"scale:y",1.,.36)
	t.tween_property(prospecteur,"position:z",centre.z+2.18,.48)
	await t.finished
	await replique.dire("Le prospecteur","Chut… Il est encore là.")
	cadrage(centre+Vector3(-4.3,1.64,-.83),centre+Vector3.UP*.84)
	var onde=create_tween().set_loops(4)
	onde.tween_property(flaque,"scale:x",2.44,.09)
	onde.tween_property(flaque,"scale:x",2.84,.09)
	await onde.finished
	goutte.scale=Vector3(.06,.01,.06)
	goutte.show()
	var eau=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	eau.tween_property(flaque,"scale",Vector3(.8,.07,.63),.87)
	eau.tween_property(goutte,"scale",Vector3.ONE,.87)
	eau.tween_method(func(u):goutte.position.y=centre.y+u*.91,0.,1.,.87)
	await eau.finished
	await replique.dire(partenaire,"Un élémentaire ?! Ici ?")
	await duel()
	var fin=create_tween().set_parallel()
	fin.tween_property(flaque,"scale",Vector3(2.84,.09,1.94),.64)
	fin.tween_property(goutte,"scale",Vector3(.8,.01,.8),.64)
	fin.tween_method(func(u):goutte.position.y=centre.y+u*.91,1.,0.,.64)
	await fin.finished
	goutte.hide()
	cadrage(centre+Vector3(-3.35,1.77,.25),prospecteur.position+Vector3.UP*1.12)
	await replique.dire("Le prospecteur","Cette pierre, tombée de l'élémentaire… Elle ressemble à celles qu'on utilise, nous, les prospecteurs.")
	await replique.dire("Le prospecteur","Les nôtres réagissent aux sources d'énergie, dans la nature. Mais toi, tu as invoqué un élémentaire avec…")
	var pierre=MeshInstance3D.new()
	pierre.mesh=PrismMesh.new()
	pierre.scale=Vector3(.108,.175,.1)
	var cristal=StandardMaterial3D.new()
	cristal.albedo_color=Color("40defc")
	pierre.material_override=cristal
	prospecteur.add_child(pierre)
	pierre.position=Vector3(.32,.89,.16)
	await create_tween().tween_property(pierre,"position",Vector3(.32,1.07,.42),.38).finished
	await replique.dire("Le prospecteur","Je te donne une des miennes. Elle t'aidera à trouver de l'énergie plus facilement.")
	for cle in ["prospecteur","cristal","pel_eau"]:
		carte=preload("res://histoire/apprentissage.gd").new()
		carte.cle=cle
		carte.guide={"titre":"Carte gagnée","deck":preload("res://duel/cartes.gd").CARTES[cle].nom,"apprendre":"Continuer"}
		plateau.add_child(carte)
		await carte.appris
		carte.queue_free()
	cfg.set_value("ouverture","etape","rapport_1")
	for cle in ["prospecteur","cristal_appel","elementaire_gagne"]:cfg.set_value("ouverture",cle,true)
	cfg.save(FICHIER)
	get_tree().change_scene_to_file("res://histoire/ouverture.tscn")

func duel():
	var f=get_window()
	var mode=f.content_scale_mode
	var aspect=f.content_scale_aspect
	var taille=f.content_scale_size
	var fps=Engine.max_fps
	f.disable_3d=true
	plateau=CanvasLayer.new()
	plateau.layer=50
	add_child(plateau)
	lecon=preload("res://duel/carriere.gd").new()
	lecon.guide=textes.guide.merged(textes.guide_combat,true)
	plateau.add_child(lecon)
	await lecon.terminee
	lecon.queue_free()
	await get_tree().process_frame
	lecon=null
	f.content_scale_size=taille
	f.content_scale_aspect=aspect
	f.content_scale_mode=mode
	Engine.max_fps=fps
	f.disable_3d=false

# Le moteur Compatibility spécialise les programmes au premier dessin.
# Même viewport, mêmes surfaces et textures, derrière le cache de démarrage.
func preparer_rendu():
	var cache=CanvasLayer.new()
	cache.layer=120
	add_child(cache)
	var noir=ColorRect.new()
	noir.color=Color.BLACK
	cache.add_child(noir)
	noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lot=Node3D.new()
	cam.add_child(lot)
	var vus={}
	for objet in find_children("*","MeshInstance3D",true,false):
		if not objet.mesh:continue
		for i in objet.mesh.get_surface_count():
			var mat=objet.get_active_material(i)
			if not mat:continue
			var cle=[mat.get_rid(),objet.mesh.surface_get_format(i) if objet.mesh is ArrayMesh else objet.mesh.get_class()]
			if vus.has(cle):continue
			var n=vus.size()
			vus[cle]=true
			var copie=MeshInstance3D.new()
			copie.mesh=objet.mesh
			copie.material_override=objet.material_override
			if objet.get_surface_override_material(i):
				copie.set_surface_override_material(i,mat)
			var boite=copie.get_aabb()
			var facteur=.045/maxf(.001,boite.size.length())
			copie.scale=Vector3.ONE*facteur
			copie.position=Vector3(n%10-4.5,(n/10)%10-4.5,-36)*.055-boite.get_center()*facteur
			lot.add_child(copie)
	for etiquette in find_children("*","Label3D",true,false):
		var exemple=etiquette.duplicate()
		exemple.position=Vector3(0,0,-2)
		exemple.scale=Vector3.ONE*.06
		lot.add_child(exemple)
	await RenderingServer.frame_post_draw
	lot.queue_free()
	cache.queue_free()
