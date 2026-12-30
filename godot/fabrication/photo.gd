extends Node
# Photographie une scène. VUES : [[x, z, tour de caméra, hauteur de caméra, tour du héros, hauteur du sol], ...]
func _ready():
	var s = load("res://" + OS.get_environment("SCENE")).instantiate(); add_child(s)
	var j = s.get_node("Socle"); var k = 0
	if OS.get_environment("RECUL") != "": j.recul = float(OS.get_environment("RECUL"))
	for v in JSON.parse_string(OS.get_environment("VUES")):
		j.heros.position = Vector3(v[0], v[5] if v.size() > 5 else 0., v[1]); j.sur = j.heros.position; j.heros.velocity = Vector3.ZERO; j.heros.reset_physics_interpolation()
		j.cmd.yaw = v[2]; j.cmd.pitch = v[3]; j.tourne = v[4]
		for i in 9:
			if i < 5: j.cible = Vector3.ZERO
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE") + "/vue%d.png" % k)
		print("vue ", k, " : ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " dessins, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " triangles, heros ", j.heros.position); k += 1
	get_tree().quit()
