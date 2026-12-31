extends SceneTree
# Construire hors ligne les seules extensions. Les maillages identiques
# restent partagés dans chaque PackedScene, avec leurs distances de visibilité.
func _initialize():run.call_deferred()
func run():
	for lieu in ["sud","fort"]:
		var scene=load("res://route3d/essai/"+lieu+".tscn").instantiate()
		root.add_child(scene)
		var sortie=Node3D.new()
		var zones=[]
		for z in scene.zones:zones.append([z[0].get_index()-scene.premier,z[1],z[2]])
		sortie.set_meta("zones",zones)
		sortie.set_meta("arbres",scene.arbres.slice(scene.debut_arbres))
		sortie.set_meta("obstacles",scene.obstacles.slice(scene.debut_obstacles))
		sortie.set_meta("volumes",scene.volumes)
		while scene.get_child_count()>scene.premier:
			var n=scene.get_child(scene.premier)
			n.reparent(sortie,false)
			n.owner=sortie
		var reg=PackedScene.new()
		assert(reg.pack(sortie)==OK)
		var fichier="res://route3d/essai/"+("camp.scn" if scene.fort else "foret.scn")
		var code=ResourceSaver.save(reg,fichier,ResourceSaver.FLAG_COMPRESS)
		if code!=OK:quit(1);return
		print(fichier," ",sortie.get_child_count()," pièces")
		sortie.free()
		scene.free()
	quit()
