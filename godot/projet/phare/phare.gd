extends Node3D
# Le phare. Allumé : la lampe brille et deux faisceaux tournent. Éteint : la lampe est grise.
@export var allume := true
var faisceau: Node3D

func _ready() -> void:
	if not allume:
		set_process(false)
		var gris := StandardMaterial3D.new()
		gris.albedo_color = Color(.23, .27, .30)
		$Phare/Lueur.material_override = gris
		var m: ShaderMaterial = $Phare/DeLoin.material_override.duplicate()
		m.set_shader_parameter("allume", 0.0)
		$Phare/DeLoin.material_override = m
		return
	faisceau = Node3D.new()
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	for c in [1.0, -1.0]:
		for i in N:
			for k in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = TAU * (i + k[1]) / N
				var l: float = lerpf(.5, 26.0, k[0])
				var r: float = lerpf(.32, 3.0, k[0])
				s.set_uv(Vector2(k[0], 0))
				s.set_normal(Vector3(0, sin(a), cos(a)))
				s.add_vertex(Vector3(l * c, r * sin(a) - l * .035, r * cos(a)))
	var f := MeshInstance3D.new()
	f.mesh = s.commit()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/faisceau.gdshader")
	f.material_override = mat
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	faisceau.position.y = 10.6
	faisceau.add_child(f)
	add_child(faisceau)

func _process(dt: float) -> void:
	faisceau.rotation.y += dt * .45
