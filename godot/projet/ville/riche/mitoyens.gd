extends RefCounted
# Les rangées de Rues sont déjà fusionnées. Chaque raccord désigne le lot
# qui porte le maillage, et non le dernier enfant de la rangée.
const JONCTIONS=[
	["Pecheurs/Auvent","Pecheurs/Pignon",-54.6,-20.,-54.6,-15.,3.55],
	["Artisans/Tonnelier","Taverne/Taverne",-56.3,.96,-56.3,5.04,5.82],
	["Rues/Terrasse15","",-72.19,37.53,-66.2,37.12,5.57],
	["Rues/Volets9","",-66.04,37.83,-63.06,43.03,8.25],
	["Rues/Volets9","MaisonNordEst",-53.18,32.08,-50.91,36.07,5.65],
	["Rues/Volets17","Marchands/Verrier",45.281,29.94,40.702,33.818,6.43],
	["Marchands/Drapier","Marchands/Epicier",59.5,36.4,59.5,42.4,6.43],
	["Populaires/Terrasse","",42.57,49.4,39.56,55.17,5.57],
	["Luxe/Patio","",22.39,52.3,18.74,59.3,6.48]
]

static func installer(ville):
	for joint in JONCTIONS:
		var a=Vector3(joint[2],0,joint[3])
		var b=Vector3(joint[4],0,joint[5])
		for chemin in joint.slice(0,2):
			if chemin=="":continue
			var maison=ville.get_node(chemin)
			for lot in maison.get_children():
				if lot is MeshInstance3D and lot.name in ["Facade","Proche","Verre","Portee"]:
					couper(lot,lot.to_local(a),lot.to_local(b),joint[6],chemin=="Luxe/Patio")
	for nom in ["MaisonEst","Sud/MaisonProspecteur"]:
		var maison=ville.get_node(nom)
		for c in maison.find_children("*","CollisionShape3D",true,false):
			if c.position.z>2.8 and c.position.y<1.:c.free()
		for lot in maison.get_children():
			if lot is MeshInstance3D and lot.name in ["Facade","Portee"]:
				degager(lot,nom=="MaisonEst")

# Modifier la copie locale uniquement. Les pots sont fusionnés à la façade.
static func degager(lot,ocre):
	var mesh=lot.mesh
	var t=mesh.surface_get_arrays(0)
	var pts=t[Mesh.ARRAY_VERTEX]
	var ids=t[Mesh.ARRAY_INDEX]
	var couleurs=t[Mesh.ARRAY_COLOR]
	if ocre:
		var uv=t[Mesh.ARRAY_TEX_UV]
		for i in pts.size():
			if uv[i].x<.5:couleurs[i]*=Color(1.,.86,.71)
		t[Mesh.ARRAY_COLOR]=couleurs
	var gardes=PackedInt32Array()
	for i in range(0,ids.size(),3):
		var p=(pts[ids[i]]+pts[ids[i+1]]+pts[ids[i+2]])/3.
		if p.y<1.85 and (p.z>3.18 or (p.x>3.72 and p.z>2.62)):continue
		gardes.append_array(ids.slice(i,i+3))
	t[Mesh.ARRAY_INDEX]=gardes
	lot.mesh=ArrayMesh.new()
	lot.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,t)
	lot.mesh.surface_set_material(0,mesh.surface_get_material(0))

static func couper(lot,a:Vector3,b:Vector3,h:float,partiel:=false):
	var axe=a.direction_to(b)
	var normale=axe.cross(Vector3.UP)
	if normale.dot(a)<0: normale=-normale
	var longueur=a.distance_to(b)
	var mesh=lot.mesh
	var t=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=t[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=t[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		for i in points.size():indices.append(i)
	var garder=PackedInt32Array()
	# Ne pas modifier le modèle partagé. Conserver les parties du pignon
	# au-dessus de la jonction et les retours visibles de part et d'autre.
	for k in range(0,indices.size(),3):
		var u=points[indices[k]]
		var v=points[indices[k+1]]
		var w=points[indices[k+2]]
		var p=(u+v+w)/3.-a
		if p.y<h and p.dot(normale)>-.23 and p.dot(axe)>-.06 and p.dot(axe)<longueur+.06:
			# Le pignon du Patio dépasse la maison 12 aux deux extrémités.
			# Ne retirer que des triangles entièrement recouverts, jamais
			# une grande face dont seul le centre est derrière la voisine.
			if partiel:
				var couvert=true
				for sommet in [u,v,w]:
					var q:Vector3=sommet-a
					if q.y>h or q.dot(axe)<0. or q.dot(axe)>longueur or q.dot(normale)<-.23:
						couvert=false
						break
				if not couvert:
					garder.append_array(indices.slice(k,k+3))
					continue
			var n=(v-u).cross(w-u).normalized()
			if absf(n.dot(normale))>.85 or p.dot(normale)>-.018:continue
		for j in 3:garder.append(indices[k+j])
	if garder.size()==indices.size():return
	if garder.is_empty():
		lot.visible=false
		return
	t[Mesh.ARRAY_INDEX]=garder
	var copie=ArrayMesh.new()
	copie.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,t)
	copie.surface_set_material(0,mesh.surface_get_material(0))
	lot.mesh=copie
