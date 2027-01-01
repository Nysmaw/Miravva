extends SceneTree
# Lancer depuis godot avec godot --headless --path projet --script ../fabrication/masquage.gd
# puis python3 fabrication/masquage.py
func _initialize():
	generer.call_deferred()

func generer():
	var scene=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(scene)
	var regie=scene.get_node("Masquage")
	var liste:=[]
	for i in regie.maisons.size():
		var m=regie.maisons[i]
		var boite:=AABB()
		for lot in regie.lots[i]:
			boite=boite.merge(lot.transform*lot.mesh.get_aabb())
		var points:=[]
		for j in 8:
			var p:Vector3=m.to_global(boite.grow(.15).get_endpoint(j))
			points.append([p.x,p.y,p.z])
		liste.append([String(m.name),m.global_position.x,m.global_position.z,m.global_rotation.y,points])
	print("Maisons ",liste.size())
	var f=FileAccess.open(ProjectSettings.globalize_path("res://")+"../fabrication/volumes.tmp",FileAccess.WRITE)
	f.store_string(JSON.stringify([regie.signature(),liste]))
	f.close()
	quit()
