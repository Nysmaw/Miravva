extends Node3D
# Le groupe reste devant la porte. La traversée est hors champ, au fondu.
# Conserver la pause de la séquence de départ avant le fondu.
func ouvrir():
	await get_tree().create_timer(.9).timeout
