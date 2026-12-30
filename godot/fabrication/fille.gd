extends SceneTree
# Atelier indépendant du jeu. Les deux matériaux reçoivent les mêmes phases.
const A = "res://assets/"
var dossier = OS.get_environment("SORTIE")+"/"
var acteurs = []

func _initialize():
	photos.call_deferred()

func modele(fille:bool):
	var i = MeshInstance3D.new()
	var mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/heros.gdshader")
	mat.set_shader_parameter("visage",load(A+"visage.png"))
	var prefixe = dossier+"fille" if fille else A+"heros"
	var fichier
	var n
	if fille:
		fichier = FileAccess.open(prefixe+".meshbin",FileAccess.READ)
		n = fichier.get_32()
	else:
		var s = load(A+"heros.glb").instantiate()
		i.mesh = s.find_children("*","MeshInstance3D",true,false)[0].mesh
		n = i.mesh.surface_get_array_len(0)
		s.free()
	mat.set_shader_parameter("sommets",n)
	for entree in [["poses","_pos",8],["normales","_nor",4],["course_pos","_course_pos",8],["course_nor","_course_nor",4]]:
		var data = FileAccess.get_file_as_bytes(prefixe+entree[1]+".bin")
		var format = Image.FORMAT_RGBAH if entree[2]==8 else Image.FORMAT_RGBA8
		var image = Image.create_from_data(1024,data.size()/(1024*entree[2]),false,format,data)
		mat.set_shader_parameter(entree[0],ImageTexture.create_from_image(image))
		if fille and entree[0]=="poses":
			var indices = fichier.get_32()
			var couleurs = fichier.get_buffer(16*n).to_float32_array()
			var arrays = []
			arrays.resize(Mesh.ARRAY_MAX)
			var pos = PackedVector3Array()
			var uv = PackedVector2Array()
			var col = PackedColorArray()
			for j in n:
				var p = image.get_pixel(j%1024,j/1024)
				pos.append(Vector3(p.r,p.g,p.b))
				uv.append(Vector2(j%1024,j/1024))
				col.append(Color(couleurs[4*j],couleurs[4*j+1],couleurs[4*j+2],couleurs[4*j+3]))
			arrays[Mesh.ARRAY_VERTEX] = pos
			arrays[Mesh.ARRAY_TEX_UV] = uv
			arrays[Mesh.ARRAY_COLOR] = col
			arrays[Mesh.ARRAY_INDEX] = fichier.get_buffer(indices*4).to_int32_array()
			i.mesh = ArrayMesh.new()
			i.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	i.material_override = mat
	i.position.x = .38 if fille else -.38
	root.add_child(i)
	acteurs.append(i)

func photos():
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.58
	camera.position = Vector3(0,.66,4)
	root.add_child(camera)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("c5dcdf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b1cae1")
	env.ambient_light_energy = .49
	camera.environment = env
	for cote in [-1,1]:
		var soleil = DirectionalLight3D.new()
		soleil.rotation_degrees = Vector3(-35, -35 if cote<0 else 136,0)
		soleil.light_energy = .69 if cote<0 else .43
		soleil.light_color = Color("ffedce") if cote<0 else Color("def8ff")
		root.add_child(soleil)
	modele(false)
	modele(true)
	for vue in [["face",0,0,0],["dos",180,0,0],["profil",90,0,0],["marche",50,1,1],["course",72,2,14]]:
		for i in acteurs:
			camera.size = 1.96 if vue[0]=="course" else 1.58
			i.position.x = sign(i.position.x)*(.51 if vue[0]=="course" else .38)
			i.rotation_degrees.y = vue[1]
			var m = i.material_override
			m.set_shader_parameter("marche",float(vue[2]>0))
			m.set_shader_parameter("course",float(vue[2]==2))
			m.set_shader_parameter("pose",vue[3]/30.)
			m.set_shader_parameter("phase_course",vue[3]/30.)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(dossier+vue[0]+".jpg",.98)
	quit()
