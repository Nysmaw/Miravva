extends RefCounted
## Rejoindre la rue si le joueur a changé d'île de sa propre initiative.
## La grille est fabriquée hors jeu avec les collisions de la ville.
const Plan=preload("res://ville/plan.gd")
var reseau:AStarGrid2D
var retour:Array[Vector2i]=[]
var destination:=Vector2i(-1,-1)
var indice:=0

func initialiser():
	var masque:Image=load("res://ville/detours.res")
	reseau=AStarGrid2D.new()
	reseau.region=Rect2i(Vector2i.ZERO,masque.get_size())
	reseau.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	reseau.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	reseau.update()
	var pixels:=masque.get_data()
	for i in pixels.size():
		if pixels[i]==0:
			reseau.set_point_solid(Vector2i(i%masque.get_width(),i/masque.get_width()))

func libre(p:Vector2i)->Vector2i:
	for rayon in 6:
		for x in range(-rayon,rayon+1):
			for y in range(-rayon,rayon+1):
				var c:=p+Vector2i(x,y)
				if reseau.is_in_boundsv(c) and not reseau.is_point_solid(c):return c
	return Vector2i(-1,-1)

func rejoindre(p:Vector3,but:Vector3)->Vector3:
	if not reseau: initialiser()
	var ici:=Plan.case_de(p)
	var fin:=Plan.case_de(but)
	if retour.is_empty() or fin.distance_to(destination)>6. or ici.distance_to(retour[indice])>4.:
		var debut:=libre(ici)
		destination=libre(fin)
		if debut.x<0 or destination.x<0:return p
		retour=reseau.get_id_path(debut,destination,true)
		indice=0
	if retour.is_empty():return p
	while indice+1<retour.size() and p.distance_to(Plan.cellule(retour[indice]))<.68:
		indice+=1
	return Plan.cellule(retour[indice])
