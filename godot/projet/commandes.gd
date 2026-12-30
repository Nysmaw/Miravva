extends Control
# Un doigt posé à gauche, n'importe où : glisser pour marcher, plus loin pour courir.
# À droite, ou avec un autre doigt : tourner la caméra. Rien n'est dessiné à l'écran.
const R := 80.0              # Distance du pouce pour courir à pleine vitesse.
const LAISSE := 95.0         # Au-delà, le point de départ accompagne le pouce.
const DROIT := .16           # Tolérance autour de la ligne droite, en radians.
const TREMBLEMENT := .035         # Ignorer moins de deux degrés de bruit, sans retarder un virage.
const SUIVI := PI / 2        # Vitesse maximale de la caméra en radians par seconde.
const PAUSE := 1.0           # Secondes sans suivi après avoir lâché la vue.
const REPRISE := .35         # Durée de la reprise progressive en secondes.
const SENS_X := .0032        # Rotation horizontale par point glissé à droite.
const SENS_Y := .0018        # Inclinaison par point glissé à droite.
const BAS := .12             # Inclinaison minimale.
const HAUT := .95            # Inclinaison maximale.

var geste_droit := 0.0       # Rotation manuelle cumulée, indépendante du suivi.
var _droite := false
var _repos := 0.0
var dir := Vector2.ZERO
var yaw := -0.62
var pitch := 0.3
var _pouce := -1
var _vue := -1
var _avant := Vector2.ZERO
var _depart := Vector2.ZERO   # où le pouce s'est posé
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
				dir = Vector2.ZERO
			else:
				# Le nouveau toucher à droite reprend la vue, même après un geste perdu.
				_droite = e.position.x >= size.x * .5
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
			yaw -= d.x * SENS_X
			if _droite: geste_droit -= d.x * SENS_X
			pitch = clampf(pitch + d.y * SENS_Y, BAS, HAUT)
			_repos = PAUSE + REPRISE

func _bouge(p: Vector2) -> void:
	# Le point de départ suit un pouce qui va trop loin : revenir en arrière répond aussitôt.
	_depart = p + (_depart - p).limit_length(LAISSE)
	var voulu := ((p - _depart) / R).limit_length(1.)
	var a := Vector2.UP.angle_to(voulu)
	var ecart := absf(a)
	if ecart < DROIT * 3.:
		voulu = Vector2.UP.rotated(signf(a) * maxf(0., ecart - DROIT) * 1.5) * voulu.length()
	elif dir.length() > .12 and absf(dir.angle_to(voulu)) < TREMBLEMENT:
		voulu = dir.normalized() * voulu.length()
	dir = voulu

func suivre(dt: float, mouvement: Vector3) -> void:
	if _vue >= 0: return
	_repos = maxf(0., _repos - dt)
	if _repos >= REPRISE or dir.length() <= .12 or dir.y > 0.: return
	if Vector2(mouvement.x, mouvement.z).length_squared() < .00000001: return
	# Une pression latérale tenue décrit un arc à vitesse constante.
	var gain := 1. - smoothstep(0., REPRISE, _repos)
	yaw -= dir.normalized().x * SUIVI * gain * dt

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pouce = -1; _vue = -1; dir = Vector2.ZERO
