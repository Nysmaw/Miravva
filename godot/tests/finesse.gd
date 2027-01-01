extends SceneTree

# Durées déterministes, indépendantes de la vitesse de la machine de test.
func _initialize() -> void:
	var socle := preload("res://socle.gd").new()
	var vue := SubViewport.new()
	socle.vue_ville = vue
	vue.scaling_3d_scale = .80
	for mesure in [
		[39, 1.9, .80], [40, 1., .80], [39, 1., .80], [39, 1., .75],
		[39, 2., .70], [39, 2., .70], [60, 17., .70], [60, 1., .75],
		[56, 4., .75], [55, 1., .75], [56, 4., .75], [56, 1., .80],
		[60, 5., .85], [60, 5., .90], [60, 5., .90], [45, 30., .90]
	]:
		socle._ajuste_finesse(mesure[0], mesure[1])
		if not is_equal_approx(vue.scaling_3d_scale, mesure[2]):
			push_error("Mesure %s, finesse obtenue %s" % [mesure, vue.scaling_3d_scale])
			quit(1)
			return
	socle.corps3d.free()
	socle.free()
	vue.free()
	print("Finesse de la ville : seuils, délais et bornes validés.")
	quit()
