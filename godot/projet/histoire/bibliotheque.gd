extends Node3D
signal trouvaille
const LIMITE := 4.65
const HAUTEUR := 5.52
var restantes := [0,1,2]
var actif := false
var temps := 0.
var ville := []
var retour: Transform3D
var angles: Vector3
var ombre: Sprite3D
var options := []
var ombres: bool
var fixes
@onready var socle = get_parent().get_node("Socle")
@onready var rayons = $Rayonnages
@onready var vue: Camera3D = $Vue

func _ready():
	process_priority=10
	retour=socle.heros.transform
	angles=Vector3(socle.cmd.yaw,socle.cmd.pitch,socle.tourne)
	# Le décor sort de l'arbre, y compris les collisions et les scripts
	# de proximité. Conserver le même héros, son animation et ses gestes.
	for n in get_parent().get_children():
		if n==socle or n==self or n is Camera3D: continue
		ville.append(n)
		get_parent().remove_child(n)
	for n in [socle.get_node("Mer"),socle.get_node("Ciel")]+socle.cmd.get_children():
		if n.visible:
			options.append(n)
			n.hide()
	ombres=socle.get_node("Lumiere").shadow_enabled
	socle.get_node("Lumiere").shadow_enabled=false
	fixes=socle.corps.get_shader_parameter("fixes")
	socle.corps.set_shader_parameter("fixes",false)
	mur(Vector3(0,-.15,0),Vector3(11,.30,11))
	for s in [-1,1]:
		mur(Vector3(s*5,3,0),Vector3(.60,6,11))
		mur(Vector3(0,3,s*5),Vector3(11,6,.60))
	get_parent().placer(Vector3(0,.01,1.20),0.)
	socle.cmd.pitch=.225
	ombre=rayons.ombre(Vector3.ZERO,.59)
	vue.make_current()
	cadrer(socle.heros.position)

func mur(p:Vector3,taille:Vector3):
	var corps := StaticBody3D.new()
	var forme := CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=taille
	corps.add_child(forme)
	add_child(corps)
	corps.position=p

func quitter():
	for n in ville: get_parent().add_child(n)
	ville.clear()
	for n in options: n.show()
	socle.get_node("Lumiere").shadow_enabled=ombres
	socle.corps.set_shader_parameter("fixes",fixes)
	get_parent().placer(retour.origin,angles.x)
	socle.cmd.pitch=angles.y
	socle.tourne=angles.z
	socle.cam.make_current()
	get_parent().remove_child(self)
	queue_free()

func _exit_tree():
	# Fermeture du jeu dans la salle.
	for n in ville: n.free()
	ville.clear()

func cadrer(p:Vector3):
	var debout := get_viewport().get_visible_rect().size.aspect()<1.
	vue.fov=92 if debout else 66
	var distance := 4.2 if debout else 3.65
	var d := Vector3.BACK.rotated(Vector3.UP,socle.cmd.yaw)
	var but := p+Vector3.UP*(1.32 if debout else 1.30)
	# Ramener la caméra vers le haut derrière le héros quand son dos
	# touche un mur. Aucun lissage ne peut sortir de ce volume convexe.
	var recule := distance*cos(socle.cmd.pitch)
	for i in [0,2]:
		if absf(d[i])>.0001:
			recule=minf(recule,(LIMITE-signf(d[i])*but[i])/absf(d[i]))
	var haut := maxf(distance*sin(socle.cmd.pitch),2.6-recule*.65)
	vue.position=but+d*recule+Vector3.UP*minf(HAUTEUR-but.y,haut)
	vue.look_at(but)

func _process(dt):
	var p:Vector3=socle.heros.get_global_transform_interpolated().origin
	cadrer(p)
	ombre.position=Vector3(p.x,.047,p.z)
	temps+=dt
	if not actif: return
	if restantes.is_empty():
		var papier: Node3D=rayons.cachette
		papier.position.y=.76+.08*sin(temps*3.)
		papier.rotation.y=temps*.7
		if p.distance_to(Vector3(papier.position.x,0,papier.position.z))<1.05:
			actif=false
			trouvaille.emit()
		return
	for i in restantes:
		var pile:Vector3=rayons.PILES[i]
		if p.distance_to(pile)<1.17:
			rayons.ranger(i)
			restantes.erase(i)
			if restantes.is_empty():
				var direction := (pile-p).normalized()
				var point := pile+direction*1.1
				rayons.cachette.position=Vector3(clampf(point.x,-4.1,4.1),.76,clampf(point.z,-4.1,4.1))
				rayons.cachette.show()
			break
