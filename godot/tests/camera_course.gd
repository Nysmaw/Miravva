extends SceneTree
const Suivi = preload("res://camera_course.gd")
var erreurs := 0

func verifier(ok: bool, texte: String):
	if not ok:
		push_error(texte)
		erreurs += 1

func _initialize():
	for hz in [10, 30, 60, 120]:
		var s := Suivi.new()
		var dt: float = 1. / hz
		for i in hz: s.avancer(dt, 2.2, 1., false)
		verifier(s.recul() == 0. and s.champ() == 0. and s.baisse() == 0., "Marche inchangée")
		var pic := 0.
		for i in 2 * hz:
			s.avancer(dt, 5.3, 1., false)
			pic = maxf(pic, s.recul())
			verifier(s.champ(1.) >= 6. and s.champ(1.) <= 7., "Champ de mer non cumulé")
		verifier(pic > s.recul() and pic < .8 and s.champ() > 6.9, "Départ et rattrapage")
		var fixe := s.recul()
		for i in hz: s.avancer(dt, 0., .1, true)
		verifier(s.recul() == fixe, "Priorité au doigt")
		for i in hz: s.avancer(dt, 5.3, 0., false)
		verifier(s.champ() < .01, "Passage sous arche")
		for i in hz: s.avancer(dt, 5.3, 1., false)
		for i in 3 * hz:
			var avant := s.recul()
			s.avancer(dt, 0., 1., false)
			verifier(s.recul() <= avant + .00001, "Arrêt sans rebond")
		verifier(s.recul() == 0. and s.champ(1.) == 6., "Retour complet")
	print("Caméra de course : ", erreurs, " erreur(s)")
	quit(int(erreurs > 0))
