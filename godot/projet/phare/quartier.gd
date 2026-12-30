extends Node3D
# Le sol de l'îlot et de la digue, avec ses limites. Origine : centre de l'îlot ; la digue part vers +Z.
const R := 7.6
const X := 3.5
const FIN := 15.0
var sol := StaticBody3D.new()
var dalles := ShaderMaterial.new()

func _ready() -> void:
	dalles.shader = load("res://ville/dalles.gdshader")
	dalles.set_shader_parameter("roche", load("res://assets/roche.jpg"))
	add_child(sol)
	var c := CylinderMesh.new()
	c.top_radius = R; c.bottom_radius = R; c.height = 1.9; c.radial_segments = 48; c.rings = 0
	dessus(c, Vector3(0, -.95, 0))
	var b := BoxMesh.new()
	b.size = Vector3(3.6, 1.9, FIN - 6.2)
	dessus(b, Vector3(X, -.951, (FIN + 6.2) / 2))
	var f := CylinderShape3D.new()
	f.radius = R; f.height = 1.9
	forme(f, Vector3(0, -.95, 0))
	boite(Vector3(3.6, 1.9, FIN - 5), Vector3(X, -.95, (FIN + 5) / 2))
	boite(Vector3(3.2, .3, 7.4), Vector3(X, -.15, FIN + 3.4))
	for s in [-1, 1]:
		# À droite, le bord rond de l'îlot s'éloigne plus tôt : le mur commence plus loin en arrière.
		var debut := 5.2 if s > 0 else 6.4
		boite(Vector3(.3, 3, FIN - debut), Vector3(X + s * 1.75, 1, (FIN + debut) / 2))
		boite(Vector3(.22, 3, 7.4), Vector3(X + s * 1.56, 1, FIN + 3.4))
	for i in 40:
		var a := TAU * (i + .5) / 40
		var p := Vector3(cos(a), 0, sin(a)) * R
		if p.z > 0 and absf(p.x - X) < 1.75: continue
		boite(Vector3(.3, 3, 1.26), p + Vector3.UP, Basis(Vector3.UP, -a))

func dessus(m: Mesh, p: Vector3) -> void:
	var i := MeshInstance3D.new()
	i.mesh = m; i.position = p; i.material_override = dalles
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(i)

func boite(t: Vector3, p: Vector3, b := Basis.IDENTITY) -> void:
	var f := BoxShape3D.new()
	f.size = t
	forme(f, p, b)

func forme(f: Shape3D, p: Vector3, b := Basis.IDENTITY) -> void:
	var c := CollisionShape3D.new()
	c.shape = f; c.transform = Transform3D(b, p)
	sol.add_child(c)
