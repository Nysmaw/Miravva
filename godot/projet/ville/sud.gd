extends Node3D

func _ready():
	var clos=preload("res://ville/jardin/clos.gd").new()
	clos.name="JardinMaison"
	clos.transform=$ChezToi.transform
	add_child(clos)

# Le groupe reste devant la porte. La traversée est hors champ, au fondu.
# Conserver la pause de la séquence de départ avant le fondu.
func ouvrir():
	await get_tree().create_timer(.9).timeout
