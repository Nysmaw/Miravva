@tool
extends Node3D
## M05, palais du canal, 8 × 7 m.
const Modele = preload("res://ville/palais/modele.gd")
@export var tourelle := false

const MURS := AABB(Vector3(-4.09,0,-3.59),Vector3(8.18,9.3,7.23))
var socle

func _ready():
	for detail in [true,false]:
		var lot := MeshInstance3D.new()
		lot.name = "Proche" if detail else "DeLoin"
		var modele := Modele.new(detail)
		modele.construire(tourelle)
		lot.mesh = modele.finir()
		lot.material_override = preload("res://ville/palais/chaux.tres")
		lot.visibility_range_begin = 0. if detail else 26.
		lot.visibility_range_end = 26. if detail else 145.
		add_child(lot)
	# Le socle efface automatiquement les deux lots si la caméra entre dans le mur.
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = MURS.size
	forme.position = MURS.get_center()
	corps.add_child(forme)
	socle = get_node_or_null("../../Socle")
	process_priority = 10
	set_process(not Engine.is_editor_hint() and socle != null)

# Dans la ruelle, la caméra peut déjà avoir dépassé un coin qui cache encore le héros.
func _process(_dt: float):
	if not socle.cam.is_current() or global_position.distance_squared_to(socle.cible) > 324.0:
		visible = true
		return
	var cible: Vector3 = socle.heros.get_global_transform_interpolated().origin + Vector3.UP
	visible = MURS.intersects_segment(to_local(socle.cam.global_position), to_local(cible)) == null
