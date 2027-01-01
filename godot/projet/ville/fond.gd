extends RefCounted

const Plan=preload("res://ville/plan.gd")
const OUEST=1
const EST=2
const CENTRE=4
const CHANTIER=8
const ACADEMIE=16
const TOUS=OUEST|EST|CENTRE|CHANTIER|ACADEMIE
const SECTEURS={"Taverne":OUEST,"Chantier":CHANTIER,"Marche":EST,"Academie":ACADEMIE,"Place":CENTRE}
var groupes={OUEST:[],EST:[],CENTRE:[],CHANTIER:[],ACADEMIE:[]}
var secteurs={}
var caserne:PackedVector2Array
var coeur:PackedVector2Array
var ruelle=PackedVector2Array()
var masque=0
var socle

func installer(ville,indices):
	socle=ville.get_node("Socle")
	caserne=Plan.courbe(Plan.ILES.Caserne,true)
	coeur=Geometry2D.offset_polygon(caserne,-1.)[0]
	for p in ville.get_node("Riche").plan.ruelle.axe:
		ruelle.append(Vector2(p[0],p[1]))
	var iles={}
	for nom in SECTEURS:iles[nom]=Plan.courbe(Plan.ILES[nom],true)
	for racine in ville.get_children():
		# La maison fleurie reste visible depuis le sud après son transfert à la fontaine.
		if racine.name in ["Socle","Muraille","HotelDeVille","QuartierDuPhare","Quartier","Masquage","MaisonNordEst"]:continue
		for lot in racine.find_children("*","GeometryInstance3D",true,false):
			# Les lots de pierre et de colonnes contiennent aussi des ponts.
			if racine.name=="Place" and not lot.name in ["Jets","Ecume","Vasques","Feuillage","Finitions"]:continue
			var centre=lot.to_global(lot.get_aabb().get_center())
			var secteur=CENTRE if racine.name=="AtelierLou" else 0
			for nom in iles:
				if Geometry2D.is_point_in_polygon(Vector2(centre.x,centre.z),iles[nom]):
					secteur=SECTEURS[nom]
					break
			if secteur:
				secteurs[lot]=secteur
				groupes[secteur].append([lot,lot.layers,indices.get(lot,0)])

func sud(p:Vector3,marge:float)->bool:
	var q=Vector2(p.x,p.z)
	if p.z>=55.+marge and p.z<=64. and absf(p.x-(4.9-.38*(p.z-55.)))<3.-marge:return true
	if p.z>=86. and p.z<=96. and absf(p.x+2.)<2.6-marge:return true
	if p.z>=55. and Geometry2D.is_point_in_polygon(q,coeur if marge>0. else caserne):return true
	if p.x>=28.+marge and p.x<=38.-marge and p.z>48.:
		for i in range(1,ruelle.size()):
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q,ruelle[i-1],ruelle[i]))<3.-marge:return true
	return false

func choix(h:Vector3,c:Vector3)->int:
	if h.y>2.2:
		if minf(h.z,c.z)<=57.+(0. if masque else 1.):return 0
		var m=CENTRE
		# Les toits de la Taverne et de l’Académie émergent derrière les
		# maisons. Sur la muraille, garder leurs silhouettes.
		# Conserver les deux perspectives au droit de la porte sud.
		if maxf(h.x,c.x)<(0. if masque&EST else -1.):m|=EST
		if minf(h.x,c.x)>(16. if masque&CHANTIER else 17.):m|=CHANTIER
		return m
	var marge=0. if masque==TOUS else 1.
	return TOUS if sud(h,marge) and sud(c,marge) else 0

# Tout reste en mémoire. Réactiver les lots avant de franchir la limite
# en projetant les deux déplacements sur un dixième de seconde.
var dernier_oeil:Vector3
var dernier_heros:Vector3
func anticiper(h:Vector3,c:Vector3,dt:float)->int:
	var resultat=choix(h,c)
	if dt>0. and resultat:
		var avance=.1/maxf(dt,.008)
		var pas=((h-dernier_heros)*avance).limit_length(.6)
		var bras=((c-dernier_oeil)*avance).limit_length(1.)
		resultat&=choix(h+pas,c+bras)
	dernier_oeil=c
	dernier_heros=h
	return resultat

func appliquer(nouveau:int,table:int):
	var delta=masque^nouveau
	masque=nouveau
	for secteur in groupes:
		if delta&secteur:
			for entree in groupes[secteur]:
				entree[0].layers=0 if (secteur&masque or table&entree[2]) else entree[1]
