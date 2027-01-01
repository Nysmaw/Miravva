@tool
extends Node3D
## M03. Face avant +Z. Un lot détaillé, matériau commun aux trois boutiques.
const Modele = preload("res://ville/marchands/modele.gd")
@export_enum("Épicier", "Drapier", "Verrier") var metier := 0

func _ready():
	var lot := MeshInstance3D.new()
	lot.name = "Proche"
	var modele := Modele.new(true)
	modele.construire(metier)
	lot.mesh = modele.finir()
	lot.material_override = preload("res://ville/marchands/parement.tres")
	lot.custom_aabb = AABB(Vector3(-4.1,0,-3.6),Vector3(8.2,10.2,8.1))
	add_child(lot)
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = Vector3(7.23,6.6,6.34)
	forme.position = Vector3(0,3.3,.04)
	corps.add_child(forme)
