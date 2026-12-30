extends Control
# Pouce gauche : le joystick. Autre doigt : tourner la caméra.
var dir := Vector2.ZERO
var yaw := -0.62
var pitch := 0.3
var _pouce := -1
var _vue := -1
var _avant := Vector2.ZERO
var _c := Vector2.ZERO
const R := 100.0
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

func _centre() -> Vector2:
	return Vector2(148, size.y - 140)

# Pendant un dialogue, le joystick disparaît et ne répond plus.
func libre(oui: bool) -> void:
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
			if _pouce < 0 and e.position.distance_to(_centre()) < 190:
				_pouce = e.index
				_bouge(e.position)
			else:
				# Le nouveau toucher hors joystick reprend la vue, même après un geste perdu.
				_vue = e.index
				_avant = e.position
		else:
			if e.index == _pouce:
				_pouce = -1
				dir = Vector2.ZERO
			if e.index == _vue:
				_vue = -1
		queue_redraw()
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
	dir = ((p - _centre()) / R).limit_length(1.0)
	queue_redraw()

var course := false

func dore(oui: bool) -> void:
	if course != oui:
		course = oui
		queue_redraw()

func _draw() -> void:
	var c := _centre()
	draw_circle(c, R + 14, Color(1, 1, 1, .10))
	draw_arc(c, R + 14, 0, TAU, 64, Color("ffcc50") if course else Color(1, 1, 1, .5), 4 if course else 2, true)
	draw_circle(c + dir * R, 47, Color(1, 1, 1, .62))

func _notification(q: int) -> void:
	if q == NOTIFICATION_RESIZED: queue_redraw()
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pouce = -1; _vue = -1; dir = Vector2.ZERO
		queue_redraw()
