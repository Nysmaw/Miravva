extends CanvasLayer
# Le test vit dans la fenêtre du jeu, avec sa vraie caméra. Aucune sauvegarde.
const Livre=preload("res://duel/livre/livre.gd")
const S=preload("res://duel/style.gd")
const NOMS=["Normal","Anticrénelage 2×","Sans anticrénelage","Résolution 70 %","Résolution 50 %","Sol uni","Mer et ciel unis","Sans maisons","Sans interface","Logique en pause","Normal · fin"]
const LIEUX=["Fontaine","Cour"]
var s
var ville
var vp
var scene_active
var ancien=[]
var couches=[]
var maisons=[]
var masques={}
var sol=[]
var eau=[]
var resultats=[[],[]]
var pixels=[]
var fond=Node2D.new()
var statut=""
var termine=false
var retour=Rect2()
var interrompu=false
var essai=false
var repere=-1
var cas=-1
var lieu=-1
var dimensions=Vector2.ZERO
var ecran_actif
var pret=false
var echelle=1.
var aire=Vector2.ZERO

func _ready():
	layer=124
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(fond)
	fond.draw.connect(dessiner)
	get_viewport().size_changed.connect(disposer)
	disposer()

func disposer():
	var t=get_viewport().get_visible_rect().size
	if pret and not termine and t!=dimensions:interrompu=true
	var r=Livre.zone_sure(t)
	echelle=minf(r.size.x/354.,r.size.y/598.)
	if not termine:echelle=Livre.unite(t)
	echelle=maxf(.01,echelle)
	fond.scale=Vector2.ONE*echelle
	aire=r.size/echelle
	fond.position=r.position
	fond.queue_redraw()

func _input(e):
	get_viewport().set_input_as_handled()
	if termine and e is InputEventScreenTouch and e.pressed and retour.has_point(fond.to_local(e.position)):
		quitter()

func _notification(quoi):
	if quoi in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and pret and not termine:
		interrompu=true

func retenir(obj,cles):
	for cle in cles:ancien.append([obj,cle,obj.get(cle)])

func uni(couleur):
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.albedo_color=Color(couleur)
	return m

func reperer():
	var creme=uni("d5bd98")
	for n in ville.find_children("*","MeshInstance3D",true,false):
		if not n.mesh or n.mesh.get_surface_count()==0:continue
		var m=n.get_active_material(0)
		if m is ShaderMaterial and m.shader==preload("res://ville/dalles.gdshader"):
			sol.append([n,n.material_override,creme])
	for nom in ["Mer","Ciel"]:
		var o=s.get_node(nom)
		eau.append([o,o.material_override,uni("288fa6" if nom=="Mer" else "96cbea")])
	for groupe in ville.get_node("Masquage").lots:
		for n in groupe:
			if n.visible:maisons.append(n)
	# Les façades et leurs fenêtres du quartier sont regroupées par lots.
	for n in ville.get_node("Quartier").get_children():
		if n is StaticBody3D and not n.name.begins_with("Maison"):break
		if n is StaticBody3D:
			for facade in n.get_children():
				if facade is MeshInstance3D:maisons.append(facade)
		if n is MeshInstance3D and n.visible:maisons.append(n)
	for n in get_tree().root.find_children("*","CanvasLayer",true,false):
		if n!=self and n.visible:couches.append(n)

var marche
var en_route=false

func demarrer(monde,mobile=false):
	ville=monde
	s=ville.get_node("Socle")
	vp=get_viewport()
	essai=OS.is_debug_build() and "--test-vitesse" in OS.get_cmdline_user_args()
	dimensions=vp.get_visible_rect().size
	scene_active=ville.is_processing()
	ecran_actif=DisplayServer.screen_is_kept_on()
	DisplayServer.screen_set_keep_on(true)
	retenir(vp,["msaa_3d","scaling_3d_scale"])
	retenir(s,["cible","bras","sur","pas","vitesse","vitesse_depart","temps","demande","elan","tourne","phase","phase_avant","transition","course","sprint","inclinaison","vise","lent","rapide","attente","mesure_iphone"])
	retenir(s.heros,["transform","velocity"])
	retenir(s.cmd,["yaw","pitch","zoom_ville","_repos","_rotation","dir"])
	retenir(s.cam,["transform","near","cull_mask"])
	retenir(s.passage,["actif","distance","dernier_pivot","precedente","dedans","amorce"])
	ville.set_process(false)
	s.mesure_iphone=true
	s.cmd.dir=Vector2.ZERO
	s.cmd._rotation=0.
	s.cmd.zoom_ville=4.1
	s.cmd.pitch=.30
	s.vitesse=0.
	s.demande=0.
	s.vitesse_depart=0.
	s.cam.make_current()
	pret=true
	if mobile:
		marche=preload("res://diagnostic/marche.gd").new()
		process_physics_priority=-10
		for j in 2:
			if interrompu:break
			annoncer("En marchant   ·   Tour %d / 2"%(j+1))
			marche.debut(s,j)
			# La transition entre les deux départs ne compte pas comme un pas.
			await RenderingServer.frame_post_draw
			marche.image(s.heros.position)
			en_route=true
			while not marche.fini and not interrompu:
				await RenderingServer.frame_post_draw
				marche.image(s.heros.get_global_transform_interpolated().origin)
			en_route=false
			if marche.bloque:interrompu=true
			marche.bilan()
		if essai:print("Pics ",marche.pires)
		restaurer()
		return
	annoncer("Préparation des deux vues…")
	for i in 4:await RenderingServer.frame_post_draw
	reperer()
	for j in 2:
		if interrompu:break
		positionner(j)
		for i in 5:await RenderingServer.frame_post_draw
		for k in NOMS.size():
			if interrompu:break
			regler(k)
			for i in 3:await RenderingServer.frame_post_draw
			while Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)>repere and not interrompu:
				repere=int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))
				await RenderingServer.frame_post_draw
	for j in 2:
		if interrompu:break
		positionner(j)
		for i in 5:await RenderingServer.frame_post_draw
		for k in NOMS.size():
			if interrompu:break
			regler(k)
			annoncer("%s  ·  %d/22  ·  %s"%[LIEUX[j],j*11+k+1,NOMS[k]])
			var valeurs=await mesurer()
			if interrompu:break
			resultats[j].append(valeurs)
			if essai:print("MESURE ",j," ",k," ",valeurs)
	restaurer()

func _physics_process(dt):
	if en_route and not marche.fini and not interrompu:marche.avancer(s,dt)

func annoncer(texte):
	statut=texte
	fond.queue_redraw()

func positionner(j):
	lieu=j
	regler(0)
	s.heros.position=Vector3(3,0,13) if j==0 else Vector3(-30,0,45)
	s.heros.velocity=Vector3.ZERO
	s.heros.reset_physics_interpolation()
	s.cmd.yaw=deg_to_rad(10. if j==0 else -60.)
	s.passage.actif=-1
	s.cible=Vector3.ZERO
	s.bras=1.
	s._process(.05)
	s.cam.reset_physics_interpolation()
	s.passage.actualiser(s.heros.position)

func regler(k):
	cas=k
	get_tree().paused=k==9
	vp.msaa_3d=Viewport.MSAA_2X if k==1 else (Viewport.MSAA_DISABLED if k==2 else Viewport.MSAA_4X)
	vp.scaling_3d_scale=.7 if k==3 else (.5 if k==4 else .8)
	for l in [sol,eau]:
		for a in l:a[0].material_override=a[2] if k==(5 if l==sol else 6) else a[1]
	# Garder les objets dans la scène pour conserver les distances de visibilité.
	if k==7 or not masques.is_empty():
		for n in maisons:
			if k==7:
				masques[n]=n.cast_shadow
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			else:n.cast_shadow=masques[n]
		if k!=7:masques.clear()
	for c in couches:c.visible=k!=8
	fond.visible=k!=8

func mesurer():
	var temps=PackedInt64Array()
	var debut=Time.get_ticks_usec()
	var dernier=debut
	var chauffe=1000000
	var duree=4000000
	while not interrompu:
		await RenderingServer.frame_post_draw
		var t=Time.get_ticks_usec()
		if dernier-debut>=chauffe:temps.append(t-dernier)
		dernier=t
		if t-debut>=duree and temps.size()>0:break
	if temps.is_empty():return []
	return bilan(temps)

static func bilan(temps):
	temps.sort()
	var n=temps.size()
	var lents=maxi(1,ceili(n*.05))
	var somme=0
	var pire=0
	for i in n:
		somme+=temps[i]
		if i>=n-lents:pire+=temps[i]
	return [1000000.*n/somme,1000000.*lents/pire]

func restaurer():
	regler(0)
	for f in [.8,.7,.5]:pixels.append(Vector2i(dimensions*f))
	for a in ancien:a[0].set(a[1],a[2])
	s.heros.reset_physics_interpolation()
	s.cam.reset_physics_interpolation()
	ville.set_process(scene_active)
	DisplayServer.screen_set_keep_on(ecran_actif)
	termine=true
	get_tree().paused=true
	disposer()

func quitter():
	get_tree().paused=false
	queue_free()

func plafond():
	# Une cadence stable près du seuil est un indice, pas une preuve.
	var candidats=[]
	for groupe in resultats:
		for v in groupe:candidats.append(v[0])
	candidats.sort()
	for seuil in [60,30]:
		if candidats.size()>2 and candidats[-1]<=seuil*1.04 and candidats[-3]>=seuil*.97:return "%d FPS probable"%seuil
	return "non détecté"

func txt(texte,x,y,taille=14,c=S.CREME,w=0,alignement=.5):
	S.texte(fond,texte,x,y,taille,c,w,0,alignement)

func dessiner():
	var x=aire.x*.5
	if not termine:
		var largeur=minf(310,aire.x-12)
		fond.draw_style_box(S.boite(Color("081e30eb"),10),Rect2(x-largeur/2,aire.y-43,largeur,32))
		txt(statut,x,aire.y-27,14,S.CREME,largeur-10)
		return
	fond.draw_rect(Rect2(-fond.position/echelle,get_viewport().get_visible_rect().size/echelle),Color("081e30"))
	var y=aire.y*.5-296.
	if interrompu:
		txt("Test interrompu",x,y+200,22,S.OR)
		txt("Trajet bloqué" if marche and marche.bloque else "Relance le test en gardant la même orientation.",x,y+245,14,S.CREME,330)
	elif marche:
		txt("Port-Écume  ·  En marchant",x,y+32,21,S.OR)
		txt("Tour          > 25 ms       > 50 ms        Pire",x,y+92,16,S.OR)
		for j in 2:
			var r=marche.tours[j]
			for i in 4:
				txt([str(j+1),str(r[0]),str(r[1]),"%.1f ms"%r[2]][i],x-126+i*84,y+128+j*34,16,S.CREME,83)
		txt("Les cinq images les plus lentes",x,y+224,17,S.OR)
		txt("Tour          Durée              X              Z",x,y+259,15)
		for i in marche.pires.size():
			var r=marche.pires[i]
			for k in 4:
				txt([str(r[1]),"%.1f ms"%(r[0]/1000.),"%.1f"%r[2],"%.1f"%r[3]][k],x-126+k*84,y+294+i*32,15,S.CREME,83)
		txt("Préparation de la ville  ·  %.2f s"%(ville.get_meta("preparation_ms",0)/1000.),x,y+477,15,S.OR,335)
		txt("Durée des tours  ·  %.1f s et %.1f s"%[marche.tours[0][3],marche.tours[1][3]],x,y+504,14)
	else:
		txt("Port-Écume  ·  Test de vitesse",x,y+18,20,S.OR)
		txt("Images/s   ·   Bas = 5 % des images les plus lentes",x,y+45,13,S.CREME,342)
		for j in 2:
			var centre=x-2+112*j
			txt(LIEUX[j],centre+9,y+74,16,S.OR)
			txt("Moy.",centre-15,y+95,13)
			txt("Bas",centre+35,y+95,13)
		txt("Réglage",x-168,y+95,14,S.OR,104,0.)
		for i in NOMS.size():
			var ligne=y+119+26*i
			if i%2==0:fond.draw_rect(Rect2(x-173,ligne-12,346,25),Color("12334a"))
			txt(NOMS[i],x-168,ligne,14,S.CREME,123,0.)
			for j in 2:
				for k in 2:txt("%.1f"%resultats[j][i][k],x-17+j*112+k*50,ligne,14,S.VERT if k==0 else S.CREME,48)
		var modele=OS.get_model_name()
		txt("Miravva %s (%s)  ·  %s"%[ProjectSettings.get_setting("application/config/version"),ProjectSettings.get_setting("application/config/envoi","local"),modele],x,y+414,15,S.OR,340)
		txt("Écran %d × %d px  ·  Plafond %s"%[dimensions.x,dimensions.y,plafond()],x,y+440,14,S.CREME,340)
		for i in 3:
			txt("Rendu 3D à %d %%    %d × %d px"%[[80,70,50][i],pixels[i].x,pixels[i].y],x,y+465+21*i,14,S.CREME,328)
	retour=Rect2(x-88,y+536,176,46)
	fond.draw_style_box(S.boite(S.OR,14),retour)
	txt("Retour au jeu",x,y+559,16,S.BOIS)
