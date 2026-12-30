extends Control
# Un doigt posé à gauche, n'importe où : glisser pour marcher, plus loin pour courir.
# À droite, ou avec un autre doigt : tourner la caméra. Rien n'est dessiné à l'écran.
var dir := Vector2.ZERO
var yaw := -0.62
var pitch := 0.3
var _pouce := -1
var _vue := -1
var _avant := Vector2.ZERO
var _depart := Vector2.ZERO   # où le pouce s'est posé
const R := 80.0               # glissé, en points, qui donne la pleine vitesse
const DROIT := .16            # environ 9 degrés de part et d'autre de tout droit
const LAISSE := 95.0          # au-delà, le point de départ suit le pouce
var _voulu := Vector2.ZERO    # ce que demande le pouce, avant adoucissement
var fps := Label.new()

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for l in [fps, Label.new()]:
		add_child(l)
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .6))
	var m: Label = get_child(1)
	m.text = "Miravva Godot " + str(ProjectSettings.get_setting("application/config/version"))
	m.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE, 14)
	fps.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 14)
	fps.grow_horizontal = GROW_DIRECTION_BEGIN
	m.grow_horizontal = GROW_DIRECTION_BEGIN
	m.grow_vertical = GROW_DIRECTION_BEGIN
	fps.position.x -= 60

# Pendant un dialogue, les gestes ne déplacent plus rien.
func libre(oui: bool) -> void:
	# Déjà libre : garder les doigts posés, sinon le héros s'arrête en pleine course.
	if oui and visible: return
	visible = oui
	_pouce = -1; _vue = -1; dir = Vector2.ZERO

func _input(e: InputEvent) -> void:
	if not visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			# Un identifiant peut revenir après une interruption sans relâchement.
			if e.index == _vue:
				_vue = -1
			if e.index == _pouce:
				_pouce = -1
				dir = Vector2.ZERO
			if _pouce < 0 and e.position.x < size.x * .5:
				_pouce = e.index
				_depart = e.position
				_voulu = Vector2.ZERO
				dir = Vector2.ZERO
			else:
				# Le nouveau toucher à droite reprend la vue, même après un geste perdu.
				_vue = e.index
				_avant = e.position
		else:
			if e.index == _pouce:
				_pouce = -1
				dir = Vector2.ZERO
			if e.index == _vue:
				_vue = -1
	elif e is InputEventScreenDrag:
		if e.index == _pouce:
			_bouge(e.position)
		elif e.index == _vue:
			# Ne pas utiliser e.relative : dans un navigateur, il mélange les deux doigts.
			var d: Vector2 = e.position - _avant
			_avant = e.position
			# Appliquer le geste même si le doigt se lève avant l’image suivante.
			yaw -= d.x * .0032
			pitch = clampf(pitch + d.y * .0018, .12, .95)

func _bouge(p: Vector2) -> void:
	# Le point de départ suit un pouce qui va trop loin : revenir en arrière répond aussitôt.
	_depart = p + (_depart - p).limit_length(LAISSE)
	_voulu = ((p - _depart) / R).limit_length(1.)
	# Un pouce monte rarement droit : presque tout droit devient tout droit, puis l'écart revient peu à peu.
	var a := Vector2.UP.angle_to(_voulu)
	var ecart := absf(a)
	if ecart < DROIT * 3.:
		_voulu = _voulu.rotated(signf(a) * maxf(0., ecart - DROIT) * 1.5 - a)
	if dir.length() <= .12: dir = _voulu   # le premier pas part sans attendre

# La force répond tout de suite. La direction ignore les tremblements, mais suit vite un vrai virage.
func _physics_process(dt: float) -> void:
	if _pouce < 0: return
	if dir.length() <= .12 or _voulu.length() <= .12:
		dir = _voulu
		return
	var a := dir.angle_to(_voulu)
	var vif := lerpf(4., 20., minf(absf(a) / .7, 1.))
	dir = dir.normalized().rotated(a * (1. - exp(-dt * vif))) * _voulu.length()

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pouce = -1; _vue = -1; dir = Vector2.ZERO
