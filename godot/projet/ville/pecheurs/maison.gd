@tool
extends Node3D
## Maison de pêcheur M01. Façade +Z, murs 6 × 5 mètres.
const Modele = preload("res://ville/pecheurs/modele.gd")
@export var pignon := false

func _ready():
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://ville/pecheurs/enduit.gdshader")
	mat.set_shader_parameter("mur", preload("res://assets/peint_mur.jpg"))
	mat.set_shader_parameter("bois", preload("res://assets/peint_bois.jpg"))
	mat.set_shader_parameter("pierre", preload("res://assets/peint_pierre.jpg"))
	for detail in [true, false]:
		var lot := MeshInstance3D.new()
		lot.name = "Proche" if detail else "DeLoin"
		var modele := Modele.new(detail)
		modele.construire(pignon)
		lot.mesh = modele.finir()
		lot.material_override = mat
		lot.custom_aabb = AABB(Vector3(-3.6,0,-3),Vector3(7.2,6.6,7))
		lot.visibility_range_begin = 0. if detail else 23.
		lot.visibility_range_end = 23. if detail else 145.
		add_child(lot)
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	limite(corps,Vector3(0,1.9,0),Vector3(6.24,3.8,5.25))
	limite(corps,Vector3(0,4.35,0),Vector3(4.4,1.1,5.1) if pignon else Vector3(6,1.1,3))
	if not pignon:
		limite(corps,Vector3(-1.75,.46,2.95),Vector3(.88,.92,.78))
		limite(corps,Vector3(1.38,.56,2.69),Vector3(.82,1.12,.34))

func limite(corps:StaticBody3D, centre:Vector3, taille:Vector3):
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = taille
	forme.position = centre
	corps.add_child(forme)
