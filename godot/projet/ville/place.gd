@tool
extends Node3D
## Les coordonnées horizontales sont en mètres. Voir plan.gd.
const CREME = Color("ffe6bb")
const SABLE = Color("dfb582")
const OR = Color("f6ae45")
const BLEU = Color("1273c7")
const BOIS = Color("b76232")
const EAU = Color("35deee")
var lots := {}
var derriere_porte:=false
var formes := {}
var sol: StaticBody3D
var rng := RandomNumberGenerator.new()

func _ready():
	if has_node("Ouvrages"):
		return
	# Les trois maisons partagent leurs maillages. Seule la couleur des
	# corolles varie, sur le modèle détaillé.
	for nom in ["MaisonNordEst","MaisonEst"]:
		var maison := get_parent().get_node_or_null(nom)
		if maison == null: continue
		var couleur := Color("fb75aa") if nom == "MaisonNordEst" else Color("ffac56")
		var lot_fleurs := maison.get_node("Facade") as GeometryInstance3D
		var palette := lot_fleurs.material_override.duplicate() as ShaderMaterial
		palette.set_shader_parameter("corolle", couleur)
		lot_fleurs.material_override = palette
	rng.seed = 1529
	sol = StaticBody3D.new()
	sol.name = "Ouvrages"
	add_child(sol)
	var dalle := ShaderMaterial.new()
	dalle.shader = preload("res://ville/dalles.gdshader")
	dalle.set_shader_parameter("roche", preload("res://assets/roche.jpg"))
	var eau := ShaderMaterial.new()
	eau.shader = preload("res://ville/eau.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://ville/matiere.gdshader")
	mat.set_shader_parameter("roche", preload("res://assets/roche.jpg"))
	var feuilles := mat.duplicate()
	feuilles.set_shader_parameter("feuillage", true)
	var goutte := SphereMesh.new()
	goutte.radial_segments = 12
	goutte.rings = 5
	var cyl := CylinderMesh.new()
	cyl.radial_segments = 12
	cyl.rings = 0
	var boule := SphereMesh.new()
	boule.radial_segments = 7
	boule.rings = 2
	var filet := cyl.duplicate()
	filet.radial_segments = 6
	formes = {"Pierre": BoxMesh.new(), "Dalles": BoxMesh.new(), "Colonnes": cyl,
		"Feuillage": boule, "Jets": filet, "Vasques": cyl.duplicate(), "Ecume": boule.duplicate(), "Finitions": goutte.duplicate()}
	pavage = dalle
	construire()
	# Lots par secteur pour exclure les parapets lointains du champ.
	for nom in lots:
		var zones:Dictionary={}
		for piece in lots[nom]:
			var p:Vector3=piece[0].origin
			var cle:=preload("res://ville/jardin/zone.gd").secteur(p)
			if piece[2]:cle=preload("res://ville/jardin/zone.gd").EXTERIEUR
			if not zones.has(cle): zones[cle]=[]
			zones[cle].append(piece)
		var numero:=0
		for couche in zones:
			var secteur=zones[couche]
			lot(nom,secteur,numero,dalle,eau,mat,feuilles)
			get_child(-1).layers=couche
			numero+=1
	lots.clear()

func lot(nom,secteur,numero,dalle,eau,mat,feuilles):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = formes[nom]
	mm.mesh.material = dalle if nom == "Dalles" else (eau if nom in ["Jets","Ecume","Vasques"] else mat)
	mm.instance_count = secteur.size()
	for i in mm.instance_count:
		mm.set_instance_transform(i, secteur[i][0])
		mm.set_instance_color(i, secteur[i][1])
	if nom == "Feuillage":
		mm.mesh.material = feuilles
	var groupe := MultiMeshInstance3D.new()
	groupe.name = nom if numero==0 else nom+str(numero)
	if nom=="Pierre": groupe.visibility_range_end=146.
	if nom=="Feuillage": groupe.visibility_range_end=64.
	groupe.multimesh = mm
	if nom in ["Jets","Ecume","Vasques","Dalles","Feuillage"]:
		groupe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(groupe)


func pose(p: Vector3, taille: Vector3, teinte: Color, type := "Pierre", rot := Basis.IDENTITY):
	if not lots.has(type):
		lots[type] = []
	lots[type].append([repere * Transform3D(rot.scaled_local(taille),p),teinte,derriere_porte])

func obstacle(p: Vector3, taille: Vector3, rot := Basis.IDENTITY):
	var b := BoxShape3D.new()
	b.size = taille
	collision(p,b,rot)

func collision(p: Vector3, forme: Shape3D, rot := Basis.IDENTITY):
	var c := CollisionShape3D.new()
	c.shape = forme
	c.transform = repere * Transform3D(rot,p)
	sol.add_child(c)

func quai(x: float, z: float, largeur: float, longueur: float):
	var milieu = Vector3(x,-.95,z)
	var taille = Vector3(largeur,1.9,longueur)
	pose(milieu,taille,CREME,"Dalles")
	obstacle(milieu,taille)

# Chaque tronçon du parapet a sa propre limite physique.
var berges = preload("res://ville/muraille/rempart.gd").emprise()

func bord(a: Vector3, b: Vector3):
	var n := ceili(a.distance_to(b)/1.24)
	var pas := (b-a)/n
	var rot := Basis(Vector3.UP,atan2(pas.x,pas.z))
	obstacle((a+b)*.5+Vector3(0,1,0),Vector3(.42,3,a.distance_to(b)+.05),rot)
	# Conserver le garde-corps physique du quai dans les joints rocheux.
	var milieu=(a+b)*.5
	for bande in berges:
		if Geometry2D.is_point_in_polygon(Vector2(milieu.x,milieu.z),bande):return
	for i in n:
		var p := a+pas*(i+.5)
		pose(p,Vector3(.54,.24,pas.length()-.014),CREME.lerp(SABLE,rng.randf()*.36),"Pierre",rot)
		pose(p-Vector3(0,.19,0),Vector3(.47,.15,pas.length()),SABLE,"Pierre",rot)
	for i in range(0,n,3):
		var p := a+pas*i
		pose(p+Vector3(0,.36,0),Vector3(.38,.62,.38),SABLE)
		pose(p+Vector3(0,.68,0),Vector3(.46,.13,.46),CREME)
		pose(p+Vector3(0,.56,0),Vector3(.4,.055,.4),BLEU)

var repere := Transform3D.IDENTITY
var pavage: ShaderMaterial

func construire():
	quais()
	fontaine()
	# Jardins de cyprès réservés pour un futur aménagement.
	# jardins()

func daller(trace: PackedVector2Array, vert:=false, decor:=false, visuel:=false):
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(trace)
	for k in range(0,tris.size(),3):
		var points := PackedVector3Array()
		for j in 3:
			var u := trace[tris[k+j]]
			var p := Vector3(u.x,0,u.y)
			surface.set_normal(Vector3.UP)
			surface.add_vertex(p)
			points.append(p)
			points.append(p-Vector3.UP*1.9)
		var forme := ConvexPolygonShape3D.new()
		forme.points = points
		if decor or visuel: continue
		collision(Vector3.ZERO,forme)
	var ile := MeshInstance3D.new()
	ile.name = "Ile"
	ile.mesh = surface.commit()
	ile.material_override = pavage
	if vert:
		ile.material_override=pavage.duplicate()
		ile.material_override.set_shader_parameter("prairie",true)
	if decor: ile.position.y=-.25
	ile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ile)

const Plan = preload("res://ville/plan.gd")
var rives := {}
var passages := []

func point(p:Vector2)->Vector3:
	return Vector3(p.x,0,p.y)

func quais():
	pavage.set_shader_parameter("chemins",preload("res://ville/chemins.png"))
	for nom in Plan.ILES:
		rives[nom]=preload("res://ville/jardin/ilot.gd").trace(Plan.ILES[nom]) if nom=="Heros" else Plan.courbe(Plan.ILES[nom],true)
	# Le contour du bassin reçoit le même parapet et les mêmes collisions que le quai.
	var villa := get_node_or_null("../Luxe/Villa") as Node3D
	if villa:
		var bassin := PackedVector2Array()
		for coin in [Vector2(.59,-1.7),Vector2(4.41,-1.7),Vector2(4.41,9.5),Vector2(.59,9.5)]:
			var p := villa.transform * Vector3(coin.x,0,coin.y)
			bassin.append(Vector2(p.x,p.z))
		rives.Caserne = Geometry2D.clip_polygons(rives.Caserne,bassin)[0]
	var rond:=PackedVector2Array()
	for i in 48: rond.append(Vector2(13,-62)+Vector2.RIGHT.rotated(TAU*i/48.)*9.6)
	# La chaussée et l'île forment un seul polygone. Aucun joint coplanaire.
	for i in 2:
		var axe:=Plan.courbe(Plan.DIGUES[i])
		var nom:= "Chantier" if i==0 else "Academie"
		if i==0:
			axe.append(Vector2(-40.1,-58.5))
		else:
			axe.append(Vector2(19,-62))
		var digue:=Geometry2D.offset_polyline(axe,1.9,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND)[0]
		rives[nom]=Geometry2D.merge_polygons(rives[nom],digue)[0]
		if i==1:
			rives[nom]=Geometry2D.merge_polygons(rives[nom],rond)[0]
	preload("res://ville/quais.gd").installer(self)
	for pont in Plan.PONTS: relier(pont)
	if villa:
		var a:=villa.transform*Vector3(-.2,0,6.12)
		var b:=villa.transform*Vector3(5.2,0,6.12)
		relier([a.x,a.z,b.x,b.z,2.82,false],false,true)
	relier(Plan.SORTIE,true)
	for sortie in Plan.PONTS_PAYS:relier(sortie,true)
	for x in [-7.5,0.,7.5]:
		var z:=coupe(Vector2(x,-17),Vector2.DOWN,rives.Place)
		var p:=Vector2(x,-17+z+.68)
		ouverture_rive(p,p+Vector2(0,-8),3.2)
		ponton(point(p))
	ouverture_rive(Vector2(-41.28,-58.5),Vector2(-37.5,-58.5),3.16)
	# Raccord à la passerelle du gardien, sur l'axe est-ouest.
	for s in [-1,1]:
		obstacle(Vector3(-40.47,1,-58.5+1.55*s),Vector3(1.7,3,.18))
	for nom in rives:
		var trace:PackedVector2Array=rives[nom]
		daller(trace,nom in ["Caserne","Academie"])
		if nom=="Heros":
			# Les soubassements remplacent le quai. Ne conserver les
			# limites de rive qu'au pied de la muraille, à l'ouest.
			get_child(-1).add_to_group("interieur")
			get_child(-1).layers=1
			for i in [0,1,2,3,4]:
				var a=point(trace[i-1])
				var b=point(trace[i])
				bord(a,b)
				pose((a+b)*.5-Vector3.UP*.965,Vector3(.32,1.9,a.distance_to(b)+.03),CREME,"Dalles",Basis(Vector3.UP,atan2(b.x-a.x,b.z-a.z)))
			continue
		var contour:=trace.duplicate()
		contour.append(trace[0])
		var morceaux:Array=[contour]
		for ouverture in passages:
			var reste: Array=[]
			for partie in morceaux:
				reste.append_array(Geometry2D.clip_polyline_with_polygon(partie,ouverture))
			morceaux=reste
		for partie in morceaux:
			for i in range(1,partie.size()):
				if partie[i].distance_to(partie[i-1])>.005:
					bord(point(partie[i-1]),point(partie[i]))
		for i in trace.size():
			var a:=point(trace[i-1])
			var b:=point(trace[i])
			pose((a+b)*.5-Vector3.UP*.965,Vector3(.32,1.9,a.distance_to(b)+.03),CREME,"Dalles",Basis(Vector3.UP,atan2(b.x-a.x,b.z-a.z)))
	for rive in Plan.CONTINENT: daller(Plan.courbe(rive,true),true,true)

func grille(p:Vector2,axe:Vector2):
	repere=Transform3D(Basis(Vector3.UP,atan2(axe.x,axe.y)),point(p))
	obstacle(Vector3(0,1.45,0),Vector3(4.1,3,.22))
	for i in range(-9,10):
		pose(Vector3(i*.205,1.12,0),Vector3(.075,2.24,.08),Color("264057"))
		pose(Vector3(i*.205,2.25,0),Vector3(.11,.18,.11),OR,"Finitions")
	for y in [.24,1.93]: pose(Vector3(0,y,0),Vector3(3.9,.13,.13),BLEU)
	repere=Transform3D.IDENTITY

func ouverture_rive(a:Vector2,b:Vector2,largeur:float):
	var cote:=(b-a).normalized().orthogonal()*largeur*.5
	passages.append(PackedVector2Array([a-cote,a+cote,b+cote,b-cote]))

# Intersection signée avec le bord le plus proche de la culée nominale.
func coupe(p:Vector2,axe:Vector2,trace:PackedVector2Array)->float:
	var proche:=INF
	for i in trace.size():
		var q=Geometry2D.segment_intersects_segment(p-axe*6.,p+axe*6.,trace[i-1],trace[i])
		if q!=null:
			var t:=axe.dot(q-p)
			if absf(t)<absf(proche): proche=t
	return proche

func culée(p:Vector2,axe:Vector2,largeur:float)->float:
	var meilleur:=INF
	var ile:PackedVector2Array
	for trace in rives.values():
		var t:=coupe(p,axe,trace)
		if absf(t)<absf(meilleur):
			meilleur=t
			ile=trace
	for i in range(-4,5):
		meilleur=minf(meilleur,coupe(p+axe.orthogonal()*largeur*i/8.,axe,ile))
	return meilleur-.24

func relier(d:Array,ferme:=false,bassin:=false):
	var a:=Vector2(d[0],d[1])
	var b:=Vector2(d[2],d[3])
	var largeur:float=d[4]
	var axe:=(b-a).normalized()
	if d in [Plan.PONTS[0],Plan.PONTS[2],Plan.PONTS[3]]:
		var centre:=(a+b)*.5
		var taille:=7.6 if d==Plan.PONTS[3] else 9.
		if d==Plan.PONTS[0]:
			centre=Vector2(-28.8,8.85)
			taille=6.4
		if d==Plan.PONTS[2]:
			# La rive est maintenant au droit de la façade du passage.
			taille=6.1
			centre=centre-axe*1.45
		var rayon:=3.55 if d==Plan.PONTS[0] else 4.5
		a=centre-axe*rayon
		b=centre+axe*rayon
		ouverture_rive(a,b,largeur)
		repere=Transform3D(Basis(Vector3.UP,atan2(axe.x,axe.y)),point(centre))
		var pont=preload("res://ville/pont_couvert.gd").new()
		pont.name="PontOuest" if d==Plan.PONTS[2] else "PontEst"
		if d==Plan.PONTS[0]:
			pont.name="PontPort"
			pont.layers=preload("res://ville/jardin/zone.gd").OUEST
		else:pont.add_to_group("interieur")
		pont.transform=repere
		add_child(pont)
		pont.construire(self,taille)
		if pont.name=="PontPort":
			# Repère en mètres, indépendant de la mise à l’échelle du tablier.
			var galerie=preload("res://ville/galerie_port.gd").new()
			galerie.name="GaleriePort"
			galerie.layers=pont.layers
			galerie.transform=repere
			add_child(galerie)
			galerie.galerie()
		repere=Transform3D.IDENTITY
		return
	# Les deux appuis du pont privé sont déjà engagés dans le quai.
	# La recherche sur toute la rive prendrait le canal voisin.
	if not bassin:a+=axe*culée(a,axe,largeur)
	if not ferme and not bassin: b-=axe*culée(b,-axe,largeur)
	ouverture_rive(a,b,largeur)
	repere=Transform3D(Basis(Vector3.UP,atan2(axe.x,axe.y)),point(a))
	var longueur:=a.distance_to(b)
	var pierre:bool=d[5]
	var n:=ceili(longueur/(.48 if pierre else .31))
	var pas:=longueur/n
	var seuil:=Transform3D.IDENTITY
	if ferme:
		var nom="sud" if d==Plan.SORTIE else ("est" if a.x>0 else "ouest")
		seuil=preload("res://ville/muraille/rempart.gd").seuil(nom)
	var fleche:=minf(1.05,longueur*.105) if pierre else 0.
	for i in n:
		var u:=float(i)/n
		var v:=float(i+1)/n
		var debut:=Vector3(0,4.*fleche*u*(1.-u),i*pas)
		var fin:=Vector3(0,4.*fleche*v*(1.-v),(i+1)*pas)
		var p:=(debut+fin)*.5
		# Séparer les travées extérieures sans couper le tablier physique.
		if ferme:derriere_porte=(repere*p-seuil.origin).dot(seuil.basis.z)>.65
		var rot:=Basis(Vector3.RIGHT,-atan2(fin.y-debut.y,pas))
		var l:=debut.distance_to(fin)
		obstacle(p-rot.y*.15,Vector3(largeur,.30,l+.002),rot)
		if pierre:
			pose(p-rot.y*.155,Vector3(largeur,.31,l+.006),CREME,"Dalles",rot)
			var h:=.45+1.2*pow(absf(u*2.-1.),4)
			if not OS.has_environment("OMBRES_TMP"):
				pose(p-Vector3.UP*(.20+h*.5),Vector3(largeur-.1,h,pas+.07),SABLE,"Pierre",rot)
		else:
			pose(p-Vector3.UP*.094,Vector3(largeur,.18,l-.008),BOIS.lerp(OR,rng.randf()*.46))
		for s in [-1,1]:
			var q:=p+Vector3.RIGHT*(largeur*.5-.13)*float(s)
			obstacle(q+Vector3.UP,Vector3(.29,3,pas+.04))
			if pierre:
				pose(q+rot.y*.34,Vector3(.36,.73,l+.035),SABLE,"Pierre",rot)
				pose(q+rot.y*.72,Vector3(.49,.13,l+.04),CREME,"Pierre",rot)
				pose(q+rot.y*.61,Vector3(.4,.055,l+.04),BLEU,"Pierre",rot)
			elif i%5==0 or i==n-1:
				pose(q-Vector3.UP*.41,Vector3(.26,1.71,.26),BOIS,"Colonnes")
				pose(q+Vector3.UP*1.14,Vector3(.28,.11,.28),SABLE,"Colonnes")
	if not pierre:
		for s in [-1,1]:
			for y in [-.27,.41,.69]:
				pose(Vector3((largeur*.5-.13)*s,y,longueur*.5),Vector3(.14,.13,longueur),BOIS)
	derriere_porte=false
	if ferme: obstacle(Vector3(0,1,longueur),Vector3(largeur,3,.25))
	repere=Transform3D.IDENTITY

func ponton(p: Vector3, ouvert := false):
	obstacle(p-Vector3(0,.15,3.85),Vector3(3.2,.3,8.5))
	for i in 23:
		pose(p+Vector3(0,-.091,-.36*i),Vector3(3.2,.18,.352),BOIS.lerp(OR,rng.randf()*.47))
	for s in [-1,1]:
		obstacle(p+Vector3(1.52*s,1,-3.95),Vector3(.22,3,8.23))
		pose(p+Vector3(1.26*s,-.30,-3.93),Vector3(.25,.32,8.26),BOIS)
		for j in 4:
			var pied = p+Vector3(s*1.51,-.71,-.25-2.55*j)
			pose(pied,Vector3(.33,2.01,.33),BOIS,"Colonnes")
			for h in [1.74,1.86]:
				pose(pied+Vector3(0,h,0),Vector3(.37,.08,.37),SABLE,"Colonnes")
	if not ouvert:
		pose(p+Vector3(0,.38,-8.05),Vector3(3.2,.14,.16),BOIS)
		obstacle(p+Vector3(0,1,-8.05),Vector3(3.3,3,.19))

func disque(y: float, rayon: float, epaisseur: float, couleur: Color, type := "Colonnes"):
	pose(Vector3(0,y,0),Vector3(rayon*2,epaisseur,rayon*2),couleur,type)

func fontaine():
	var bloc := CylinderShape3D.new()
	bloc.radius = 2.45
	bloc.height = 2.
	collision(Vector3(0,.8,0),bloc)
	disque(.09,2.52,.18,SABLE)
	disque(.2,2.43,.09,CREME)
	disque(.29,2.35,.105,BLEU)
	disque(.46,2.29,.24,CREME)
	disque(.57,2.38,.1,CREME)
	disque(.63,2.20,.085,EAU,"Vasques")
	for i in 36:
		var rot := Basis(Vector3.UP,i*TAU/36.)
		pose(rot*Vector3(0,.69,2.31),Vector3(.395,.19,.32),CREME.lerp(SABLE,.2*(i%2)),"Pierre",rot)
		pose(rot*Vector3(0,.45,2.255),Vector3(.16,.16,.09),BLEU if i%3 else OR,"Pierre",rot*Basis(Vector3.BACK,PI/4))
	for etage in [[.77,.67,.26,CREME],[.97,.50,.18,OR],[1.27,.35,.55,SABLE],[1.52,.51,.19,CREME],
			[1.66,.77,.15,BLEU],[1.8,1.04,.18,CREME],[1.94,1.15,.12,OR],[2.04,1.18,.12,CREME],
			[2.26,.23,.36,BLEU],[2.49,.38,.12,OR],[2.61,.57,.15,CREME],[2.71,.59,.06,BLEU]]:
		disque(etage[0],etage[1],etage[2],etage[3])
	disque(2.12,1.115,.06,EAU,"Vasques")
	disque(2.76,.55,.06,EAU,"Vasques")
	for i in 12:
		var dir := Basis(Vector3.UP,TAU*i/12.).z
		cascade(dir,1.09,2.14,.65,.66,.041)
		if i%2==0:
			cascade(dir,.48,2.77,2.13,.37,.044)
			cascade(dir,0,2.75,2.77,.4,.028,.61)
	pose(Vector3(0,3.43,0),Vector3(.19,.28,.19),EAU,"Ecume")

func cascade(dir: Vector3, r: float, y: float, fin: float, largeur: float, rayon: float, sommet := .09):
	var a := dir*r+Vector3(0,y,0)
	for i in range(1,10):
		var t := i/9.
		var b := dir*(r+largeur*t)+Vector3(0,lerpf(y,fin,t*t)+4.*sommet*t*(1.-t),0)
		var rot := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
		pose((a+b)*.5,Vector3(rayon*2,a.distance_to(b)+.025,rayon*2),EAU,"Jets",rot)
		a = b
	pose(a,Vector3(.31,.18,.29),EAU,"Ecume")
	if y-fin > .75:
		for j in 6:
			var ecart := Vector3(rng.randf_range(-.16,.16),rng.randf_range(.04,.21),rng.randf_range(-.16,.16))
			pose(a+ecart,Vector3(.052,.085,.052),EAU,"Ecume")

func jardins():
	for coord in [[-8.6,5.5],[8.6,14.4],[-4.2,-7.2],[3.3,-7.4],[-6.3,11.8],[16,-2.2],[-12,-1.7]]:
		var p = Vector3(coord[0],0,coord[1])
		var terre = CylinderShape3D.new()
		terre.radius = .94
		terre.height = 2.
		collision(p+Vector3(0,1,0),terre)
		for h in [[.15,1.74,.3,SABLE],[.35,1.93,.15,CREME],[.44,1.65,.06,BOIS]]:
			pose(p+Vector3(0,h[0],0),Vector3(h[1],h[2],h[1]),h[3],"Colonnes")
		pose(p+Vector3(0,1.34,0),Vector3(.24,2.1,.24),BOIS,"Colonnes")
		for i in 21:
			var dir := Basis(Vector3.UP,2.4*i).z
			var y := 1.5+i*.147
			var r := 1.02-i*.0336
			pose(p+dir*r*.36+Vector3(0,y,0),Vector3(r*.87,1.16,r*.85),Color("123e29").lerp(Color("76a62d"),rng.randf()*.47+i*.0224),"Feuillage")
		for i in 16:
			var dir := Basis(Vector3.UP,2.4*i).z
			var point = p+dir*rng.randf_range(.33,.86)+Vector3(0,rng.randf_range(.55,.77),0)
			pose(point,Vector3(.51,.37,.49),Color("469433").lerp(Color("98ae28"),rng.randf()),"Feuillage")
			if i%4 != 3:
				pose(point+Vector3(rng.randf_range(-.12,.12),.15,rng.randf_range(-.12,.12)),Vector3(.245,.21,.23),[Color("ff2863"),Color("ff80a6"),Color("f63330")][(i/4+int(abs(p.x)))%3],"Feuillage")
