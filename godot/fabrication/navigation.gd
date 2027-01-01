extends SceneTree
# Grille de repli quand le joueur a quitté l'itinéraire de la mission.
const Plan=preload("res://ville/plan.gd")
func _initialize():
	run.call_deferred()

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	await physics_frame
	await physics_frame
	var espace=ville.get_world_3d().direct_space_state
	var exclure=[ville.get_node("Socle/Heros").get_rid()]
	var sonde=PhysicsShapeQueryParameters3D.new()
	sonde.shape=SphereShape3D.new()
	sonde.shape.radius=.34
	sonde.exclude=exclure
	sonde.collision_mask=1
	var grille:=Image.create(320,340,false,Image.FORMAT_L8)
	for i in grille.get_width():
		for j in grille.get_height():
			var p:=Plan.cellule(Vector2i(i,j))
			var sol=espace.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2.15,p-Vector3.UP*.1,1,exclure))
			if sol.is_empty(): continue
			sonde.transform=Transform3D(Basis.IDENTITY,sol.position+Vector3.UP*.62)
			if not espace.intersect_shape(sonde,1).is_empty():continue
			sonde.transform.origin+=Vector3.UP*.48
			if espace.intersect_shape(sonde,1).is_empty(): grille.set_pixel(i,j,Color.WHITE)
	ResourceSaver.save(grille,"res://ville/detours.res",ResourceSaver.FLAG_COMPRESS)
	quit()
