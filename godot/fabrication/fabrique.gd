extends SceneTree
# Assemble la maison en une seule scène, visible et déplaçable dans l'éditeur.
var BOITE: AABB
var SEUIL := 23.0
var regl := {"murs": [.55, 0., 1.], "pierre": [.5, 0., .6], "bois": [.35, .1, .0], "verre": [.1, .9, 0.], "toit": [.5, 0., 0.]}
var f := {}
func mat(k: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/bati.gdshader")
	m.set_shader_parameter("roche", load("res://assets/roche.jpg")); m.set_shader_parameter("grain", regl[k][0]); m.set_shader_parameter("brillant", regl[k][1]); m.set_shader_parameter("usure", regl[k][2]); m.set_shader_parameter("pierre", 1. if k == "pierre" else 0.); m.set_shader_parameter("mur", 1. if k == "murs" else 0.); m.set_shader_parameter("bois", 1. if k == "bois" else 0.)
	return m
func met(r: Node3D, i: GeometryInstance3D, nom: String, m: Material, pres: bool) -> void:
	i.name = nom; i.material_override = m
	if pres: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = BOITE; i.visibility_range_end = SEUIL
	r.add_child(i); i.owner = r
func peindre(m: ShaderMaterial, oui: bool) -> void:
	if not oui: return
	m.set_shader_parameter("peint", 1.)
	for k in ["mur", "bois", "pierre"]: m.set_shader_parameter("p_" + k, load("res://assets/peint_" + k + ".jpg"))
func maille(q: Mesh) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = q; return i
func fleurs(k: String, forme: String) -> MultiMeshInstance3D:
	var b := FileAccess.get_file_as_bytes(OS.get_environment("PIECES") + "/i_" + k + ".bin").to_float32_array()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = f[forme]; mm.instance_count = b.size() / 20; mm.buffer = b
	var i := MultiMeshInstance3D.new(); i.multimesh = mm; return i
# Corps solides : [x, z, largeur, profondeur, hauteur], vus de dessus.
func solide(r: Node3D, boites: Array, camera := []) -> void:
	var gros := []; var petits := []
	for b in boites: (gros if minf(b[2], b[3]) > 1.4 and b[4] > 2. else petits).append(b)
	corps(r, "Murs", 3, gros); corps(r, "Solide", 1, petits); corps(r, "Camera", 2, camera)
# [x, z, largeur, profondeur, hauteur, bas, tour en radians autour du centre]
func corps(r: Node3D, nom: String, couche: int, boites: Array) -> void:
	if boites.is_empty(): return
	var s := StaticBody3D.new(); s.name = nom; s.collision_layer = couche; r.add_child(s); s.owner = r
	for b in boites:
		var c := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = Vector3(b[2], b[4], b[3]); c.shape = q
		c.position = Vector3(b[0] + b[2] / 2., b[4] / 2. + (b[5] if b.size() > 5 else 0.), b[1] + b[3] / 2.); c.rotation.y = b[6] if b.size() > 6 else 0.; s.add_child(c, true); c.owner = r
func range_(r: Node3D, chemin: String) -> void:
	var p := PackedScene.new(); p.pack(r); print("scene ", ResourceSaver.save(p, chemin, ResourceSaver.FLAG_COMPRESS)); r.free()
func charge(chemin: String) -> void:
	var src: Node = load("res://assets/" + chemin + ".glb").instantiate()
	for m in src.find_children("*", "MeshInstance3D", true, false): f[String(m.name)] = m.mesh
	src.free()
func maison(nom: String, fl: Material, ml: Material) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("PIECES") + "/" + nom + ".json"))
	var b: Array = d.boite; BOITE = AABB(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5]))
	var complet := nom in ["maison","maison_tour","taverne"]
	SEUIL = 0. if complet else d.get("seuil", 23.0)
	charge(nom); charge(nom + "_loin")
	var r := Node3D.new(); r.name = nom.to_pascal_case()
	if nom in ["maison","maison_tour","taverne"]:
		f["loin"]=compact(nom+"_distance")
		var pres=maille(compact(nom+"_proche"))
		var matiere=surface_compacte(d)
		met(r,pres,"Facade",matiere,true)
		var verre:=ShaderMaterial.new()
		verre.shader=load("res://shaders/verre.gdshader")
		verre.set_shader_parameter("croisillons",nom=="taverne")
		verre.set_shader_parameter("chaud",d.get("chaud",0.))
		met(r,maille(f["verre"]),"Verre",verre,true)
	else:
		for k in regl:
			var q := mat(k); q.set_shader_parameter("decale", d.get("decale", 0.)); q.set_shader_parameter("neuf", d.get("neuf", 0.)); q.set_shader_parameter("usure", regl[k][2] * d.get("usure", 1.) if k in regl else 0.); peindre(q, d.get("peint", false)); if k == "verre": q = ShaderMaterial.new(); q.shader = load("res://shaders/verre.gdshader"); q.set_shader_parameter("chaud", d.get("chaud", 0.))
			met(r, maille(f[k]), k.capitalize(), q, true)
		met(r, maille(f["lueur"]), "Lueur", ml, true)
		for k in ["petale", "feuille"]:
			if FileAccess.get_file_as_bytes(OS.get_environment("PIECES") + "/i_" + nom + "_" + k + ".bin").size() > 0: met(r, fleurs(nom + "_" + k, k), k.capitalize() + "s", fl, true)
	var lo := ShaderMaterial.new(); lo.shader = load("res://shaders/loin.gdshader"); lo.set_shader_parameter("decale", d.get("decale", 0.)); lo.set_shader_parameter("neuf", d.get("neuf", 0.)); lo.set_shader_parameter("roche", load("res://assets/roche.jpg"))
	peindre(lo, d.get("peint", false))
	if nom in ["maison","maison_tour","taverne"]: lo=surface_compacte(d)
	var i := maille(f["loin"])
	if not complet:
		met(r, i, "DeLoin", lo, false); i.custom_aabb = BOITE; i.visibility_range_begin = SEUIL; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i = maille(f["loin"])
	# Le maillage simplifié ne sert aux maisons que pour projeter les ombres.
	met(r, i, "Portee", lo, false); i.custom_aabb = BOITE; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	# Ombre douce au pied des murs, posée sur le sol quel qu'il soit.
	var o := ShaderMaterial.new(); o.shader = load("res://shaders/ombre.gdshader"); o.set_shader_parameter("ombre", load("res://assets/ombre_" + nom + ".png"))
	var p := PlaneMesh.new(); p.size = Vector2(b[3] + 2., b[5] + 2.); var s := maille(p); met(r, s, "Ombre", o, false); s.position = Vector3(b[0] + b[3] / 2., .02, b[2] + b[5] / 2.); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solide(r, d.solides, d.get("camera", [])); range_(r, "res://" + nom + ".scn")
func _init():
	var fl := ShaderMaterial.new(); fl.shader = load("res://shaders/fleur.gdshader")
	var ml := ShaderMaterial.new(); ml.shader = load("res://shaders/lueur.gdshader")
	for n in OS.get_environment("NOMS").split(" "): maison(n, fl, ml)
	if "maison" in OS.get_environment("NOMS").split(" "):
		charge("maison")
		var r := Node3D.new(); r.name = "Decor"
		met(r, maille(f["qpierre"]), "Pierre", mat("pierre"), false); met(r, maille(f["qbois"]), "Bois", mat("bois"), false)
		met(r, fleurs("decor_petale", "petale"), "Petales", fl, false); met(r, fleurs("decor_feuille", "feuille"), "Feuilles", fl, false)
		solide(r, [[-6.5, -2.9, 1., 1., 3.], [-7.2, -.6, 1., 1., 3.], [5.8, -1.8, 1.2, 1.2, 2.], [-5.2, -6.2, 1.2, 1.2, 2.]])
		range_(r, "res://decor.scn")
	quit()

func surface_compacte(d:Dictionary)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=load("res://shaders/maison.gdshader")
	m.set_shader_parameter("roche",load("res://assets/roche.jpg"))
	m.set_shader_parameter("decale",d.get("decale",0.))
	peindre(m,d.get("peint",false))
	return m

func compact(nom:String)->ArrayMesh:
	var fichier:=FileAccess.open(OS.get_environment("PIECES")+"/"+nom+".bin",FileAccess.READ)
	var n:=fichier.get_32()
	var indices:=fichier.get_32()
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	for k in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_COLOR]:
		var data=fichier.get_buffer(n*[12,12,0,16,8][k])
		var code=TYPE_PACKED_VECTOR2_ARRAY if k==Mesh.ARRAY_TEX_UV else (TYPE_PACKED_COLOR_ARRAY if k==Mesh.ARRAY_COLOR else TYPE_PACKED_VECTOR3_ARRAY)
		var en_tete=PackedInt32Array([code,n]).to_byte_array()
		a[k]=bytes_to_var(en_tete+data)
	var f=fichier.get_buffer(indices*4).to_int32_array()
	a[Mesh.ARRAY_INDEX]=f
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return m
