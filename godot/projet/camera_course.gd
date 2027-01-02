extends RefCounted
# Déplacement réel en m/s, indépendamment du bonus du bouton Courir.
# Le filtre rapide laisse partir le héros. Le second le rejoint sans ressort.
var rapide := 0.0
var suivi := 0.0
var espace := 1.0

func avancer(dt: float, vitesse: float, libre: float, manuel: bool) -> void:
	if manuel:
		return
	var demande := smoothstep(2.4, 5.2, vitesse)
	espace = lerpf(espace, clampf(libre, 0., 1.), 1. - exp(-dt * 9.))
	rapide = lerpf(rapide, demande, 1. - exp(-dt * 15.))
	suivi = lerpf(suivi, rapide, 1. - exp(-dt * 5.))
	if demande == 0. and suivi < .0001:
		rapide = 0.
		suivi = 0.

func intensite() -> float:
	return suivi * espace

func recul() -> float:
	return (.38 * suivi + .86 * maxf(0., rapide - suivi)) * espace

func baisse() -> float:
	return .19 * intensite()

func champ(mer := 0.) -> float:
	return maxf(6. * mer, 7. * intensite())
