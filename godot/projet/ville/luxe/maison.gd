@tool
extends Node3D
## M08, demeures de 10 × 9 m.
const Modele = preload("res://ville/luxe/modele.gd")
@export_enum("Patio","Villa","Jardin") var variante := 0
# Les collisions sont réduites une à une : un corps physique ne doit pas être mis à l’échelle.
@export var taille := 1.0

var obstacles: Array[CollisionShape3D] = []
var socle

func _ready():
	var lot := MeshInstance3D.new()
	lot.name = "Proche"
	var modele := Modele.new(true)
	modele.construire(variante)
	lot.mesh = modele.finir()
	lot.scale = Vector3.ONE*taille
	lot.material_override = preload("res://ville/luxe/chaux.tres")
	add_child(lot)
	# Le socle efface automatiquement le lot si la caméra entre dans le mur.
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	if variante==0:
		boite(corps,Vector3(0,3.25,-2.67),Vector3(10.1,6.5,3.85))
		for s in [-1,1]:
			boite(corps,Vector3(s*3.81,3.25,1.9),Vector3(2.48,6.5,5.35))
		boite(corps,Vector3(0,.39,1.94),Vector3(1.48,.78,1.48))
	else:
		boite(corps,Vector3(0,4.84,0),Vector3(10.1,9.68,9.14))
	socle = get_node_or_null("../../Socle")
	process_priority = 10
	set_process(not Engine.is_editor_hint() and socle != null)

func boite(corps:StaticBody3D,p:Vector3,dimensions:Vector3,angle:=0.):
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = dimensions*taille
	forme.position = p*taille
	forme.rotation.y = angle
	corps.add_child(forme)
	obstacles.append(forme)

# Tester les volumes séparément pour conserver le patio quand le héros le traverse.
func _process(_dt:float):
	if socle.cam.is_current() and global_position.distance_squared_to(socle.cible)<324.:
		var but:Vector3 = socle.heros.get_global_transform_interpolated().origin+Vector3.UP
		for forme in obstacles:
			var dimensions:Vector3 = forme.shape.size
			var volume := AABB(-dimensions*.5,dimensions)
			if volume.intersects_segment(forme.to_local(socle.cam.global_position),forme.to_local(but)) != null:
				visible = false
				return
	visible = true
