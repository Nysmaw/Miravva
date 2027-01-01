@tool
extends Node3D
## M07, maisons d’angle de 6 × 6 m.
const Modele = preload("res://ville/angles/modele.gd")
@export var arcades := false

var obstacles: Array[CollisionShape3D] = []
var socle

func _ready():
	for detail in [true,false]:
		var lot := MeshInstance3D.new()
		lot.name = "Proche" if detail else "DeLoin"
		var modele := Modele.new(detail)
		modele.construire(arcades)
		lot.mesh = modele.finir()
		lot.material_override = preload("res://ville/angles/chaux.tres") if arcades else preload("res://ville/angles/pan_coupe.tres")
		lot.visibility_range_begin = 0. if detail else 23.
		lot.visibility_range_end = 23. if detail else 145.
		add_child(lot)
	# Le socle efface automatiquement les deux lots si la caméra entre dans le mur.
	var corps := StaticBody3D.new()
	corps.collision_layer = 3
	add_child(corps)
	if arcades:
		# Deux murs en L, un plafond et la base de la colonne. Le sol reste libre.
		boite(corps,Vector3(0,4.76,-1.47),Vector3(6.12,9.52,3.18))
		boite(corps,Vector3(-1.47,4.76,1.59),Vector3(3.18,9.52,2.94))
		boite(corps,Vector3(1.59,6.36,1.59),Vector3(2.94,6.32,2.94))
		boite(corps,Vector3(2.81,1.6,2.81),Vector3(.58,3.2,.58))
	else:
		boite(corps,Vector3(0,4.76,-.83),Vector3(6.12,9.52,4.46))
		boite(corps,Vector3(-.83,4.76,2.23),Vector3(4.46,9.52,1.66))
		boite(corps,Vector3(1.6,4.76,1.6),Vector3(2.35,9.52,1.76),PI/4.)
	socle = get_node_or_null("../../Socle")
	process_priority = 10
	set_process(not Engine.is_editor_hint() and socle != null)

func boite(corps:StaticBody3D,p:Vector3,taille:Vector3,angle:=0.):
	var forme := CollisionShape3D.new()
	forme.shape = BoxShape3D.new()
	forme.shape.size = taille
	forme.position = p
	forme.rotation.y = angle
	corps.add_child(forme)
	obstacles.append(forme)

# Tester les volumes séparément pour conserver le porche quand le héros le traverse.
func _process(_dt:float):
	if socle.cam.is_current() and global_position.distance_squared_to(socle.cible)<324.:
		var but:Vector3 = socle.heros.get_global_transform_interpolated().origin+Vector3.UP
		for forme in obstacles:
			var taille:Vector3 = forme.shape.size
			var volume := AABB(-taille*.5,taille)
			if volume.intersects_segment(forme.to_local(socle.cam.global_position),forme.to_local(but)) != null:
				visible = false
				return
	visible = true
