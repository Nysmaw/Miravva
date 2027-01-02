extends SceneTree
# Range les pièces calculées par maison.py : un maillage de près, un maillage léger de loin.
func _initialize():
	var dossier:=OS.get_environment("MAISON_TMP")
	var sortie:=OS.get_environment("MAISON_SORTIE")
	for pre in ["","loin_"]:
		var m:=ArrayMesh.new()
		for nom in ["mur","pieces","vigne"]:
			var f:=FileAccess.open(dossier+"/"+pre+nom+".bin",FileAccess.READ)
			var n:=f.get_32();var k:=f.get_32()
			if n==0:continue
			var t:=[];t.resize(Mesh.ARRAY_MAX)
			t[Mesh.ARRAY_VERTEX]=f.get_buffer(n*12).to_vector3_array()
			t[Mesh.ARRAY_NORMAL]=f.get_buffer(n*12).to_vector3_array()
			t[Mesh.ARRAY_COLOR]=f.get_buffer(n*16).to_color_array()
			t[Mesh.ARRAY_TEX_UV]=f.get_buffer(n*8).to_vector2_array()
			t[Mesh.ARRAY_TEX_UV2]=f.get_buffer(n*8).to_vector2_array()
			t[Mesh.ARRAY_INDEX]=f.get_buffer(k*4).to_int32_array()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,t)
		if pre=="":
			# Obstacles gardés avec la maison : centre et taille, en mètres.
			var o:=[]
			for v in JSON.parse_string(FileAccess.get_file_as_string(dossier+"/obstacles.json")):
				o.append([Vector3(v[0],v[1],v[2]),Vector3(v[3],v[4],v[5])])
			m.set_meta("obstacles",o)
		print(error_string(ResourceSaver.save(m,sortie+("/maison.res" if pre=="" else "/loin.res"),ResourceSaver.FLAG_COMPRESS)))
	quit()
