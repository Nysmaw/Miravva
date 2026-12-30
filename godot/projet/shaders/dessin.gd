extends RefCounted

# Les deux passes partagent les mêmes textures, sans recopier les images.
static func tracer(mat:ShaderMaterial):
	var contour := ShaderMaterial.new()
	contour.shader = preload("res://shaders/trait.gdshader")
	for cle in ["poses","normales","course_pos","course_nor","sommets"]:
		var valeur = mat.get_shader_parameter(cle)
		if valeur != null:
			contour.set_shader_parameter(cle,valeur)
	mat.next_pass = contour

static func regler(mat:ShaderMaterial,cle:StringName,valeur:float):
	mat.set_shader_parameter(cle,valeur)
	mat.next_pass.set_shader_parameter(cle,valeur)
