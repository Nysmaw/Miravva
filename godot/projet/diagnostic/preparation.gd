extends RefCounted
var progression:ProgressBar

# La scène réelle conserve ses couches, ses maillages et ses matériaux.
# Seules les références des ressources sont partagées avec le monde temporaire.
func preparer(ville):
	var debut=Time.get_ticks_msec()
	var vp=ville.get_viewport()
	var e=SubViewport.new()
	e.own_world_3d=true
	e.size=Vector2i(48,48)
	e.msaa_3d=vp.msaa_3d
	e.scaling_3d_scale=vp.scaling_3d_scale
	e.render_target_update_mode=SubViewport.UPDATE_DISABLED
	ville.add_child(e)
	var cam=Camera3D.new()
	cam.environment=ville.get_node("Socle/Air").environment
	e.add_child(cam)
	var soleil=ville.get_node("Socle/Lumiere")
	var copie=soleil.duplicate(0)
	e.add_child(copie)
	copie.global_transform=soleil.global_transform
	var masque=ville.get_node("Masquage")
	var variantes={}
	for groupe in masque.lointain.modeles.values():
		for p in groupe:variantes[p.objet]=[p.normal,p.reduit]
	for f in masque.ilots.formes:variantes[f[0]]=f[2]
	var file=[]
	for source in ville.find_children("*","GeometryInstance3D",true,false):
		if source is MeshInstance3D and source.mesh:
			for m in variantes.get(source,[source.mesh]):file.append([source,m])
		elif source is MultiMeshInstance3D and source.multimesh and source.multimesh.mesh and source.multimesh.instance_count:
			var mm=source.multimesh
			for m in variantes.get(mm,[mm.mesh]):file.append([source,m])
	var lot=Node3D.new()
	e.add_child(lot)
	for i in file.size():
		var source=file[i][0]
		var mesh=file[i][1]
		var objet
		if source is MeshInstance3D:
			objet=MeshInstance3D.new()
			objet.mesh=mesh
			for k in mini(source.get_surface_override_material_count(),mesh.get_surface_count()):
				objet.set_surface_override_material(k,source.get_surface_override_material(k))
		else:
			objet=MultiMeshInstance3D.new()
			var mm=source.multimesh
			if mm.mesh!=mesh:
				mm=mm.duplicate()
				mm.mesh=mesh
			objet.multimesh=mm
		objet.material_override=source.material_override
		objet.material_overlay=source.material_overlay
		var boite=objet.get_aabb()
		var taille=1./maxf(.01,boite.get_longest_axis_size())
		objet.scale=Vector3.ONE*taille
		objet.position=Vector3(0,0,-2)-boite.get_center()*taille
		lot.add_child(objet)
		if lot.get_child_count()>=96 or i+1==file.size():
			if progression:progression.value=45.*(i+1)/file.size()
			e.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			for enfant in lot.get_children():enfant.free()
	e.queue_free()
	await panoramas(ville)
	var ms=Time.get_ticks_msec()-debut
	print("Préparation ville ",file.size()," lots en ",ms," ms")
	return ms

# Les vrais lots dans leur monde couvrent aussi les variantes dépendant de
# l'éclairage, des couches et de la profondeur, notamment au débouché du pont.
func panoramas(ville):
	var vp=ville.get_viewport()
	var avant=vp.get_camera_3d()
	var cam=Camera3D.new()
	cam.cull_mask=(1<<20)-1
	cam.fov=83
	cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	ville.add_child(cam)
	cam.make_current()
	for p in [Vector3(-32,2,41),Vector3(-12,2,45),Vector3(4,2,49),Vector3(5,2,23),Vector3(8,2,-4),Vector3(-6,2,2),Vector3(-33,2,9),Vector3(50,2,20),Vector3(-44,2,-11),Vector3(-5,5,80)]:
		var but=Vector3.ZERO if p.z>48 or p.x>40 or p.z<0 else (Vector3(3,1,48) if p.z>35 else Vector3(-42,2,10))
		if progression:progression.value+=5.5
		cam.look_at_from_position(p,but)
		await RenderingServer.frame_post_draw
	avant.make_current()
	cam.queue_free()
	await RenderingServer.frame_post_draw

func charger(ville):
	var arbre=ville.get_tree()
	var pause=arbre.paused
	var rideau=CanvasLayer.new()
	rideau.layer=127
	rideau.process_mode=Node.PROCESS_MODE_ALWAYS
	ville.add_child(rideau)
	var fond=ColorRect.new()
	fond.color=Color(.05,.2,.3)
	rideau.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var titre=Label.new()
	titre.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titre.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	titre.text="Port-Écume"
	fond.add_child(titre)
	titre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var barre=ProgressBar.new()
	barre.show_percentage=false
	fond.add_child(barre)
	barre.set_anchor_and_offset(SIDE_LEFT,.3,0)
	barre.set_anchor_and_offset(SIDE_RIGHT,.7,0)
	barre.set_anchor_and_offset(SIDE_TOP,.5,26)
	barre.set_anchor_and_offset(SIDE_BOTTOM,.5,32)
	progression=barre
	arbre.paused=true
	await RenderingServer.frame_post_draw
	var ms=await preparer(ville)
	ville.set_meta("preparation_ms",ms)
	ville.get_node("Socle").passage.amorce=true
	rideau.queue_free()
	arbre.paused=pause
