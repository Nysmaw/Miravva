extends CanvasLayer
var h
var menu=PanelContainer.new()
var liste=GridContainer.new()
var chiffres=Label.new()
var info=Button.new()
var temps=0.
var lecture=false
var lieux={"Porte sud":[0.,3.,0.],"Pont":[0.,81.,0.],"Hameau":[-125.,124.,PI/2],"Carrière":[57.,183.,-PI/2],"Bois":[-60.,238.,1.4],"Fort":[-134.,285.,0.],"Sortie 21":[-201.,482.,PI]}
func skin(c):
	var st=StyleBoxFlat.new()
	st.bg_color=Color(c)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(9)
	return st
func bouton(parent,t,fn,b=Button.new()):
	b.text=t
	b.custom_minimum_size=Vector2(0,44)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_stylebox_override("normal",skin("193f53f4"))
	b.add_theme_stylebox_override("hover",skin("215769"))
	b.add_theme_stylebox_override("pressed",skin("24716f"))
	b.add_theme_color_override("font_color",Color("fff1cb"))
	b.pressed.connect(fn)
	parent.add_child(b)
func installer(route):
	h=route
	layer=11
	h.terre.reperes(lieux)
	h.add_child(self)
	bouton(self,"Essai",ouvrir,info)
	info.position=Vector2(47,9)
	info.add_theme_font_size_override("font_size",13)
	info.custom_minimum_size.x=204.
	add_child(menu)
	menu.add_theme_stylebox_override("panel",skin("0b2235fc"))
	menu.hide()
	var pile=VBoxContainer.new()
	menu.add_child(pile)
	var barre=HBoxContainer.new()
	pile.add_child(barre)
	bouton(barre,"Lieux",choix.bind(false))
	bouton(barre,"Mesures",choix.bind(true))
	bouton(barre,"Fermer",ouvrir)
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pile.add_child(scroll)
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	liste.columns=2
	liste.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(liste)
	for k in lieux:bouton(liste,k,aller.bind(k))
	bouton(liste,"Reprendre",reprendre)
	chiffres.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	chiffres.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	chiffres.add_theme_font_size_override("font_size",15)
	scroll.add_child(chiffres)
	chiffres.hide()
	get_viewport().size_changed.connect(disposer)
	disposer()
func disposer():
	var taille=get_viewport().get_visible_rect().size
	menu.size=Vector2(minf(570.,taille.x-20.),minf(440.,taille.y-36.))
	menu.position=(taille-menu.size)*.5
func choix(m):
	liste.visible=not m
	chiffres.visible=m
	if m:chiffres.text=FileAccess.get_file_as_string("res://route3d/sol_pays/bilan.bin")
	liste.get_parent().scroll_vertical=0
func ouvrir():
	menu.visible=not menu.visible
	h.cmd.libre(not menu.visible)
	if menu.visible:choix(true)
func aller(k):
	h.exploration=true
	h.prolongement.dit=true
	h.prolongement.duree=0.
	h.prolongement.dialogue.hide()
	var d=lieux[k]
	h.amie.position=h.pos(d[0],d[1])
	h.corps3d.position=h.pos(d[0]+.7,d[1]-.7)
	h.trace.clear()
	h.cmd.yaw=d[2]
	h.cmd.pitch=.155
	h.vitesse=0.
	h.demande=0.
	h.cadrer()
	temps=0.
	ouvrir()
func reprendre():
	get_tree().change_scene_to_file.call_deferred("res://duel/entree.tscn")
func _process(dt):
	if h==null:return
	info.visible=not h.arrive and not menu.visible and not h.replique.visible
	if h.sprint and info.visible:temps+=dt
	info.text="Lieux   %02d:%02d   %d i/s   %d k"%[int(temps)/60,int(temps)%60,Engine.get_frames_per_second(),roundi(get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)/1000.)]
