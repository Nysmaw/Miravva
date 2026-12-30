extends SceneTree
# Projection orthographique des silhouettes réellement utilisées par le soleil.
const PlanOmbres = preload("res://ville/projection.gd")
var pente: Vector2
var sortie: FileAccess

func _initialize():
	call_deferred("photographier")

func photographier():
	var ville = load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	pente = PlanOmbres.pente(ville.get_node("Socle/Lumiere"))
	var dossier := OS.get_environment("OMBRES_TMP")
	sortie = FileAccess.open(dossier + "/triangles", FileAccess.WRITE)
	for objet in ville.find_children("*", "GeometryInstance3D", true, false):
		if objet.visibility_range_begin > 0. or not objet.cast_shadow or ville.get_node("Socle").is_ancestor_of(objet):
			continue
		if objet is MeshInstance3D:
			projeter(objet.mesh.get_faces(), objet.global_transform)
		elif objet is MultiMeshInstance3D:
			var mm: MultiMesh = objet.multimesh
			var faces := mm.mesh.get_faces()
			for i in mm.instance_count:
				projeter(faces, objet.global_transform * mm.get_instance_transform(i))
	sortie.close()
	var cadres := {}
	for nom in PlanOmbres.ILES:
		var r: Rect2 = PlanOmbres.ILES[nom]
		cadres[nom] = [r.position.x, r.position.y, r.size.x, r.size.y]
	var fichier := FileAccess.open(dossier + "/iles.json", FileAccess.WRITE)
	fichier.store_string(JSON.stringify(cadres))
	fichier.close()
	quit()

func projeter(faces: PackedVector3Array, pose: Transform3D):
	var points := pose * faces
	var dessin := PackedVector2Array()
	for i in range(0, points.size(), 3):
		# Écarter les sols et les parties immergées. Couper les pieds au niveau du quai.
		if maxf(points[i].y, maxf(points[i+1].y, points[i+2].y)) < .025:
			continue
		for j in 3:
			var p := points[i+j]
			dessin.append(Vector2(p.x,p.z) - pente * maxf(0.,p.y))
	sortie.store_buffer(dessin.to_byte_array())
