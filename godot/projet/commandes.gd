extends Control
# Un doigt posé à gauche, n'importe où : glisser pour marcher, plus loin pour courir.
# À droite, ou avec un autre doigt : tourner la caméra.
const R := 80.0              # Distance du pouce pour courir à pleine vitesse.
const LAISSE := 95.0         # Au-delà, le point de départ accompagne le pouce.
const DROIT := deg_to_rad(20.) # Zone sans suivi, sans effet sur la direction du héros.
const VIRAGE := deg_to_rad(70.)
const SUIVI := deg_to_rad(65.)
const DUREE_SUIVI := .25
var _rotation := 0.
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

const REGLAGE = "user://zoom_ville.cfg"
var camera_ville:Camera3D
var zoom_ville := 4.1
var _second := -1
var _autre := Vector2.ZERO
var _produit := 0.

func activer_zoom(camera:Camera3D):
	camera_ville=camera
	var f=ConfigFile.new()
	if f.load(REGLAGE)==OK:
		var valeur=f.get_value("ville","zoom",4.1)
		if valeur is float and is_finite(valeur):zoom_ville=clampf(valeur,3.,9.5)

func _fin_zoom():
	if _second<0:return
	_second=-1
	var f=ConfigFile.new()
	f.set_value("ville","zoom",zoom_ville)
	f.save(REGLAGE)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for l in [fps, Label.new()]:
		add_child(l)
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .6))
	var m: Label = get_child(1)
	m.text = "Miravva " + str(ProjectSettings.get_setting("application/config/version"))
	m.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE, 14)
	fps.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 14)
	fps.grow_horizontal = GROW_DIRECTION_BEGIN
	m.grow_horizontal = GROW_DIRECTION_BEGIN
	m.grow_vertical = GROW_DIRECTION_BEGIN
	fps.position.x -= 60
	resized.connect(placer_course)
	placer_course()
	set_process(reste_course()>0)

# Pendant un dialogue, les gestes ne déplacent plus rien.
func libre(oui: bool) -> void:
	# Déjà libre : garder les doigts posés, sinon le héros s'arrête en pleine course.
	if oui and visible: return
	_fin_zoom()
	visible = oui
	_pouce = -1; _vue = -1; dir = Vector2.ZERO; _rotation = 0.

func _input(e: InputEvent) -> void:
	if not visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			# Un identifiant peut revenir après une interruption sans relâchement.
			if e.index == _vue or e.index == _second:
				_fin_zoom()
				_vue = -1
			if e.index == _pouce:
				_pouce = -1
				dir = Vector2.ZERO
			if e.position.distance_to(centre_course)<=36.*unite_course:
				accelerer()
				return
			if _pouce < 0 and e.position.x < size.x * .5:
				_pouce = e.index
				_depart = e.position
				dir = Vector2.ZERO
			elif _second>=0:
				return
			elif camera_ville and camera_ville.is_current() and _vue>=0 and _droite and e.position.x>=size.x*.5:
				_second=e.index
				_autre=e.position
				_produit=zoom_ville*maxf(1.,_avant.distance_to(_autre))
			else:
				# Le nouveau toucher à droite reprend la vue, même après un geste perdu.
				_droite = e.position.x >= size.x * .5
				_vue = e.index
				_avant = e.position
		else:
			if e.index == _pouce:
				_pouce = -1
				dir = Vector2.ZERO
			if _second>=0 and e.index in [_vue,_second]:
				if e.index==_vue:
					_vue=_second
					_avant=_autre
				_fin_zoom()
				_repos=PAUSE+REPRISE
			elif e.index == _vue:
				_vue = -1
	elif e is InputEventScreenDrag:
		if e.index == _pouce:
			_bouge(e.position)
		elif _second>=0 and e.index in [_vue,_second]:
			if e.index==_vue:_avant=e.position
			else:_autre=e.position
			zoom_ville=clampf(_produit/maxf(1.,_avant.distance_to(_autre)),3.,9.5)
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
	dir = ((p - _depart) / R).limit_length(1.)

func suivre(dt: float, mouvement: Vector3) -> void:
	if _vue >= 0:
		_rotation = 0.
		return
	_repos = maxf(0., _repos - dt)
	var cible := 0.
	if dir.length() > .12:
		var angle := Vector2.UP.angle_to(dir)
		# Le retour en ligne droite verrouille immédiatement la vue.
		if absf(angle) <= DROIT or dir.y > .00001:
			_rotation = 0.
			return
		if mouvement.x * mouvement.x + mouvement.z * mouvement.z >= .00000001:
			cible = signf(angle) * smoothstep(DROIT, VIRAGE, absf(angle))
	# Rampe indépendante de la cadence, y compris au lever du pouce.
	_rotation = move_toward(_rotation, cible, dt / DUREE_SUIVI)
	yaw -= _rotation * SUIVI * (1. - smoothstep(0., REPRISE, _repos)) * dt

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_fin_zoom()
		_pouce = -1; _vue = -1; dir = Vector2.ZERO; _rotation = 0.

# Une horloge commune à la ville et au pays, même au franchissement d’une porte.
const SPRINT_MS := 1000
const RECHARGE_MS := 3000
const LIVRE := preload("res://duel/livre/livre.gd")
static var disponible_ms := 0
var centre_course := Vector2.ZERO
var unite_course := 1.

func placer_course():
	if size.x<=0 or size.y<=0:return
	var zone:Rect2=LIVRE.zone_sure(size)
	unite_course=LIVRE.unite(size)
	centre_course=zone.end-Vector2(56.,minf(125.,zone.size.y*.32/unite_course))*unite_course
	queue_redraw()

func reste_course() -> int:
	return maxi(0,disponible_ms-Time.get_ticks_msec())

func accelerer() -> void:
	if not visible or reste_course()>0:return
	disponible_ms=Time.get_ticks_msec()+SPRINT_MS+RECHARGE_MS
	set_process(true)
	queue_redraw()

func multiplicateur() -> float:
	return 2. if visible and reste_course()>RECHARGE_MS else 1.

func _process(_dt:float):
	if reste_course()==0:set_process(false)
	queue_redraw()

func _draw():
	var reste:=reste_course()
	var actif:=reste>RECHARGE_MS
	var recharge:=reste>0 and not actif
	var or_fin:=Color("ffcf68")
	var encre:=Color("17344c")
	var couleur:=Color("a7bccc") if recharge else (encre if actif else or_fin)
	draw_set_transform(centre_course,0.,Vector2.ONE*unite_course)
	draw_circle(Vector2(0,2),33,Color("06162472"),true,-1,true)
	draw_circle(Vector2.ZERO,32,or_fin if actif else Color("103953ef"),true,-1,true)
	draw_arc(Vector2.ZERO,31,0,TAU,64,Color("82929d") if recharge else or_fin,2.,true)
	if reste>0:
		var ratio:float=1.-float(reste)/RECHARGE_MS if recharge else float(reste-RECHARGE_MS)/SPRINT_MS
		draw_arc(Vector2.ZERO,31,-PI/2,-PI/2+TAU*ratio,64,or_fin if recharge else Color.WHITE,3.,true)
	# Botte ailée
	var botte:=PackedVector2Array([Vector2(-6,-18),Vector2(6,-18),Vector2(4,-8),Vector2(8,-5),Vector2(14,-4),Vector2(15,0),Vector2(-9,0),Vector2(-9,-5)])
	draw_colored_polygon(botte,couleur)
	draw_line(Vector2(-6,-15),Vector2(5,-15),or_fin if actif else encre,1.6,true)
	for j in 3:
		draw_line(Vector2(-9,-11+j*3),Vector2(-18+j*2,-16+j*4),couleur,2.4,true)
	draw_line(Vector2(-9,2),Vector2(15,2),couleur,1.6,true)
	draw_string(ThemeDB.fallback_font,Vector2(-28,18),"Courir",HORIZONTAL_ALIGNMENT_CENTER,56,13,couleur if actif or recharge else Color("fff5d8"))
	draw_set_transform(Vector2.ZERO)
