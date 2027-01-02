extends CanvasLayer
const Style=preload("res://duel/style.gd")
const Duel=preload("res://duel/hameau.gd")
const PLACE=Vector2(-136.,125.)
var h
var mode=""
var menu=Node2D.new()
var boutons=[]
var action=""
var esprit=Node3D.new()
var nappe
var phase=0.
var duel
var recompense
var cour=preload("res://route3d/cour.gd").new()
const ETAPES=["route_fort","fourche","hameau","duel_esprit","gain_esprit","suite_fort","foret_sud","clairiere","fort_sud",
	"accueil_fort","duel_fort","defaite_fort","victoire_fort","gain_fort","nuit_fort","matin_fort","retour_foret","retour_fourche","retour_ville","libre_sud"]

func retour():
	return h.cfg.get_value("ouverture","eaux_claires",false)

func libre():
	return h.cfg.get_value("ouverture","rapport_fort",false)


func installer(route,etape):
	h=route
	layer=35
	add_child(menu)
	menu.draw.connect(dessiner)
	get_viewport().size_changed.connect(menu.queue_redraw)

	flaques()
	h.add_child(esprit)
	esprit.position=h.pos(PLACE.x,PLACE.y)
	esprit.hide()
	h.add_child(cour)
	cour.installer(h)
	mode=etape
	match mode:
		"route_fort","libre_sud":pass
		"accueil_fort","duel_fort","defaite_fort","victoire_fort","gain_fort","nuit_fort":
			arreter()
			au_feu.call_deferred(mode)
		"matin_fort":continuer(-135.,296.,2.96)
		"retour_foret":continuer(-13.8,218.,PI)
		"retour_fourche":continuer(h.axe(130.),140.,PI)
		"retour_ville":continuer(h.axe(130.),126.,PI)
		"suite_fort":continuer(-6.,136.,0.)
		"foret_sud":continuer(-13.8,218.,.8)
		"clairiere":continuer(-112.7,253.2,.95)
		"fort_sud":continuer(-134.,285.,0.)
		"hameau":entrer()
		"duel_esprit","gain_esprit":rencontre.call_deferred(true)
		_:fourche()
	cour.actualiser()

func gagne():
	return h.cfg.get_value("ouverture","petit_esprit_gagne",false)

func sauver(etape):
	mode=etape
	h.cfg.set_value("ouverture","etape",mode)
	if h.cfg.save(h.FICHIER)!=OK:push_error("Sauvegarde du hameau impossible")

func arreter():
	h.arrive=true
	h.cmd.libre(false)
	h.vitesse=0.
	h.demande=0.
	h.trace.clear()
	for m in [h.amie.mat,h.corps]:
		m.set_shader_parameter("marche",0.)
		m.set_shader_parameter("course",0.)

func replacer(x,s):
	h.amie.position=h.pos(x,s-.46)
	h.corps3d.position=h.pos(x+.3,s+.51)
	h.cmd.yaw=PI/2
	h.cmd.pitch=.19
	for a in [h.amie,h.corps3d]:a.rotation.y=-PI/2
	h.cam.fov=55.
	h.cadrer()

func continuer(x,b,angle):
	h.trace.clear()
	h.amie.position=h.pos(x,b)
	h.corps3d.position=h.pos(x+.7,b-.83)
	h.cmd.yaw=angle
	for a in [h.amie,h.corps3d]:a.rotation.y=angle+PI
	h.arrive=false
	h.cmd.libre(true)
	h.cadrer()

func suivre():
	var p=h.amie.position
	cour.actualiser()
	var profondeur=-p.z
	if mode=="hameau":
		if p.x> -8. and absf(p.z+130.)<5.:fourche()
		elif h.distance_sol(p).distance_to(PLACE)<4.4:rencontre()
		return
	if retour() or libre():
		# La décision de rentrer reste acquise après un détour et une reprise.
		if not gagne() and absf(p.x-h.axe(130.))<8. and absf(profondeur-130.)<4. and mode!="retour_ville":
			fourche()
		elif mode=="matin_fort" and profondeur<218.:sauver("retour_foret")
		elif mode=="retour_foret" and profondeur<140.:sauver("retour_fourche")
		elif mode=="retour_ville" and profondeur>141.:sauver("retour_fourche")
		elif mode=="retour_ville" and profondeur<112. and libre():sauver("libre_sud")
		return
	if h.distance_sol(p).distance_to(cour.CONTACT)<4.:
		au_feu("accueil_fort")
		return
	if mode=="route_fort" and absf(p.x-h.axe(130.))<8. and -p.z>=125. and -p.z<139.:
		arreter()
		replacer(h.axe(130.),130.)
		await h.replique.dire(h.partenaire,"Regarde, les mêmes flaques qu'à la carrière, alors qu'il n'a pas plu.")
		fourche()
	elif mode in ["suite_fort","foret_sud","clairiere","fort_sud"]:
		var b=-p.z
		if b<126. and b>110. and mode in ["fort_sud","foret_sud","clairiere"]:fourche()
		elif p.x< -9. and p.x> -140. and absf(b-h.sentier(p.x))<4.:fourche()
		elif b>=279. and p.x< -106. and mode!="fort_sud":sauver("fort_sud")
		elif b<276. and p.x< -107. and mode!="clairiere":sauver("clairiere")
		elif b>207. and p.x> -104. and mode!="foret_sud":sauver("foret_sud")
		elif b<201. and mode!="suite_fort":sauver("suite_fort")

func fourche():
	if (retour() or libre()) and gagne():
		sauver("retour_ville")
		continuer(h.axe(130.),126.,PI)
		return
	h.sentier_ouvert=false
	arreter()
	replacer(h.axe(130.),130.)
	sauver("fourche")
	var choix="Continuer la mission"
	if retour():choix=h.textes.fort.rentrer
	if libre():choix=h.textes.fort.ville
	proposer("La route du sud",[choix] if gagne() else [choix,"Visiter le hameau"])

func entrer():
	h.sentier_ouvert=true
	arreter()
	replacer(-10.,h.sentier(-10.))
	sauver("hameau")
	h.cmd.libre(true)
	h.arrive=false

func proposer(titre,choix):
	action=titre
	boutons=choix
	menu.queue_redraw()

func rect(i):
	var e=get_viewport().get_visible_rect().size
	var k=clampf(minf(e.x,e.y)/390.,.86,3.)
	var taille=Vector2(minf(326.*k,e.x*.85),58.*k)
	return Rect2(Vector2((e.x-taille.x)/2,e.y*.53+(i-.15)*72.*k),taille)

func dessiner():
	if boutons.is_empty():return
	var e=get_viewport().get_visible_rect().size
	var k=clampf(minf(e.x,e.y)/390.,.86,3.)
	menu.draw_rect(Rect2(Vector2.ZERO,e),Color("06162cce"))
	Style.texte(menu,action,e.x*.5,e.y*.38,roundi(31*k),Style.CREME,e.x*.9)
	for i in boutons.size():
		var b=rect(i)
		var or_actif=i==0
		menu.draw_style_box(Style.boite(Style.OR if or_actif else Color("123448"),roundi(13*k),Color("ffe1a3"),2),b)
		Style.texte(menu,boutons[i],b.get_center().x,b.get_center().y,roundi(20*k),Style.ENCRE if or_actif else Style.CREME,b.size.x-20)

func _input(e):
	if boutons.is_empty() or not e is InputEventScreenTouch:return
	get_viewport().set_input_as_handled()
	if not e.pressed:return
	for i in boutons.size():
		if not rect(i).has_point(e.position):continue
		var choix=boutons[i]
		boutons=[]
		menu.queue_redraw()
		if choix==h.textes.fort.rentrer or choix==h.textes.fort.ville:
			sauver("retour_ville")
			continuer(h.axe(130.),126.,PI)
			return
		match choix:
			"Visiter le hameau":entrer()
			"Continuer la mission":
				sauver("suite_fort")
				continuer(h.axe(130.),130.,0.)
			"Recommencer":combattre(mode=="defaite_fort")
			_:
				esprit.hide()
				esprit.position=h.pos(PLACE.x,PLACE.y)
				nappe.scale=Vector3.ONE
				nappe.show()
				fourche()
		return

func rencontre(reprise=false):
	arreter()
	h.cfg.set_value("ouverture","hameau_visite",true)
	var gain=mode=="gain_esprit"
	sauver("gain_esprit" if gain else "duel_esprit")
	replacer(-133.,125.)
	var p=esprit.position
	h.cadrage(p+Vector3(3.35,1.42,1.45),p+Vector3(0,.64,0))
	if gain:
		attribuer()
		return
	modeler()
	esprit.show()
	esprit.scale=Vector3.ONE*.01
	var t=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(nappe,"scale",Vector3(.09,.09,.09),.95)
	t.tween_property(esprit,"scale",Vector3.ONE,1.)
	t.tween_property(esprit,"position:y",p.y+.74,1.)
	await t.finished
	nappe.hide()
	if not reprise:await h.replique.dire(h.partenaire,"Encore un ? Il est tout petit…")
	combattre()

func combattre(fort=false):
	if fort:sauver("duel_fort")
	if h.ambiance:h.ambiance.pause(true)
	var f=get_window()
	var taille=f.content_scale_size
	var aspect=f.content_scale_aspect
	var echelle=f.content_scale_mode
	var fps=Engine.max_fps
	f.disable_3d=true
	if fort:
		duel=preload("res://duel/sentinelle.gd").new()
		duel.esprit=gagne()
		duel.guide=h.textes.fort
	else:duel=Duel.new()
	add_child(duel)
	var victoire=await duel.resultat
	duel.set_process_input(false)
	duel.queue_free()
	await get_tree().process_frame
	duel=null
	f.content_scale_size=taille
	f.content_scale_aspect=aspect
	f.content_scale_mode=echelle
	f.disable_3d=false
	Engine.max_fps=fps
	if h.ambiance:h.ambiance.pause(false)
	if fort:
		au_feu("victoire_fort" if victoire else "defaite_fort")
		return
	if not victoire:
		proposer("Défaite",["Recommencer","Quitter le hameau"])
		return
	sauver("gain_esprit")
	nappe.show()
	var t=create_tween().set_parallel()
	t.tween_property(esprit,"position:y",nappe.position.y,.72)
	t.tween_property(esprit,"scale",Vector3.ONE*.01,.72)
	t.tween_property(nappe,"scale",Vector3.ONE,.72)
	await t.finished
	esprit.hide()
	await get_tree().create_timer(.5).timeout
	attribuer()

func attribuer():
	recompense=preload("res://histoire/apprentissage.gd").new()
	recompense.cle="pes_eau"
	recompense.guide={"titre":"Carte gagnée","deck":"Petit esprit × 2","apprendre":"Continuer"}
	add_child(recompense)
	await recompense.appris
	recompense.queue_free()
	h.cfg.set_value("ouverture","petit_esprit_gagne",true)
	fourche()

func flaques():
	var lot=h.Lot.new()
	for i in 26:
		var x=-5.-i*2.39
		var s=h.sentier(x)+.57*sin(7.*i)
		onde(lot,x,s,.71+.41*cos(i*1.52),.48+.23*sin(i*2.3))
		onde(lot,x+.67,s-.55,.24,.18)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	lot.installer(h,mat)
	lot=h.Lot.new()
	var p=h.pos(PLACE.x,PLACE.y)
	onde(lot,p.x,-p.z,1.32,.94)
	for i in lot.pts.size():lot.pts[i]-=p
	lot.installer(h,mat)
	nappe=h.get_child(-1)
	nappe.position=p

func onde(lot,x,s,rx,rz):
	var p=h.pos(x,s)+Vector3.UP*.048
	for i in 28:
		var pts=[]
		for j in [i,i+1]:
			var a=j*TAU/28.
			var facteur=1.+.13*cos(3*a+x)+.07*sin(5*a)
			pts.append(h.pos(x+cos(a)*rx*facteur,s+sin(a)*rz*facteur)+Vector3.UP*.044)
		var a=pts[0]
		var b=pts[1]
		var u=p.lerp(a,.94)
		var v=p.lerp(b,.94)
		lot.quad(p,u,v,p,Color(.25,.62,.75).lerp(Color(.61,.85,.92),.5+.45*cos(i*TAU/28.)))
		lot.quad(u,a,b,v,Color("d4f6ef") if i%12<4 else Color("507f89"))

func modeler():
	if esprit.get_child_count():return
	var lot=h.Lot.new()
	for j in 7:
		var avant=[]
		for i in 23:
			var u=i/22.
			var a=j*TAU/7.+u*4.
			var p=Vector3(.25*sin(5.*u)*u,.91*u,0)+Vector3(cos(a),0,sin(a))*.2*(1.-u)
			var v=Vector3(-sin(a),0,cos(a))*.106*(1.-u)
			if i:lot.quad(avant[0],avant[1],p+v,p-v,Color("bfffff").lerp(Color("1473ed"),u))
			avant=[p-v,p+v]
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	lot.installer(esprit,mat)
	for i in 10:
		var perle=MeshInstance3D.new()
		perle.mesh=SphereMesh.new()
		perle.scale=Vector3.ONE*(.36 if i==0 else .03+.02*sin(i))
		if i:perle.position=Vector3(.33*cos(i*4.),.08*i-.3,.36*sin(i*4.))
		perle.material_override=mat
		esprit.add_child(perle)

func _process(dt):
	if esprit.visible and not duel:
		phase+=dt
		esprit.rotation.y=phase*1.4

func au_feu(etape):
	arreter()
	sauver(etape)
	h.amie.position=h.pos(-135.45,296.42)
	h.corps3d.position=h.pos(-135.6,297.52)
	for a in [h.amie,h.corps3d]:a.rotation.y=-PI/2
	h.cmd.yaw=PI/2
	h.cmd.pitch=.19
	h.cadrer()
	h.cam.position.z=-297.
	cour.actualiser()
	var guide=h.textes.fort
	if mode=="accueil_fort":
		for ligne in guide.arrivee:
			await h.replique.dire(h.partenaire if ligne[0]=="Binôme" else ligne[0],ligne[1])
	if mode in ["accueil_fort","duel_fort"]:
		combattre(true)
		return
	if mode=="defaite_fort":
		proposer("Défaite",["Recommencer"])
		return
	if mode=="victoire_fort":
		await h.replique.dire(guide.nom,guide.victoire)
		sauver("gain_fort")
	if mode=="gain_fort":
		recompense=preload("res://histoire/apprentissage.gd").new()
		recompense.cle="sve"
		recompense.guide=guide.gain
		add_child(recompense)
		await recompense.appris
		recompense.queue_free()
		recompense=null
		sauver("nuit_fort")
	var voile=ColorRect.new()
	voile.color=Color.BLACK
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voile.modulate.a=0.
	add_child(voile)
	await create_tween().tween_property(voile,"modulate:a",1.,.6).finished
	h.cfg.set_value("ouverture","eaux_claires",true)
	sauver("matin_fort")
	preload("res://duel/livre/collection.gd").new().reprendre(h.cfg)
	cour.actualiser()
	continuer(-135.,296.,2.96)
	arreter()
	await get_tree().create_timer(.45).timeout
	await create_tween().tween_property(voile,"modulate:a",0.,.65).finished
	voile.queue_free()
	h.arrive=false
	h.cmd.libre(true)
