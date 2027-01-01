extends SceneTree
func _initialize():run.call_deferred()
func run():
	var h=load("res://route3d/voyage.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	h.exploration=true
	h.prolongement.dit=true
	var f=FileAccess.open(OS.get_environment("TRACE"),FileAccess.READ)
	f.get_line()
	var vus={}
	var groupes={}
	for l in h.find_children("*","Label3D",true,false):
		var nom="Panneau "+l.text
		groupes[nom]=[[l,l.global_transform*l.get_aabb()]]
	for m in h.find_children("*","MeshInstance3D",true,false):
		if not m.mesh:continue
		var mat=m.get_active_material(0)
		if not mat:continue
		var nom=mat.shader.resource_path.get_file() if mat is ShaderMaterial else mat.get_class()
		if mat is StandardMaterial3D:nom+=str([mat.shading_mode,mat.transparency,mat.vertex_color_use_as_albedo])
		if not groupes.has(nom):groupes[nom]=[]
		groupes[nom].append([m,m.global_transform*m.get_aabb()])
	var p=h.distance_sol(h.amie.position)
	while f.get_position()<f.get_length():
		var tab=f.get_csv_line()
		if tab.size()<6:break
		var q=Vector2(-2.-float(tab[3]),float(tab[4])-96.)
		var d=q-p
		h.amie.position=h.pos(q.x,q.y)
		h.cmd.yaw=atan2(-d.x,d.y)
		h.recul=1.
		h.cadrer()
		h.sources.actualiser(h.amie.position,1./15.)
		p=q
		var plans=h.cam.get_frustum()
		var oeil=h.cam.position
		for nom in groupes:
			if vus.has(nom):continue
			for info in groupes[nom]:
				var m=info[0]
				if not m.visible:continue
				var a=info[1] if nom!="souffle.gdshader" else m.global_transform*m.get_aabb()
				var dist=a.get_center().distance_to(oeil)
				if m.visibility_range_end>0 and dist>m.visibility_range_end-m.visibility_range_end_margin:continue
				var ok=true
				for plan in plans:
					if plan.is_point_over(a.get_support(-plan.normal)):
						ok=false
						break
				if ok:
					print(tab[0]," ",nom," ",q," d ",dist," limite ",m.visibility_range_end)
					vus[nom]=true
					break
	quit()
