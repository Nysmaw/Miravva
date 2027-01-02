extends Resource
# Maquette découpée aux limites des masques du quartier.
@export var pieces:Dictionary = {}

static func selection(ville):
	var ilots = ville.get_node("Masquage").ilots
	var resultat := {}
	var index := 0
	for n in ville.find_children("*","MeshInstance3D",true,false):
		if not n.mesh is ArrayMesh or n.mesh.get_surface_count()!=1 or n.visibility_range_end>0: continue
		if n.name in ["Portee","Ombre"]: continue
		var m = n.get_active_material(0)
		if not m is ShaderMaterial or not m.shader: continue
		if not m.shader.resource_path in ["res://ville/pecheurs/enduit.gdshader","res://shaders/maison.gdshader","res://shaders/loin.gdshader","res://ville/matiere.gdshader"]: continue
		if n.mesh.surface_get_array_len(0)<1900: continue
		var cle := str(ville.get_path_to(n))
		var nom = ilots.ile(n.to_global(n.get_aabb().get_center()))
		if n.get_parent().name=="Quartier":
			nom="Heros"
			cle="Quartier/"+str(index)
			index+=1
		elif "@" in cle: continue
		if nom=="": continue
		if not resultat.has(nom): resultat[nom]={}
		resultat[nom][cle]=n
	return resultat
