extends Button
const PlanOmbres = preload("res://ville/projection.gd")
var materiaux: Array[ShaderMaterial] = []
var soleil: DirectionalLight3D
var energie: float
var couleur: Color

func installer(socle: Node3D):
	var ville := socle.get_parent()
	soleil = socle.get_node("Lumiere")
	energie = soleil.light_energy
	couleur = soleil.light_color
	materiaux.append(socle.corps)
	for objet in ville.find_children("*","MeshInstance3D",true,false):
		var mat = objet.get_active_material(0) if objet.mesh and objet.mesh.get_surface_count() else null
		if mat is ShaderMaterial and mat.shader == preload("res://ville/dalles.gdshader") and not materiaux.has(mat):
			materiaux.append(mat)
	# Atlas unique, partagé par le héros, les dalles et les ouvrages.
	# Les planches des pontons de la place sont dans le lot Pierre.
	materiaux.append(ville.get_node("Place/Pierre").multimesh.mesh.material)
	# Matériau commun au tablier et aux marches, distinct du dallage des deux niveaux.
	var terrasse = ville.get_node_or_null("Academie/Terrasse/Pierre")
	if terrasse:
		materiaux.append(terrasse.material_override)
	for nom in PlanOmbres.ILES:
		var texture := load("res://ville/soleil_%s.png" % nom) as Texture2D
		if not texture:
			queue_free()
			return
		var r: Rect2 = PlanOmbres.ILES[nom]
		for mat in materiaux:
			mat.set_shader_parameter("soleil_"+nom,texture)
			mat.set_shader_parameter("cadre_"+nom,Vector4(r.position.x,r.position.y,r.size.x,r.size.y))
			mat.set_shader_parameter("pente_soleil",PlanOmbres.pente(soleil))
	socle.cmd.add_child(self)
	set_anchors_preset(PRESET_TOP_RIGHT)
	offset_left = -315
	offset_right = -176
	offset_top = 6
	offset_bottom = 42
	add_theme_font_size_override("font_size",13)
	focus_mode = FOCUS_NONE
	# Outil de comparaison : visible seulement quand le projet est lancé depuis Godot.
	visible = OS.has_feature("editor")
	# Le projet émule les touchers à la souris, pas l’inverse.
	if not ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse"):
		pressed.connect(basculer)
	appliquer(true)

func _input(e: InputEvent):
	if e is InputEventScreenTouch and e.pressed and is_visible_in_tree() and get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		basculer()

func basculer():
	appliquer(soleil.shadow_enabled)

func appliquer(fixes: bool):
	for mat in materiaux:
		mat.set_shader_parameter("fixes",fixes)
	# Compatibility additionne les passes en sRGB avec les ombres dynamiques.
	# Compenser leur fusion en une passe linéaire sans éclaircir l’ambiance.
	soleil.light_energy = energie * 2.2 if fixes else energie
	soleil.light_color = couleur * Color(1.,1.11,1.30) if fixes else couleur
	soleil.shadow_enabled = not fixes
	text = "Ombres : fixes" if fixes else "Ombres : anciennes"
