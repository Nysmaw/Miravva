extends MeshInstance3D
const Dessin = preload("res://shaders/dessin.gd")
var texte: Dictionary
var vu := false
var mat := ShaderMaterial.new()

func bloc(f:FileAccess):
	var taille:=f.get_32()
	return f.get_buffer(f.get_32()).decompress(taille,FileAccess.COMPRESSION_DEFLATE)

func charger(source:ShaderMaterial):
	var f:=FileAccess.open("res://histoire/binome.bin",FileAccess.READ)
	var data:PackedByteArray=bloc(f)
	var n:=data.decode_u32(0)
	var couleurs:=data.slice(8,8+16*n).to_float32_array()
	mat.shader=source.shader
	mat.set_shader_parameter("visage_clair",true)
	mat.set_shader_parameter("cheveux_mats",true)
	mat.set_shader_parameter("visage",source.get_shader_parameter("visage"))
	mat.set_shader_parameter("sommets",n)
	var pos:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var col:=PackedColorArray()
	for cle in ["poses","normales","course_pos","course_nor"]:
		var pixels:PackedByteArray=bloc(f)
		var xyz:bool=cle in ["poses","course_pos"]
		var image:=Image.create_from_data(1024,pixels.size()/(8192 if xyz else 4096),false,Image.FORMAT_RGBAH if xyz else Image.FORMAT_RGBA8,pixels)
		mat.set_shader_parameter(cle,ImageTexture.create_from_image(image))
		if cle=="poses":
			for j in n:
				var p:=image.get_pixel(j%1024,j/1024)
				pos.append(Vector3(p.r,p.g,p.b))
				uv.append(Vector2(j%1024,j/1024))
				col.append(Color(couleurs[4*j],couleurs[4*j+1],couleurs[4*j+2],couleurs[4*j+3]))
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pos
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_COLOR]=col
	a[Mesh.ARRAY_INDEX]=data.slice(8+16*n).to_int32_array()
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	Dessin.tracer(mat)
	material_override=mat
	custom_aabb=AABB(Vector3(-.6,-.1,-.8),Vector3(1.2,1.8,1.6))

func regarder(p:Vector3):
	var d:=p-global_position
	rotation.y=atan2(d.x,d.z)
	Dessin.regler(mat,"marche",0.)
