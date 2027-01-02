extends Node3D
# Les deux adultes sont des instances du Conseil et du marché.
# On ne recolore que leur copie locale.
var h
var soleil
var teinte=-1.
const CONTACT=Vector2(-138.55,297.)

func installer(route):
	h=route
	soleil=h.find_children("*","DirectionalLight3D",false,false)[0]
	var chef=preload("res://histoire/conseil.gd").new()
	var garde=preload("res://ville/marchande.gd").new()
	for acteur in [chef,garde]:
		add_child(acteur)
		acteur.set_process(false)
		var x=CONTACT.x
		var b=CONTACT.y+(.68 if acteur==chef else -.68)
		acteur.position=h.pos(x,b)
		acteur.rotation.y=1.42 if acteur==chef else 1.75
		h.obstacles.append(Vector3(x,b,.63))
		var lot=acteur.modele if acteur==chef else acteur.corps
		var a=lot.mesh.surface_get_arrays(0)
		var couleurs=a[Mesh.ARRAY_COLOR]
		for i in couleurs.size():
			var c=couleurs[i]
			if acteur==chef:
				if c.b>c.r+.09:couleurs[i]=Color("142b52") if c.r<.15 else Color("305186")
			elif c.g>c.r or c.r>.94 and c.b>.65 or c.r>.52 and c.g<.31:
				couleurs[i]=Color("19365a") if c.r<.95 else Color("436792")
		a[Mesh.ARRAY_COLOR]=couleurs
		lot.mesh=ArrayMesh.new()
		lot.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		lot.visibility_range_end=90.
	h.secteurs.clear()
	h.indexer()
	actualiser()

func actualiser():
	var t=0. if h.cfg.get_value("ouverture","eaux_claires",false) else smoothstep(202.,278.,-h.amie.position.z)*smoothstep(8.,95.,-h.amie.position.x)
	if is_equal_approx(t,teinte):return
	teinte=t
	var env=h.cam.environment
	env.sky.sky_material.set_shader_parameter("soir",t)
	env.fog_light_color=Color("cbe5e6").lerp(Color("f3ab95"),t)
	h.terre.mat.set_shader_parameter("soir",t)
	soleil.light_color=Color.WHITE.lerp(Color("ffbb84"),t)
	soleil.look_at(Vector3(1,-1.45,.38).lerp(Vector3(.54,-.15,1.),t))
