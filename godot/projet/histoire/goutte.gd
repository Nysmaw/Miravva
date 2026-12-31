extends RefCounted

static func modeler(goutte:Node3D):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profil:=[Vector2(0,-.61),Vector2(.33,-.55),Vector2(.53,-.39),
		Vector2(.63,-.14),Vector2(.608,.1),Vector2(.52,.3),Vector2(.35,.52),
		Vector2(.17,.79),Vector2(.055,1.03),Vector2(0,1.25)]
	for i in profil.size()-1:
		for j in 28:
			for coin in [0,1,2,2,1,3]:
				var p:Vector2=profil[i+(coin>>1)]
				var a:float=TAU*(j+(coin&1))/28.
				st.set_color(Color("0758ce").lerp(Color("49daff"),(p.y+.6)/1.85))
				st.add_vertex(Vector3(p.x*sin(a),p.y,p.x*cos(a)))
	st.index()
	st.generate_normals(true)
	var corps:=MeshInstance3D.new()
	corps.mesh=st.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.21
	corps.material_override=mat
	goutte.add_child(corps)
	for s in [-1,1]:
		var oeil=MeshInstance3D.new()
		oeil.mesh=SphereMesh.new()
		oeil.scale=Vector3(.1,.24,.08)
		oeil.position=Vector3(.2*s,.04,-.566)
		goutte.add_child(oeil)
