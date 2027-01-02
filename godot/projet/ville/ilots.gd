extends RefCounted
## Niveaux résidents. Aucun retrait de nœud, corps physique ou couche de rendu.
const Plan = preload("res://ville/plan.gd")
enum { PROCHE, VOISIN, LOIN }
# Les dix ponts dans l'ordre de Plan.PONTS, puis les deux digues.
const LIENS = [
	["Place","Taverne"], ["Taverne","Chantier"], ["Taverne","Heros"],
	["Heros","Prospecteur"], ["Place","Prospecteur"], ["Prospecteur","Caserne"],
	["Prospecteur","Marche"], ["Place","Marche"], ["Place","Academie"], ["Academie","Marche"],
	["Chantier","PhareOuest"], ["Academie","PhareEst"]
]
var rives: Dictionary
var centres := {}
var phares := {}
var niveaux := {}
var formes := []
var maisons := []
var taverne
var attente := 0.
var dernier := Vector3.INF
var oeil := Vector3.INF

func installer(ville, candidats):
	rives = ville.get_node("Place").rives
	phares = {"PhareOuest":ville.get_node("QuartierDuPhare").global_position,
		"PhareEst":ville.get_node("PhareEteint").global_position}
	centres = {"Academie":ville.get_node("Academie").global_position,
		"Place":ville.get_node("Place").global_position, "PhareEst":phares.PhareEst}
	taverne = ville.get_node("Taverne")
	for m in candidats:
		if m.is_processing() and m.get_script() and m.get_script().resource_path.get_file()=="maison.gd":
			maisons.append([m, ile(m.global_position)])
	# Uniquement les petits volumes courbes, jamais les façades, ponts ni lots multi-îlots.
	for racine in ["Academie","AtelierLou","Place"]:
		for lot in ville.get_node(racine).find_children("*","MultiMeshInstance3D",true,false):
			if lot.name not in ["Rameaux","Fleurs","Colonne","Axes","Astres","Jets","Ecume"]:
				continue
			var base = lot.multimesh.mesh
			if not (base is SphereMesh or base is CylinderMesh): continue
			var variantes = [base]
			for facteur in [.8,.6]:
				var simple = base.duplicate()
				simple.radial_segments = maxi(4,roundi(base.radial_segments*facteur))
				if simple is SphereMesh: simple.rings = maxi(1, floori(base.rings*facteur))
				simple.get_rid()
				variantes.append(simple)
			formes.append([lot.multimesh, "PhareEst" if racine=="AtelierLou" else racine, variantes])

func ile(p:Vector3) -> String:
	var v := Vector2(p.x,p.z)
	for nom in phares:
		var centre:Vector3 = phares[nom]
		if v.distance_squared_to(Vector2(centre.x,centre.z))<100.: return nom
	# Ponton de la maison du gardien, distinct de la rive du chantier.
	if v.x>=-41. and v.x<=-19. and absf(v.y+58.5)<2.: return "PhareOuest"
	for nom in rives:
		if Geometry2D.is_point_in_polygon(v,rives[nom]): return nom
	return ""

func appliquer(suivants:Dictionary, cible:Vector3):
	for f in formes:
		var n: int = suivants.get(f[1],PROCHE)
		if n != niveaux.get(f[1],PROCHE): f[0].mesh = f[2][n]
	for entree in maisons:
		var m = entree[0]
		# Au-delà de 18 m ces scripts se contentent de rétablir visible.
		var actif:bool = suivants.get(entree[1],PROCHE)==PROCHE or m.global_position.distance_squared_to(cible)<400.
		if actif != m.is_processing():
			m.set_process(actif)
			if actif: m._process(0.)
			else: m.visible = true
	var rythme:int = suivants.get("Taverne",PROCHE)
	if rythme != niveaux.get("Taverne",PROCHE):
		taverne.set_process(rythme==PROCHE)
		attente = 0.
	niveaux = suivants

func restaurer():
	if not niveaux.is_empty(): appliquer({},Vector3.ZERO)
	dernier = Vector3.INF

func actualiser(h:Vector3, camera:Vector3, cible:Vector3, dt:float):
	if h.y>2.2 or camera.y>4.5 or camera.y<1.5:
		restaurer()
		return
	if h.distance_squared_to(dernier)>.25 or camera.distance_squared_to(oeil)>1.:
		dernier = h
		oeil = camera
		var proches := {}
		for p in [h,camera]:
			var nom := ile(p)
			if nom!="": proches[nom]=true
		var v := Vector2(h.x,h.z)
		for i in Plan.PONTS.size():
			var a = Plan.PONTS[i]
			if v.distance_squared_to(Geometry2D.get_closest_point_to_segment(v,Vector2(a[0],a[1]),Vector2(a[2],a[3])))<36.:
				for nom in LIENS[i]: proches[nom]=true
		if proches.is_empty():
			restaurer()
			return
		var suivants := {}
		for nom in rives: suivants[nom] = LOIN
		for nom in phares: suivants[nom] = LOIN
		for nom in proches: suivants[nom] = PROCHE
		for lien in LIENS:
			if proches.has(lien[0]) or proches.has(lien[1]):
				for nom in lien: suivants[nom] = mini(suivants[nom],VOISIN)
		# Une caméra au bord du quai peut voir en gros plan la rive opposée.
		for nom in centres:
			var rayon := 33. if nom=="Academie" else 21.
			if niveaux.get(nom,LOIN)==PROCHE: rayon += 2.
			if camera.distance_squared_to(centres[nom])<rayon*rayon: suivants[nom]=PROCHE
		appliquer(suivants,cible)
	if niveaux.get("Taverne",PROCHE)==VOISIN:
		attente += dt
		if attente>=.1:
			taverne._process(attente)
			attente = 0.
