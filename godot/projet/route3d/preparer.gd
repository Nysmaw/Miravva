extends SceneTree
func _initialize():
	var s=load("res://route3d/route.gd").new()
	s.rng.seed=21090
	s.construire()
	s.jardin()
	s.prolongement.construire()
	s.terrain()
	s.herbage()
	var p=Node3D.new()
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
	var err=ResourceSaver.save(scene,"res://route3d/paysage.scn",ResourceSaver.FLAG_COMPRESS)
	print("Paysage ",err)
	p.free()
	for n in [s.cmd.fps,s.cmd,s.corps3d,s.amie,s.cam]:n.free()
	s.free()
	quit(err)
