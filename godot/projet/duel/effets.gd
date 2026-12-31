extends Node2D
# Les effets du duel : gouttes, flammes, éclats et nombres qui s'envolent.

const Style = preload("style.gd")
var grains := []
var nombres := []
var rond: GradientTexture2D
var lueurs := Node2D.new()

func _init() -> void:
	var g := Gradient.new(); g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	rond = GradientTexture2D.new(); rond.gradient = g; rond.width = 48; rond.height = 48
	rond.fill = GradientTexture2D.FILL_RADIAL; rond.fill_from = Vector2(0.5, 0.5); rond.fill_to = Vector2(1, 0.5)
	var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lueurs.material = m; lueurs.draw.connect(_lueurs); add_child(lueurs)

func grain(p: Vector2, v: Vector2, vie: float, taille: float, couleur: Color, poids := 0.0, long := 0.0) -> void:
	if grains.size() < 260: grains.append({"p": p, "v": v, "vie": vie, "max": vie, "r": taille, "c": couleur, "g": poids, "l": long})

func teinte(el: String) -> Color:
	if el not in ["eau","feu"]:return Style.COULEURS[el].lerp(Color.WHITE,randf()*.5)
	return Color.from_hsv(randf_range(0.53, 0.6), randf_range(0.35, 0.8), 1) if el == "eau" else Color.from_hsv(randf_range(0.02, 0.12), randf_range(0.7, 1), 1)

func impact(p: Vector2, el: String, force := 1.0) -> void:
	for k in int(16 * force):
		grain(p, Vector2.from_angle(randf() * TAU) * randf_range(40, 210) * force, randf_range(0.25, 0.55), randf_range(5, 12), teinte(el), 160 if el == "eau" else -60)
	grain(p, Vector2.ZERO, 0.22, 70 * force, Color(teinte(el), 0.8))

# Boule de feu ou tourbillon, d'un point à un autre. À attendre avec await.
func projectile(de: Vector2, vers: Vector2, el: String, duree := 0.55) -> void:
	var t := 0.0; var cote := (vers - de).orthogonal().normalized()
	while t < duree:
		await get_tree().process_frame
		t += get_process_delta_time()
		var q := minf(t / duree, 1); q = q * q * (3 - 2 * q)
		var p := de.lerp(vers, q) + cote * sin(q * PI) * 34
		grain(p, Vector2.ZERO, 0.1, 34, Color(Style.COULEURS[el], 0.9))
		for k in 3:
			var a := t * 26 + k * TAU / 3
			var ecart := Vector2.from_angle(a) * (17.0 if el == "eau" else randf_range(0, 11))
			grain(p + ecart, ecart.orthogonal() * 4 + Vector2(randf_range(-20, 20), randf_range(-20, 20)), randf_range(0.2, 0.45), randf_range(7, 14), teinte(el), 0 if el == "eau" else -90)
	impact(vers, el, 1.4)

func pluie(zone: Rect2, el: String, duree := 0.9) -> void:
	var t := 0.0
	while t < duree:
		await get_tree().process_frame
		t += get_process_delta_time()
		for k in 3:
			var p := zone.position + Vector2(randf_range(0, zone.size.x + 60), randf_range(-70, zone.size.y * 0.6))
			var v := Vector2(-90, 620) if el == "eau" else Vector2(-190, 460)
			grain(p, v, randf_range(0.16, 0.3), 3.0 if el == "eau" else 9.0, teinte(el), 0, 24 if el == "eau" else 34)

func nombre(p: Vector2, t: String, couleur: Color) -> void:
	nombres.append({"p": p, "t": t, "c": couleur, "vie": 1.1})

func _process(d: float) -> void:
	if grains.is_empty() and nombres.is_empty(): return
	for g in grains: g.vie -= d; g.p += g.v * d; g.v.y += g.g * d
	grains = grains.filter(func(g): return g.vie > 0)
	for n in nombres: n.vie -= d; n.p.y -= 26 * d
	nombres = nombres.filter(func(n): return n.vie > 0)
	queue_redraw(); lueurs.queue_redraw()

func _lueurs() -> void:
	for g in grains:
		var k: float = g.vie / g.max; var c := Color(g.c, g.c.a * k)
		if g.l > 0: lueurs.draw_line(g.p, g.p - g.v.normalized() * g.l, c, g.r * 0.7, true)
		var r: float = g.r * (0.5 + 0.5 * k)
		lueurs.draw_texture_rect(rond, Rect2(g.p - Vector2(r, r), Vector2(r, r) * 2), false, c)

func _draw() -> void:
	for n in nombres:
		var k := clampf((1.1 - n.vie) * 9, 0.4, 1.0)
		Style.texte(self, n.t, n.p.x, n.p.y, int(34 * k), Color(n.c, clampf(n.vie * 3, 0, 1)), 0, 10)
