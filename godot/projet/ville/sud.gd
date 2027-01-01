extends Node3D
# Les trois arches de la muraille sont toujours ouvertes.
# Conserver la pause de la séquence de départ avant le fondu.
func ouvrir():
	await get_tree().create_timer(.9).timeout
