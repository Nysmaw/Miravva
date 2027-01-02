extends SceneTree
const Modele=preload("res://ville/lointain/modele.gd")
func _initialize():run.call_deferred()
func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var groupes=Modele.selection(ville)
	var args=OS.get_cmdline_user_args()
	var chemin=args[0]
	var lecture=args.size()>1
	var f=FileAccess.open(chemin,FileAccess.READ if lecture else FileAccess.WRITE)
	for nom in groupes:
		var modele=Modele.new()
		for cle in groupes[nom]:
			var n=groupes[nom][cle]
			var a=n.mesh.surface_get_arrays(0)
			var points:PackedVector3Array=n.global_transform*a[0]
			var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX]!=null else PackedInt32Array(range(points.size()))
			print(nom," ",cle," ",points.size()," ",ids.size()/3," ",n.mesh.surface_get_format(0)," ",n.material_override!=null)
			if not lecture:
				f.store_32(points.size())
				f.store_32(ids.size())
				f.store_32(int("cull_disabled" in n.get_active_material(0).shader.code))
				f.store_buffer(points.to_byte_array())
				f.store_buffer(ids.to_byte_array())
			else:
				var count=f.get_32()
				assert(count>0 and count<=ids.size() and count%3==0)
				var indices=f.get_buffer(count*4).to_int32_array()
				# Ces deux bâtiments présentent des écarts au changement de niveau.
				if cle in ["Riche/Maison8/DeLoin","Artisans/Ceramiste/Proche"]: continue
				var mesh=reduire(n.mesh,indices)
				modele.pieces[cle]=[points.size(),n.get_aabb(),mesh]
		if lecture:
			var err=ResourceSaver.save(modele,"res://ville/lointain/"+nom+".res",ResourceSaver.FLAG_COMPRESS)
			assert(err==OK)
	if lecture: assert(f.get_position()==f.get_length())
	quit()

# Format Godot 4.6, positions XYZ puis normales et tangentes empaquetées.
# Recopier les octets évite une seconde quantification des normales.
func reduire(source,indices):
	var surface=source.get("_surfaces")[0].duplicate()
	var taille:int=surface.vertex_count
	assert(taille<65536 and surface.vertex_data.size()==20*taille)
	var sommets:PackedInt32Array=surface.vertex_data.to_int32_array()
	var attributs:PackedInt32Array=surface.attribute_data.to_int32_array()
	var pas:int=attributs.size()/taille
	assert(pas*taille==attributs.size())
	var correspondance:=PackedInt32Array()
	correspondance.resize(taille)
	correspondance.fill(-1)
	var ordre:=PackedInt32Array()
	for i in indices.size():
		var j=indices[i]
		if correspondance[j]<0:
			correspondance[j]=ordre.size()
			ordre.append(j)
		indices[i]=correspondance[j]
	var nombre:=ordre.size()
	var v:=PackedInt32Array()
	var att:=PackedInt32Array()
	v.resize(5*nombre)
	att.resize(pas*nombre)
	for i in nombre:
		var j:=ordre[i]
		for k in 3: v[i*3+k]=sommets[j*3+k]
		for k in 2: v[3*nombre+i*2+k]=sommets[3*taille+j*2+k]
		for k in pas: att[i*pas+k]=attributs[j*pas+k]
	var id:=PackedByteArray()
	id.resize(indices.size()*2)
	for i in indices.size(): id.encode_u16(i*2,indices[i])
	surface.vertex_count=nombre
	surface.vertex_data=v.to_byte_array()
	surface.attribute_data=att.to_byte_array()
	surface.index_count=indices.size()
	surface.index_data=id
	surface.erase("material")
	surface.erase("lods")
	var mesh:=ArrayMesh.new()
	mesh.set("_surfaces",[surface])
	return mesh
