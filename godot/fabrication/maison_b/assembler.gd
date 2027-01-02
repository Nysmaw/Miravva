extends SceneTree
# Range les pièces calculées par maison.py dans un seul maillage : murs, pièces, bougainvillier.
func _initialize():
	var m:=ArrayMesh.new()
	for nom in ["mur","pieces","vigne"]:
		var f:=FileAccess.open(OS.get_environment("MAISON_TMP")+"/"+nom+".bin",FileAccess.READ)
		var n:=f.get_32();var k:=f.get_32()
		var t:=[];t.resize(Mesh.ARRAY_MAX)
		t[Mesh.ARRAY_VERTEX]=f.get_buffer(n*12).to_vector3_array()
		t[Mesh.ARRAY_NORMAL]=f.get_buffer(n*12).to_vector3_array()
		t[Mesh.ARRAY_COLOR]=f.get_buffer(n*16).to_color_array()
		t[Mesh.ARRAY_TEX_UV]=f.get_buffer(n*8).to_vector2_array()
		t[Mesh.ARRAY_TEX_UV2]=f.get_buffer(n*8).to_vector2_array()
		t[Mesh.ARRAY_INDEX]=f.get_buffer(k*4).to_int32_array()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,t)
	print(error_string(ResourceSaver.save(m,"res://ville/maison_b/maison.res",ResourceSaver.FLAG_COMPRESS)))
	quit()
