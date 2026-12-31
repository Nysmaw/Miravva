extends "res://route3d/route.gd"

const FICHIER="user://histoire.cfg"
var cfg=ConfigFile.new()
var replique=preload("res://histoire/replique.gd").new()
var goutte=Node3D.new()
var flaque:MeshInstance3D
var prospecteur=preload("res://ville/prospecteur.gd").new()
var plateau:CanvasLayer
var lecon
var carte
var partenaire="Binôme"
var textes
var centre:Vector3
var arrive=false

func _ready():
	super()
	if OS.has_feature("web"):
		ambiance=JavaScriptBridge.get_interface("paysageSonore")
		if ambiance:ambiance.pause(false)
	cfg.load(FICHIER)
	partenaire=cfg.get_value("ouverture","binome","Binôme")
	textes=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json"))
	add_child(replique)
	centre=pos(69.,rails(69.))
	add_child(prospecteur)
	prospecteur.position=pos(69.4,rails(68.)-3.5)
	prospecteur.rotation.y=-PI/2
	prospecteur.scale.y=.68
	add_child(goutte)
	modeler_goutte()
	for s in [-1,1]:
		var oeil=MeshInstance3D.new()
		oeil.mesh=SphereMesh.new()
		oeil.scale=Vector3(.1,.24,.08)
		oeil.position=Vector3(.2*s,.04,-.566)
		goutte.add_child(oeil)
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

func _process(dt):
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
	await replique.dire("Prospecteur","Chut… Il est encore là.")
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
	await replique.dire("Prospecteur","Cette pierre, tombée de l'élémentaire… Elle ressemble à celles qu'on utilise, nous, les prospecteurs.")
	await replique.dire("Prospecteur","Les nôtres réagissent aux sources d'énergie, dans la nature. Mais toi, tu as invoqué un élémentaire avec…")
	var pierre=MeshInstance3D.new()
	pierre.mesh=PrismMesh.new()
	pierre.scale=Vector3(.108,.175,.1)
	var cristal=StandardMaterial3D.new()
	cristal.albedo_color=Color("40defc")
	pierre.material_override=cristal
	prospecteur.add_child(pierre)
	pierre.position=Vector3(.32,.89,.16)
	await create_tween().tween_property(pierre,"position",Vector3(.32,1.07,.42),.38).finished
	await replique.dire("Prospecteur","Prends-en une. Elle t'aidera à trouver de l'énergie.")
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

func modeler_goutte():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profil:=[Vector2(0,-.61),Vector2(.33,-.55),Vector2(.53,-.39),
		Vector2(.63,-.14),Vector2(.608,.1),Vector2(.52,.3),Vector2(.35,.52),
		Vector2(.17,.79),Vector2(.055,1.03),Vector2(0,1.25)]
	for i in profil.size()-1:
		for j in 28:
			for coin in [0,1,2,2,1,3]:
				var p:Vector2=profil[i+(coin>>1)]
				var a:float=TAU*(j+(coin&1))/28.
				st.set_color(Color("0758ce").lerp(Color("49daff"),(p.y+.6)/1.85))
				st.add_vertex(Vector3(p.x*sin(a),p.y,p.x*cos(a)))
	st.index()
	st.generate_normals(true)
	var corps:=MeshInstance3D.new()
	corps.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.21
	corps.material_override=mat
	goutte.add_child(corps)

