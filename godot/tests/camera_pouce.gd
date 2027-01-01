extends SceneTree
# godot --headless --path godot/projet --script ../tests/camera_pouce.gd
const Commandes = preload("res://commandes.gd")
var erreurs := 0

func verifier(ok: bool, raison: String):
	if not ok:
		push_error(raison)
		erreurs += 1

func _initialize():
	run.call_deferred()

func run():
	for hz in [30, 60, 120]:
		var cmd := Commandes.new()
		root.add_child(cmd)
		cmd.size = Vector2(844,390)
		var dt: float = 1. / hz
		var toucher := InputEventScreenTouch.new()
		toucher.position = Vector2(120,260)
		toucher.pressed = true
		cmd._input(toucher)
		var glisse := InputEventScreenDrag.new()
		var cumul := 0.
		var ecart := 0.
		for i in 10 * hz:
			var axe := Vector2.UP.rotated(deg_to_rad(15.) * sin(TAU * 2. * i * dt))
			glisse.position = toucher.position + axe * 84.
			cmd._input(glisse)
			ecart = maxf(ecart, (cmd.dir - axe).length())
			var avant := cmd.yaw
			cmd.suivre(dt, Vector3(cmd.dir.x, 0, cmd.dir.y) * 5.3 * dt)
			# Additionner les écarts absolus pour ne pas annuler le zigzag.
			cumul += absf(cmd.yaw - avant)
		print(hz, " Hz, 10 s à ±15° : ", rad_to_deg(cumul), "° cumulés, erreur de direction ", ecart)
		verifier(rad_to_deg(cumul) < 2., "Vue instable")
		verifier(ecart < .00001, "Direction du héros modifiée")
		for sens in [-1,1]:
			glisse.position = toucher.position + Vector2(84 * sens,0)
			cmd._input(glisse)
			var debut := cmd.yaw
			var mouvement: Vector3 = Vector3.RIGHT * sens * 5.3 * dt
			cmd.suivre(dt, mouvement)
			verifier(absf(cmd.yaw - debut) < deg_to_rad(15.) * dt, "Départ brusque")
			for i in hz: cmd.suivre(dt, mouvement)
			var avant := cmd.yaw
			cmd.suivre(dt, mouvement)
			verifier(absf(rad_to_deg(avant - cmd.yaw) * hz * sens - 65.) < .01, "Virage tenu")
			glisse.position = toucher.position
			cmd._input(glisse)
			var fin := cmd.yaw
			for i in hz: cmd.suivre(dt, Vector3.ZERO)
			verifier(absf(rad_to_deg(fin - cmd.yaw)) > 6. and absf(rad_to_deg(fin - cmd.yaw)) < 9., "Freinage du suivi")
		# Contrôler la courbe après la rampe et la priorité du second doigt.
		for deg in [19., 45., 70.]:
			glisse.position = toucher.position + Vector2.UP.rotated(deg_to_rad(deg)) * 84.
			cmd._input(glisse)
			for i in hz: cmd.suivre(dt, Vector3.FORWARD)
			var depart := cmd.yaw
			cmd.suivre(dt, Vector3.FORWARD)
			var attendu := 0. if deg < 20. else (32.5 if deg == 45. else 65.)
			verifier(absf(rad_to_deg(depart - cmd.yaw) * hz - attendu) < .01, "Suivi à %s°" % deg)
		var manuel := cmd.yaw
		toucher.index = 1
		toucher.position = Vector2(700,200)
		cmd._input(toucher)
		glisse.index = 1
		glisse.position = Vector2(750,200)
		cmd._input(glisse)
		cmd.suivre(dt, Vector3.FORWARD)
		verifier(absf(cmd.yaw - manuel + .16) < .00001, "Rotation manuelle")
		cmd.free()
	quit(int(erreurs > 0))
