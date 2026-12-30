extends SceneTree
var v
var signaux:=0

func _initialize():
	# Ce test écrit dans user://, toujours utiliser un profil temporaire.
	if OS.get_environment("MIRAVVA_TEST") != OS.get_user_data_dir() or OS.get_environment("MIRAVVA_TEST")=="":
		quit(2)
		return
	seed(111)
	RenderingServer.render_loop_enabled=false
	debut.call_deferred()

func vue(n):
	await process_frame
	print("VUE ",n)
	if v.carriere or v.salle or n in ["60-dialogue","39-rue","43-prospecteur"] or OS.has_environment("PHOTOS") or (OS.has_environment("SUD") and int(n.left(2))>=38):
		RenderingServer.force_draw()
		var dessins=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var triangles=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		print("MESURE ",n," ",dessins," ",triangles)
		if v.carriere and not v.lecon: assert(dessins<=100 and triangles<=300000)
		if v.salle:
			assert(dessins<=60 and triangles<=150000)
		if n in ["39-rue","43-prospecteur"]: assert(dessins<=150 and triangles<=1000000)
		if n=="60-dialogue": assert(dessins<150 and triangles<1000000)
		if OS.has_environment("SUD") and int(n.left(2))>=38:
			root.get_texture().get_image().save_jpg(OS.get_environment("SUD")+"/"+n+".jpg",.96)
		if OS.has_environment("PHOTOS"):
			root.get_texture().get_image().save_jpg(OS.get_environment("PHOTOS")+"/"+n+".jpg",.95)


func touche(p,appui=true):
	var e=InputEventScreenTouch.new()
	e.position=root.get_final_transform()*p
	e.pressed=appui
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func clic(p):
	touche(p)
	touche(p,false)

func debut():
	v=load("res://histoire/ouverture.tscn").instantiate()
	root.add_child(v)
	current_scene=v
	print("SCENE")
	v.lecon_du_mur.connect(func():signaux+=1)
	for i in 4: await process_frame
	print("REPRISE ",v.etape," ",v.prenom)
	if OS.has_environment("ETAPE"):
		assert(v.prenom=="Éloïse" and v.mur_appris and signaux==0)
		var attendue=OS.get_environment("ETAPE")
		if attendue.begins_with("rapport"):
			assert(v.elementaire_gagne and not v.rapport_fait and v.binome=="Léa" and not v.carriere)
			if attendue in v.CONSEIL: assert(v.dialogue.nom.text=="Le Conseil")
		assert(v.etape==attendue)
		if attendue in ["passage","chemin","elementaire"]: assert(v.binome=="Léa")
		if attendue in ["chemin","elementaire"]: assert(v.carriere and not v.academie.is_inside_tree())
		if attendue=="elementaire": assert(v.dialogue.nom.text=="Léa")
		if attendue=="combat":
			await attendre(10)
			assert(v.lecon.phase=="intro" and v.lecon.manche==1 and v.lecon.R.j[0].pioche.size()==7)
		if attendue=="gain": assert(v.recompense.cle=="pel_eau" and not v.carriere.goutte.visible)
		if attendue=="victoire": assert(v.dialogue.nom.text=="Léa" and not v.carriere.goutte.visible)
		if attendue=="binome": assert(v.binome.is_empty() and v.amie.visible)
		if OS.has_environment("SUD_REPRISE"): assert(v.pluie_apprise and v.cristal_pris==(attendue=="cristal"))
		if attendue=="salle": assert(v.salle.restantes.size()==3 and not v.parchemin_pris)
		if attendue=="carte_avva": assert(v.carte_avva and v.parchemin_pris)
		if attendue=="retour":
			v.placer(v.academie.to_global(Vector3(0,1.81,-1.62)),v.academie.rotation.y)
			await attendre(6)
			assert(v.etape==("invitation" if v.parchemin_pris else "punition") and not v.lecon and signaux==0)
		if attendue=="lecon_pluie":
			await attendre(12)
			assert(v.lecon.pluie and v.lecon.phase=="energie" and v.lecon.R.j[0].main.size()==3)
		if attendue=="carte_pluie": assert(v.get_node("Socle/Ecran").get_child(-1).cle=="pluie")
		if attendue=="apres_pluie":
			assert(v.gouttes.stream.get_length()>2.0 and not v.gouttes.playing)
			clic(Vector2(50,150))
			assert(v.gouttes.playing)
		print("REPRISE OK ",attendue)
		fin.call_deferred()
		return
	if v.etape=="rapport":
		await rapport()
		await attendre(42)
		assert(v.etape=="termine" and v.rapport_fait and v.commandes.visible)
		print("REPRISE V21 OK")
		fin.call_deferred()
		return
	if v.etape=="elementaire":
		await attendre(28)
		clic(v.dialogue.suite.get_global_rect().get_center())
		await combat()
		await attendre(42)
		assert(v.etape=="termine" and v.elementaire_gagne and not v.carriere and v.rapport_fait and v.commandes.visible)
		fin.call_deferred()
		return
	if v.etape=="binome":
		await excursion()
		await attendre(40)
		assert(v.etape=="termine" and v.binome=="Léa")
		fin.call_deferred()
		return
	if v.etape=="marche":
		assert(v.pluie_apprise and v.prenom=="Éloïse" and not v.cristal_pris)
		await mission()
		await attendre(40)
		assert(v.etape=="termine" and v.cristal_pris)
		fin.call_deferred()
		return
	if v.etape=="termine":
		assert(v.elementaire_gagne and not v.carriere and v.rapport_fait and v.prenom=="Éloïse" and v.mur_appris and v.parchemin_pris and v.pluie_apprise and v.cristal_pris)
		clic(v.ui.bouton.get_global_rect().get_center())
		await attendre(2)
		await vue("46-effacer")
		assert(v.etape=="termine" and v.mur_appris and not v.commandes.visible)
		clic(v.ui.annuler.get_global_rect().get_center())
		await attendre(2)
		assert(v.etape=="termine" and v.mur_appris and v.commandes.visible and not v.ui.annuler.visible)
		clic(v.ui.bouton.get_global_rect().get_center())
		clic(v.ui.bouton.get_global_rect().get_center())
		await attendre(2)
		assert(v.etape=="parchemin" and not v.mur_appris and not v.parchemin_pris and not v.pluie_apprise and not v.cristal_pris and v.prenom=="" and v.binome=="" and not v.elementaire_gagne and not v.rapport_fait)
		print("RESTART OK")
		fin.call_deferred()
		return
	if v.etape=="retour":
		assert(v.prenom=="Éloïse" and v.ui.message.text=="Retourne voir le professeur")
		v.placer(v.academie.to_global(Vector3(0,1.81,-1.62)),v.academie.rotation.y)
	if v.etape=="lecon" or v.etape=="retour":
		await parcours()
		return
	if v.etape=="parchemin":
		await vue("01-parchemin")
		clic(v.ui.bouton.get_global_rect().get_center())
		for i in 10: await process_frame
		await vue("02-cloche")
		for i in 43: await process_frame
		await vue("03-course")
		assert(v.frappes==3)

	var c=Vector2(root.size.x*.23,root.size.y*.65)
	touche(c)
	glisse(c+Vector2(98,0))
	for i in 5: await process_frame
	touche(c,false)
	await vue("04-camera")
	var p=Vector2(root.size.x-38,root.size.y*.55)
	touche(p)
	var e:=InputEventScreenDrag.new()
	e.position=p-Vector2(70,0)
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	touche(p,false)
	for i in 4: await process_frame
	await vue("05-objectif")
	v.placer(v.academie.to_global(Vector3(0,.01,26)),v.academie.rotation.y)
	for i in 6:await process_frame
	await vue("06-pont")
	v.placer(v.academie.to_global(Vector3(0,1.81,2.1)),v.academie.rotation.y)
	for i in 6:await process_frame
	await vue("07-cour")
	v.placer(v.academie.to_global(Vector3(0,1.81,-1.62)),v.academie.rotation.y)
	for i in 14:await process_frame
	await vue("08-professeur")
	clic(p)
	await process_frame
	await vue("09-prenom")
	v.valider("  ")
	assert(v.etape=="saisie")
	v.valider("ABCDEFGHIJKLMNOPQ")
	assert(v.etape=="saisie")
	v.ui.champ.text="Éloïse"
	clic(v.ui.bouton.get_global_rect().get_center())
	for i in 5:
		await process_frame
		if not v.dialogue._fini():clic(p)
		await vue(str(10+i)+"-dialogue")
		clic(p)
	await parcours()

func glisse(p):
	var e=InputEventScreenDrag.new()
	e.position=root.get_final_transform()*p
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func attendre(n):
	for i in n: await process_frame

func parcours():
	var avant=[root.content_scale_mode,root.content_scale_aspect,root.content_scale_size,Engine.max_fps]
	await attendre(14)
	var l=v.lecon
	assert(l and root.disable_3d and not v.can_process() and signaux==1)
	assert(l.R.j[0].main.size()==3 and l.R.j[1].main.size()==2)
	var phases=["energie","fin1","deuxieme","mur","fin2","bloc","confirmer"]
	var tour=0
	for phase in phases:
		await attendre(5)
		if OS.has_environment("ROTATION") and tour in [1,3,5]:
			root.size=Vector2i(root.size.y,root.size.x)
			await attendre(3)
			assert(root.size.x==l.W and root.size.y==l.H)
			print("ROTATION ",root.size)
		print("ATTEND ",phase," RECU ",l.phase)
		assert(l.phase==phase)
		assert(l.R.j[0].pv==20 and l.R.j[1].pv==20 and l.R.j[0].pioche.is_empty() and l.R.j[1].pioche.is_empty())
		var pos=l.noeuds[l.cible].position if l.cible else l.boutons()[0].r.get_center()
		if l.cible:
			var n=l.noeuds[l.cible]
			var taille=Vector2(200,284)*n.scale
			assert(not l.bulle.intersects(Rect2(pos-taille/2,taille)))
		else:
			assert(not l.bulle.intersects(l.boutons()[0].r))
		await vue(str(15+tour)+"-"+phase)
		for i in 60:
			var q=Vector2(randf()*l.W,randf()*l.H)
			if q.distance_to(pos)>105: clic(q)
		assert(l.phase==phase and l.rappel>0 and not l.zoom)
		if tour==0:await vue("15-rappel")
		if phase in ["energie","deuxieme","mur"]:
			touche(pos)
			await attendre(6)
			glisse(Vector2(l.W*.6,l.H*.45))
			assert(l.tenue)
			touche(Vector2(l.W*.6,l.H*.45),false)
		else: clic(pos)
		if phase=="fin1":
			await attendre(5)
			await vue("16-prof-energie")
			await attendre(9)
			await vue("16-prof-invoque")
			await attendre(20)
		elif phase=="confirmer":
			await attendre(10)
			await vue("22-impact")
			assert(l.R.j[0].pv==20 and l.R.j[0].plateau[0].h==4)
		else: await attendre(10)
		if phase=="deuxieme" and OS.has_environment("INTERROMPRE"):
			print("ARRÊT ",v.etape)
			fin.call_deferred()
			return
		tour+=1
	await attendre(34)
	print("RETOUR ",v.etape)
	assert(avant==[root.content_scale_mode,root.content_scale_aspect,root.content_scale_size,Engine.max_fps])
	assert(v.etape=="apres_mur" and not root.disable_3d)
	var p=Vector2(45,170)
	if not v.dialogue._fini():clic(p)
	await vue("23-bravo")
	clic(p)
	await attendre(4)
	await vue("24-carte")
	var carte=v.get_node("Socle/Ecran").get_child(-1)
	var k=carte.carte.scale.x / (1.13 if root.size.x>root.size.y else 1.26)
	clic(carte.bouton.r.get_center()*k)
	await bibliotheque()
	await exercice_pluie()
	assert(v.academie.is_inside_tree() and v.heros.global_position.distance_to(v.professeur.global_position)<2.1)
	await mission()
	await attendre(10)
	await vue("25-suite")
	await attendre(28)
	await vue("45-hotel")
	assert(v.cristal_pris and v.elementaire_gagne and not v.carriere and v.rapport_fait and v.get_node("HotelDeVille").to_local(v.heros.position).length()<6)
	assert(v.parchemin_pris and v.mur_appris and v.etape=="termine" and v.commandes.visible and v.get_node("Socle").cam.current)
	var c=Vector2(root.size.x*.23,root.size.y*.65)
	touche(c)
	assert(v.commandes.dir==Vector2.ZERO)
	glisse(c+Vector2(75,0))
	assert(v.commandes.dir.length()>.5)
	touche(c,false)
	var angle=v.commandes.yaw
	touche(Vector2(root.size.x-40,160))
	glisse(Vector2(root.size.x-115,160))
	touche(Vector2(root.size.x-115,160),false)
	assert(angle!=v.commandes.yaw)
	print("OK MUR")
	v.placer(v.get_node("QuartierDuPhare/Porte").global_position+Vector3.BACK*.5,.1)
	for i in 6:await process_frame
	clic(v.dialogue.bouton.get_global_rect().get_center())
	for i in 12:await process_frame
	await vue("15-gardien")
	assert(v.dialogue.lieu==v.get_node("QuartierDuPhare/Porte") and v.dialogue.ligne==0)
	for i in 3:
		if not v.dialogue._fini():clic(p)
		clic(p)
		await process_frame
	clic(p)
	await process_frame
	assert(v.dialogue.choix.size()==2)
	print("OK GARDIEN")
	fin.call_deferred()

func avancer(point):
	# Vrais gestes du pouce. Relâcher avant la cible pour tenir compte du freinage.
	var centre=Vector2(root.size.x*.25,root.size.y*.66)
	for pas in 30:
		var ecart=point-v.heros.position
		var d=Vector2(ecart.x,ecart.z).rotated(v.commandes.yaw)
		if d.length()<.58 or v.etape!="rangement": break
		touche(centre)
		glisse(centre+d.normalized()*55)
		await attendre(2)
		touche(centre,false)
	await attendre(4)

func bibliotheque():
	await attendre(32)
	assert(v.etape=="punition" and v.dialogue.suite.visible)
	await vue("27-punition")
	clic(v.dialogue.suite.get_global_rect().get_center())
	await attendre(10)
	assert(v.etape=="trajet" and v.ui.message.text==v.ui.textes.trajet)
	await vue("28-trajet")
	await attendre(23)
	assert(v.etape=="salle" and not v.commandes.visible and not v.academie.is_inside_tree())
	await vue("29-salle")
	clic(v.ui.bouton.get_global_rect().get_center())
	await attendre(4)
	assert(v.etape=="rangement" and v.commandes.visible)
	await vue("30-rangement")
	var b=v.salle
	var ordre=[0,1,2] if root.size.x>root.size.y else [1,2,0]
	var nb=3
	for i in ordre:
		await avancer(b.rayons.PILES[i])
		nb-=1
		print("PILE ",i," ",v.heros.position," reste ",b.restantes)
		assert(b.restantes.size()==nb and not i in b.restantes)
	assert(b.rayons.cachette.visible and v.etape=="rangement")
	await vue("31-brille")
	await avancer(b.rayons.cachette.position)
	assert(v.etape=="decouverte" and not v.parchemin_pris)
	await vue("32-decouverte")
	clic(v.ui.bouton.get_global_rect().get_center())
	await attendre(3)
	assert(v.etape=="carte_avva" and v.parchemin_pris)
	await vue("33-carte")
	var cfg=ConfigFile.new()
	assert(cfg.load(v.FICHIER)==OK and cfg.get_value("ouverture","carte_avva") and cfg.get_value("ouverture","parchemin_eaux"))
	for x in [-4.46,4.46]:
		for z in [-4.46,4.46]:
			for i in 16:
				v.commandes.yaw=TAU*i/16
				v.commandes.pitch=.95 if i%2 else .12
				b.cadrer(Vector3(x,0,z))
				var q=b.vue.position
				assert(absf(q.x)<=4.66 and absf(q.z)<=4.66 and q.y<=5.53)
	recevoir("parchemin")
	print("BIBLIOTHEQUE OK")

func fin():
	# Laisser le pilote audio terminer ses buffers avant la fermeture accélérée.
	v.gouttes.stop()
	v.academie.sonnerie.stop()
	OS.delay_msec(150)
	v.queue_free()
	await process_frame
	await process_frame
	quit()

func exercice_pluie():
	await attendre(50)
	assert(v.etape=="invitation" and v.dialogue.suite.visible)
	await vue("34-invitation")
	clic(v.dialogue.suite.get_global_rect().get_center())
	await attendre(14)
	var l=v.lecon
	assert(l and l.pluie and root.disable_3d and signaux==1)
	var j=l.R.j[0]
	var prof=l.R.j[1]
	assert(j.main.size()==3 and prof.main.is_empty() and j.pioche.is_empty() and prof.pioche.is_empty())
	assert(j.plateau[0].h==3 and j.plateau[0].mh==5 and prof.plateau[0].h==3 and prof.plateau[0].mh==3)
	for phase in ["energie","fin1","deuxieme","pluie"]:
		await attendre(5)
		print("PLUIE ",phase," reçu ",l.phase)
		assert(l.phase==phase and j.pv==20 and prof.pv==20)
		await vue("34-"+phase)
		clic(l.noeuds[j.main.back()].position if phase!="pluie" else Vector2(30,40))
		assert(l.phase==phase and l.rappel>0)
		if phase=="fin1":
			clic(l.boutons()[0].r.get_center())
			continue
		var p=l.noeuds[l.cible].position
		if phase=="pluie":
			touche(p)
			glisse(Vector2(l.W/2,l.H-80))
			touche(Vector2(l.W/2,l.H-80),false)
			await attendre(4)
			assert(l.phase==phase and j.main.size()==1)
			if OS.has_environment("ROTATION"):
				touche(p)
				glisse(Vector2(l.W*.6,l.H*.45))
				root.size=Vector2i(root.size.y,root.size.x)
				await attendre(5)
				touche(p,false)
				assert(l.phase==phase and not l.tenue)
				p=l.noeuds[l.cible].position
		touche(p)
		var q=Vector2(l.W*.6,l.H*.45)
		glisse(q)
		touche(q,false)
		if phase!="pluie": await attendre(12)
		elif OS.has_environment("ROTATION"):
			await attendre(8)
			root.size=Vector2i(root.size.y,root.size.x)
			await attendre(3)
			assert(l.en_vol and not l.noeuds.has(l.en_vol))
	for i in 35:
		if not l.variations.is_empty(): break
		await process_frame
	assert(l.variations=={0:1,1:-1} and j.plateau[0].h==4 and prof.plateau[0].h==2)
	await attendre(6)
	await vue("35-pluie")
	if OS.has_environment("ROTATION"):
		root.size=Vector2i(root.size.y,root.size.x)
	await attendre(6)
	assert(v.lecon==l and not l.variations.is_empty())
	await attendre(65)
	assert(v.etape=="apres_pluie" and not root.disable_3d and v.dialogue._fini())
	await vue("36-toit")
	clic(Vector2(45,170))
	await attendre(4)
	assert(v.etape=="carte_pluie" and not v.pluie_apprise)
	await vue("37-apprise")
	var carte=v.get_node("Socle/Ecran").get_child(-1)
	var k=carte.carte.scale.x / (1.13 if root.size.x>root.size.y else 1.26)
	clic(carte.bouton.r.get_center()*k)
	assert(v.pluie_apprise and v.etape=="marche")
	print("PLUIE OK")

func suivre_fleche(etape):
	var c=Vector2(root.size.x*.25,root.size.y*.61)
	touche(c)
	var rue=false
	for i in 310:
		if i%30==0: print("CAP ",etape," ",v.heros.position)
		assert(v.heros.position.y>-.1)
		if v.etape!=etape or (etape=="marche" and v.dialogue.bouton.visible) or (etape=="maison" and v.ui.bouton.visible): break
		if etape=="maison" and not rue and v.heros.position.z>32:
			touche(c,false)
			v.commandes.yaw=PI
			v.commandes.pitch=.23
			await attendre(9)
			await vue("39-rue")
			touche(c)
			rue=true
		glisse(c+Vector2.UP.rotated(v.ui.direction)*87)
		await process_frame
	touche(c,false)
	await attendre(5)
	print("ARRIVEE ",etape," ",v.heros.position," ",v.etape)

func mission():
	await attendre(4)
	assert(v.etape=="marche" and not v.ui.bouton.visible)
	v.marchande.vu=true # Un échange antérieur ne suffit pas.
	await suivre_fleche("marche")
	assert(v.dialogue.lieu==v.marchande and v.etape=="marche")
	clic(v.dialogue.bouton.get_global_rect().get_center())
	await attendre(27)
	await vue("38-marche")
	clic(Vector2(50,160))
	await attendre(4)
	assert(v.etape=="maison" and not v.ui.bouton.visible)
	await suivre_fleche("maison")
	assert(v.ui.bouton.visible)
	for etape in ["maison","enveloppe","lettre","lettre_suite"]:
		assert(v.etape==etape)
		if etape.begins_with("lettre"):
			assert(v.ui.message.get_line_count()*v.ui.message.get_line_height()<=v.ui.message.size.y)
			assert(not "{nom}" in v.ui.message.text)
			await vue("41-"+etape)
		clic(v.ui.bouton.get_global_rect().get_center())
		await attendre(4)
	assert(v.etape=="prospecteur")
	await suivre_fleche("prospecteur")
	for etape in ["accueil","explication","remise"]:
		await attendre(29)
		assert(v.etape==etape and v.dialogue.suite.visible)
		if etape=="remise":
			await vue("43-prospecteur")
			assert(v.dialogue.suite.text=="Prendre le cristal")
		clic(v.dialogue.suite.get_global_rect().get_center())
	await attendre(4)
	assert(v.etape=="cristal" and v.cristal_pris)
	await vue("44-cristal")
	var cfg=ConfigFile.new()
	assert(cfg.load(v.FICHIER)==OK and cfg.get_value("ouverture","cristal_appel"))
	recevoir("cristal")
	print("MISSION OK")
	await excursion()

func excursion():
	assert(v.etape=="binome" and v.cristal_pris)
	await suivre_fleche("binome")
	for e in ["rencontre","course_pont"]:
		await attendre(26)
		assert(v.etape==e and v.dialogue.nom.text=="Une rencontre")
		if e=="rencontre": await vue("47-rencontre")
		clic(Vector2(50,150))
		await attendre(3)
	assert(v.etape=="presentation" and v.ui.champ.visible)
	var bouton=v.ui.bouton.get_global_rect().get_center()
	clic(bouton)
	assert(v.etape=="presentation")
	v.ui.champ.text="Léa"
	clic(bouton)
	await attendre(27)
	assert(v.etape=="chemin" and not v.academie.is_inside_tree() and v.binome=="Léa")
	await vue("48-pont")
	var c=Vector2(root.size.x*.25,root.size.y*.61)
	touche(c)
	var photo=false
	for i in 200:
		if v.etape!="chemin": break
		var p=v.heros.position
		assert(p.y>-.1 and p.distance_to(v.amie.position)<3.5)
		if i%20==0: print("CHEMIN ",p)
		if p.z>19 and not photo:
			await vue("49-chemin")
			photo=true
		var cible=Vector3(0,0,38) if p.z<37 else Vector3(10,0,68)
		var d=(cible-p).rotated(Vector3.UP,-v.commandes.yaw)
		glisse(c+Vector2(d.x,d.z).normalized()*(36 if i<9 else 87))
		await process_frame
	touche(c,false)
	await attendre(30)
	assert(v.etape=="elementaire" and v.dialogue.nom.text=="Léa")
	await vue("50-elementaire")
	clic(v.dialogue.suite.get_global_rect().get_center())
	print("CARRIERE OK")
	await combat()

func recevoir(cle):
	var carte=v.recompense
	assert(carte and carte.cle==cle)
	var k=carte.carte.scale.x / (1.13 if root.size.x>root.size.y else 1.26)
	clic(carte.bouton.r.get_center()*k)

func combat():
	var initial=[root.content_scale_mode,root.content_scale_aspect,root.content_scale_size,Engine.max_fps]
	await attendre(10)
	var l=v.lecon
	assert(l and l.phase=="intro" and root.disable_3d)
	var j=l.R.j[0]
	var ennemi=l.R.j[1]
	var phases=["intro","energie","prospecteur","fin1","pioche","deuxieme","mur","fin2","bloc","confirmer","troisieme","cristal","creature","fin3","bloc","confirmer","parchemin","quatrieme","pluie","attaque","attaquer"]
	for id in phases:
		for i in 65:
			if l.phase==id: break
			await process_frame
		await attendre(4)
		print("DUEL ",id," reçu ",l.phase," tour ",l.manche)
		assert(l.phase==id and j.pv==20 and ennemi.pv==1)
		if id=="intro": assert(j.main.size()==4 and j.pioche.size()==7)
		if id=="fin1": assert(j.pioche.size()==6 and j.main.back().cle=="energie_eau")
		if id=="creature": assert(j.main.back().cle=="pel_eau" and j.pioche.size()==3)
		if id=="parchemin": assert(j.plateau[0].h==3 and ennemi.plateau[0].h==1)
		if id=="quatrieme": assert(j.pioche.is_empty() and j.libres()==1)
		if id=="attaque": assert(j.plateau[0].h==4 and ennemi.plateau.is_empty() and l.R.peut_attaquer(l.cible))
		if id=="confirmer" and l.manche==3: await vue("51-bloc")
		if id in ["intro","attaque","pluie"]: await vue("54-"+id)
		clic(Vector2(5,5))
		assert(l.phase==id and l.rappel>0)
		if l.cible:
			var p=l.noeuds[l.cible].position
			assert(not l.bulle.has_point(p))
			if id in ["attaque","bloc"]:
				clic(p)
			else:
				var q=Vector2(l.W*.6,l.H*.43)
				touche(p)
				glisse(q)
				touche(q,false)
				if id=="pluie":
					for k in 30:
						if ennemi.plateau.is_empty(): break
						await process_frame
					await attendre(2)
					await vue("52-pluie")
		else: clic(l.boutons()[0].r.get_center())
		await process_frame
	await attendre(49)
	print("APRES DUEL ",v.etape)
	assert(ennemi.pv==0 and j.pv==20 and v.etape=="victoire" and not v.carriere.goutte.visible)
	assert(initial==[root.content_scale_mode,root.content_scale_aspect,root.content_scale_size,Engine.max_fps] and not root.disable_3d)
	assert(v.dialogue.nom.text==v.binome and v.carriere.limite_entree.collision_layer==0)
	await vue("55-voie")
	clic(v.dialogue.suite.get_global_rect().get_center())
	await attendre(4)
	assert(v.etape=="gain")
	await vue("53-victoire")
	recevoir("pel_eau")
	await attendre(15)
	var cfg=ConfigFile.new()
	assert(cfg.load(v.FICHIER)==OK and cfg.get_value("ouverture","elementaire_gagne"))
	print("DUEL CARRIERE OK")
	await rapport()

func rapport():
	assert(v.etape=="rapport" and not v.carriere and v.elementaire_gagne)
	assert(v.heros.position.distance_to(Vector3(7,0,50))<.2)
	await suivre_fleche("rapport")
	for etape in v.CONSEIL:
		await attendre(33)
		assert(v.etape==etape and v.dialogue.nom.text=="Le Conseil")
		if etape=="rapport_1": await vue("60-dialogue")
		if etape=="rapport_3": assert(v.dialogue.suite.text=="J'y vais")
		clic(v.dialogue.suite.get_global_rect().get_center())
		await attendre(2)
	assert(v.rapport_fait and v.etape=="fin")
