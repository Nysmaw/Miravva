extends SceneTree
func _initialize():
	var s=load("res://route3d/sol_pays/sud.gd").new()
	s.rng.seed=21090
	s.fabriquer()
	var p=Node3D.new()
	p.set_meta("volumes",s.volumes)
	var marque=MeshInstance3D.new()
	marque.mesh=BoxMesh.new()
	marque.visible=false
	marque.material_override=s.sol
	s.add_child(marque)
	p.set_meta("arbres",s.arbres)
	p.set_meta("obstacles",s.obstacles)
	for n in s.get_children():
		s.remove_child(n)
		p.add_child(n)
		n.owner=p
		if n.material_override==s.bois and not n.has_meta("arbre"):n.name="Bois"
		if n.material_override==s.sol and not p.has_node("Terrain"):n.name="Terrain"
	var scene=PackedScene.new()
	scene.pack(p)
	var err=ResourceSaver.save(scene,"res://route3d/sol_pays/paysage.scn",ResourceSaver.FLAG_COMPRESS)
	print("Paysage ",err)
	p.free()
	for n in [s.cmd.fps,s.cmd,s.corps3d,s.amie,s.cam]:n.free()
	s.terre.free()
	s.free()
	quit(err)
