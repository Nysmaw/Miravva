extends "res://route3d/route.gd"

# Variante autonome. Les coordonnées du jeu restent en mètres, est = -X.
const CENTRE=-46.5
const NORD=384.
const SEUIL=189.0178
var volumes=[]
var zones=[]
var accueil=CanvasLayer.new()
var actif=false
var secteur=-100
@export var fort=false
var sources
var pret=false
var en_transit=false

# Uniquement des ressources en attente, aucun second arbre de nœuds.
var reserves={}
var en_cours=""
func anticiper():
	var s=-amie.position.z
	if en_cours:
		var etat=ResourceLoader.load_threaded_get_status(en_cours)
		if etat==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
		if etat==ResourceLoader.THREAD_LOAD_LOADED:
			reserves[en_cours]=ResourceLoader.load_threaded_get(en_cours)
		en_cours=""
		return
	if (fort and s>304.) or (not fort and s<201.):
		reserves.clear()
		return
	var fichiers=["essai/foret.scn","paysage.scn"] if fort else ["essai/camp.scn"]
	for f in fichiers:
		var chemin="res://route3d/"+f
		if reserves.has(chemin) or not ResourceLoader.exists(chemin):continue
		if OS.has_feature("web") and not OS.has_feature("threads"):
			# Export mono-fil. Répartir les lectures sur des images différentes.
			reserves[chemin]=load(chemin)
		elif ResourceLoader.load_threaded_request(chemin)==OK:
			en_cours=chemin
		return

func _exit_tree():
	# Récupérer même une requête démarrée dans la dernière image du virage.
	if en_cours:
		ResourceLoader.load_threaded_get(en_cours)
		en_cours=""

func charger_paysage():
	if not fort:super()

func axe(s):
	if s<=212.:return super(s)
	return -10.5-24.*smoothstep(220.,305.,s)-12.*smoothstep(325.,378.,s)

# Rive occidentale, découpée aux mêmes demi-mètres que le maillage de l’eau.
func bord(s):
	return 92.-100.*smoothstep(206.,392.,s)+2.1*sin(s*.13)+1.08*sin(s*.53)+.53*cos(s*1.12)
func rive(s):
	var b=floorf(s*2.)*.5
	return lerpf(bord(b),bord(b+.5),(s-b)*2.)

func hauteur(x:float,s:float)->float:
	if s<=204.:return super(x,s)
	var plage=x+99.+2.5*sin(s*.09)
	var d=absf(x-axe(s))
	var y=6.7+1.15*sin(s*.061)+.59*cos(.124*s+.072*x)
	y+=smoothstep(3.,21.,d)*(1.55*sin(x*.21+s*.08)+.81*cos(x*.094-s*.17))
	y+=smoothstep(8.,79.,x)*13.
	y+=smoothstep(278.,305.,s)*3.2
	y=lerpf(y,9.,smoothstep(353.,380.,s)*(1.-smoothstep(29.,46.,d)))
	y+=smoothstep(432.,513.,s)*(11.+4.*cos(x*.12))
	y=minf(y,-1.+lerpf(.21,.56,smoothstep(316.,374.,s))*plage)
	if s>=209.:
		var ecart=x-rive(s)
		if ecart> -15.:
			var lit=5.8+smoothstep(24.,52.,ecart)*(4.4+1.75*sin(s*.103)+1.2*sin(x*.164+s*.13))-smoothstep(58.,110.,ecart)*15.
			y=lerpf(y,lit,smoothstep(-15.,-2.,ecart)*smoothstep(209.,215.,s))
			if ecart> -1.:return y
	return y if s>=235. else lerpf(super(x,s),y,smoothstep(204.,235.,s))

func _ready():
	super()
	prolongement.dit=true
	cmd.libre(false)
	if not fort:
		preload("../hameau.gd").new(self).installer(Vector2(-78.,125.))
	var chemin="res://route3d/essai/"+("camp.scn" if fort else "foret.scn")
	var foret=preload("bois.gd").new(self)
	if not fort:foret.degager()
	if ResourceLoader.exists(chemin):
		var extrait=load(chemin).instantiate()
		add_child(extrait)
		arbres.append_array(extrait.get_meta("arbres"))
		obstacles.append_array(extrait.get_meta("obstacles"))
		volumes=extrait.get_meta("volumes")
		for bloc in extrait.get_meta("zones"):
			zones.append([extrait.get_child(bloc[0]),bloc[1],bloc[2]])
	else:
		generer(foret)
	sources=preload("vapeur.gd").new(self)
	pret=true
	secteurs.clear()
	indexer()
	menu()

func generer(foret):
	premier=get_child_count()
	debut_arbres=arbres.size()
	debut_obstacles=obstacles.size()
	rng.seed=82034
	foret.installer()
	if fort:load("res://route3d/essai/fort.gd").new(self).installer()

var premier
var debut_arbres
var debut_obstacles

func menu():
	add_child(accueil)
	if get_tree().has_meta("passage"):
		var etat=get_tree().get_meta("passage")
		get_tree().remove_meta("passage")
		depart(2 if fort else 0)
		if etat.size():
			amie.position=etat[0]
			corps3d.position=etat[1]
			amie.rotation=etat[2]
			corps3d.rotation=etat[3]
			cmd.yaw=etat[4]
			cmd.pitch=etat[5]
			dynamique=etat[6]
			cadrer()
		return

	accueil.layer=40
	var fond=ColorRect.new()
	fond.color=Color("091e32ac")
	accueil.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centre=CenterContainer.new()
	fond.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var liste=VBoxContainer.new()
	liste.add_theme_constant_override("separation",10)
	centre.add_child(liste)
	var titre=Label.new()
	titre.text="La route du sud"
	titre.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size",26)
	liste.add_child(titre)
	for i in 3:
		var b=Button.new()
		b.text=["Porte sud","Hameau","Fort"][i]
		b.custom_minimum_size=Vector2(238,53)
		b.add_theme_font_size_override("font_size",20)
		for etat in ["normal","hover","pressed","focus"]:
			var skin=StyleBoxFlat.new()
			skin.bg_color=Color("12415b") if etat=="normal" else Color("28677a")
			skin.border_color=Color("ffda90")
			skin.set_border_width_all(2)
			skin.set_corner_radius_all(11)
			b.add_theme_stylebox_override(etat,skin)
		b.pressed.connect(depart.bind(i))
		liste.add_child(b)
	cadrer()

func _input(e):
	if actif or not e is InputEventScreenTouch or not e.pressed:return
	var i=0
	for n in accueil.get_child(0).get_child(0).get_child(0).get_children():
		if n is Button:
			if n.get_global_rect().has_point(e.position):
				get_viewport().set_input_as_handled()
				depart(i)
				return
			i+=1

func depart(i):
	accueil.hide()
	if i==2 and not fort:
		passage(true)
		return
	trace.clear()
	vitesse=0.
	demande=0.
	cmd.yaw=0.
	cmd.pitch=.155
	placer([0.,125.,NORD-15.][i])
	if i==1:
		amie.position=pos(-58.,sentier(-58.))
		corps3d.position=pos(-57.7,sentier(-58.)+1.1)
		cmd.yaw=PI/2
		for a in [amie,corps3d]:a.rotation.y=-PI/2
	actif=true
	cmd.libre(true)
	cadrer()

func borne(p,avant):
	if -avant.z<97.:return super(p,avant)
	var a=distance_sol(avant)
	var q=glisser(a,distance_sol(p))
	if q.y<97.2 and absf(q.x)<1.54:return super(p,avant)
	if q.y<eau(q.x)+5.6 or hauteur(q.x,q.y)<-.78:return avant
	if q.y>=214. and q.x>rive(q.y)-.32:
		q.x=rive(q.y)-.32
		if q.distance_to(a)>a.distance_to(distance_sol(p))+.006:return avant
		if not libre(a,q):return avant
	return pos(q.x,q.y)

func volume(p,dimensions,angle=0.):
	var base=Transform3D(Basis(Vector3.UP,angle),p)
	volumes.append([p,base.affine_inverse(),AABB(-dimensions*.5,dimensions).grow(.19)])

func cadrer():
	super()
	if not pret:return
	var p=amie.position
	var vapeur=smoothstep(204.,253.,-p.z)
	cam.environment.sky.sky_material.set_shader_parameter("ouest",vapeur)
	var ouest=smoothstep(.15,.72,-cam.global_basis.z.x)
	cam.environment.fog_light_color=Color("cbe5e6").lerp(Color("f4c593"),vapeur*ouest)
	var cible=p+Vector3.UP*1.15
	var distance=cam.position.distance_to(cible)
	for v in volumes:
		if v[0].distance_squared_to(p)>1450.:continue
		var point=v[2].intersects_segment(v[1]*cible,v[1]*cam.position)
		if point!=null:distance=minf(distance,maxf(.16,point.distance_to(v[1]*cible)-.06))
	cam.position=cible.direction_to(cam.position)*distance+cible
	var bande=floori(-p.z/8.)
	if bande==secteur:return
	secteur=bande
	for bloc in zones:
		bloc[0].visible=absf(bloc[1]+p.z)<bloc[2]

func _process(dt):
	if not actif:return
	super(dt)
	anticiper()
	sources.actualiser(amie.position,dt)
	if (fort and -amie.position.z<248.) or (not fort and -amie.position.z>252.):passage(false)

func passage(direct):
	if en_transit:return
	en_transit=true
	actif=false
	cmd.libre(false)
	var etat=[] if direct else [amie.position,corps3d.position,amie.rotation,corps3d.rotation,cmd.yaw,cmd.pitch,dynamique]
	get_tree().set_meta("passage",etat)
	var voile=preload("passage.gd").new()
	get_tree().root.add_child(voile)
	voile.ouvrir(not fort,direct,reserves)
