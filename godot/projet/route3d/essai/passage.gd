extends CanvasLayer
# Seul ce voile reste dans l'arbre pendant le changement de scène.
func ouvrir(vers_fort,direct,reserves):
	layer=100
	var fond=ColorRect.new()
	fond.color=Color("081524")
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var titre=Label.new()
	fond.add_child(titre)
	titre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	titre.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	titre.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size",24)
	titre.add_theme_color_override("font_color",Color("ffeac1"))
	titre.text=("Fort des Sentinelles" if direct else "La clairière") if vers_fort else "La route du sud"
	fond.modulate.a=0.
	var ancienne=get_tree().current_scene
	# Conserver les textures et shaders communs pendant le remplacement des nœuds.
	reserves["communs"]=[ancienne.cam.environment.sky,ancienne.sol,ancienne.bois,ancienne.feuilles,ancienne.fleurs,ancienne.roc,ancienne.corps]
	var debut=Time.get_ticks_msec()
	var web=JavaScriptBridge.get_interface("voileSud") if OS.has_feature("web") else null
	if web:
		web.ouvrir(titre.text)
		RenderingServer.render_loop_enabled=false
		await get_tree().process_frame
	else:
		await fondre(fond, true, 180)
		get_viewport().disable_3d=true
	var lieu="fort" if vers_fort else "sud"
	var destination="res://route3d/essai/"+lieu+".tscn"
	if ancienne.has_method("etape_mission"):destination="res://route3d/mission.tscn"
	var err=get_tree().change_scene_to_file(destination)
	assert(err==OK)
	await get_tree().scene_changed
	reserves.clear() # Les instances ont pris le relais du cache.
	if web:
		# Première image sous le voile seulement, puis rétablir le budget Retina.
		get_viewport().scaling_3d_scale=minf(.45,get_viewport().scaling_3d_scale)
		RenderingServer.render_loop_enabled=true
		await RenderingServer.frame_post_draw
		web.fermer()
		get_tree().current_scene.resolution.call_deferred()
		queue_free()
		return
	get_viewport().disable_3d=false
	var temps=(Time.get_ticks_msec()-debut)*.001
	if temps<.65:await get_tree().create_timer(.65-temps).timeout
	await fondre(fond, false, clampi(1850-(Time.get_ticks_msec()-debut), 60, 220))
	print("Passage ",lieu," ",Time.get_ticks_msec()-debut," ms")
	queue_free()

# Le temps de compilation des shaders compte aussi dans la durée du fondu.
func fondre(fond, vers_noir, duree):
	var debut=Time.get_ticks_msec()
	while true:
		await get_tree().process_frame
		var t=smoothstep(0.,float(duree),float(Time.get_ticks_msec()-debut))
		fond.modulate.a=t if vers_noir else 1.-t
		if t>=1.:break
