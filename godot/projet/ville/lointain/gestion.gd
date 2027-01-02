extends RefCounted
const Modele = preload("res://ville/lointain/modele.gd")
# Un seul dessin actif par pièce. On conserve le même nœud, son matériau,
# son masque de rue, ses ombres fixes et les distances natives du bâtiment.
class Piece:
	var objet
	var normal:Mesh
	var reduit:Mesh
	var centre:Vector3
	var seuil:float
	var loin := false
	func regler(valeur:bool):
		if loin==valeur: return
		objet.mesh = reduit if valeur else normal
		loin = valeur

var modeles := {}
var dernier := Vector3.INF
var soleil:DirectionalLight3D
var actif := true

func ajouter(nom:String, objet, centre:Vector3, reduit:Mesh, seuil:float):
	var p := Piece.new()
	p.objet=objet
	p.centre=centre
	p.seuil=seuil
	p.normal=objet.mesh
	p.reduit=reduit
	if not modeles.has(nom): modeles[nom]=[]
	modeles[nom].append(p)

func installer(ville):
	soleil=ville.get_node("Socle/Lumiere")
	var groupes=Modele.selection(ville)
	for nom in groupes:
		var chemin="res://ville/lointain/"+nom+".res"
		if not ResourceLoader.exists(chemin): continue
		var modele=load(chemin)
		for cle in groupes[nom]:
			var n=groupes[nom][cle]
			var info=modele.pieces.get(cle)
			if not info or n.mesh.surface_get_array_len(0)!=info[0] or not n.get_aabb().is_equal_approx(info[1]): continue
			var volume:AABB=n.get_aabb()
			if n.custom_aabb==AABB(): n.custom_aabb=volume
			ajouter(nom,n,n.to_global(volume.get_center()),info[2],maxf(44.,n.visibility_range_begin+3.))
	# Les baies ont le dos scellé dans la façade. Garder les 16 segments
	# de leurs courbes, y compris au sommet des arches vues du rempart.
	var academie=ville.get_node("Academie")
	var baie=academie.get_node("Galeries/Baie").multimesh
	var a=baie.mesh.surface_get_arrays(0)
	var faces:=PackedInt32Array()
	var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	for i in range(0,ids.size(),3):
		if a[Mesh.ARRAY_NORMAL][ids[i]].z>-.99:
			faces.append_array(ids.slice(i,i+3))
	a[Mesh.ARRAY_INDEX]=faces
	var simple:=ArrayMesh.new()
	simple.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	ajouter("Academie",baie,academie.global_position,simple,56.)

func restaurer():
	if dernier==Vector3.INF: return
	for groupe in modeles.values():
		for p in groupe: p.regler(false)
	dernier=Vector3.INF

func actualiser(camera:Vector3):
	if not actif or soleil.shadow_enabled or camera.y<1. or camera.y>14.:
		restaurer()
		return
	if camera.distance_squared_to(dernier)<.25: return
	dernier=camera
	for groupe in modeles.values():
		for p in groupe:
			# Six mètres entre aller et retour évitent les bascules répétées.
			var d:float=p.seuil+(0. if p.loin else 6.)
			p.regler(camera.distance_squared_to(p.centre)>d*d)
