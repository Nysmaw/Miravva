@tool
extends Node3D
## M03. Face avant +Z. Un lot par niveau de détail, matériau commun aux trois boutiques.
const Modele = preload("res://ville/marchands/modele.gd")
@export_enum("Épicier", "Drapier", "Verrier") var metier := 0

func _ready():
	for detail in [true,false]:
		var lot := MeshInstance3D.new()
		lot.name = "Proche" if detail else "DeLoin"
		var modele := Modele.new(detail)
		modele.construire(metier)
		lot.mesh = modele.finir()
		lot.material_override = preload("res://ville/marchands/parement.tres")
		lot.custom_aabb = AABB(Vector3(-4.1,0,-3.6),Vector3(8.2,10.2,8.1))
		lot.visibility_range_begin = 0. if detail else 23.
		lot.visibility_range_end = 23. if detail else 145.
		add_child(lot)
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = Vector3(7.23,6.6,6.34)
	forme.position = Vector3(0,3.3,.04)
	corps.add_child(forme)
