extends Node3D
# La taverne et son enseigne qui se balance dans le vent.
var enseigne := MeshInstance3D.new()
var t := 0.0

func _ready() -> void:
	var s: Node = load("res://assets/enseigne_taverne.glb").instantiate()
	enseigne.mesh = s.find_children("*", "MeshInstance3D", true, false)[0].mesh
	s.free()
	enseigne.material_override = $Taverne/Bois.material_override
	enseigne.position = Vector3(2.52, 4.97, 3.75)
	enseigne.visibility_range_end = 45.0
	enseigne.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(enseigne)

func _process(dt: float) -> void:
	t += dt
	enseigne.rotation.z = .11 * sin(t * 1.7) + .05 * sin(t * 2.9 + 1.0)
