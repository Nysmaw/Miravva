extends SceneTree
const Appuis = preload("res://appuis_course.gd")
var erreurs := 0
var contacts := 0
func sol(p: Vector3) -> Vector2:
	contacts += 1
	if absf(p.x - (-.074 if contacts%2 else .074)) > .001: erreurs += 1
	return Vector2(Appuis.Sol.TERRE,.35)

func _initialize():
	run.call_deferred()

func run():
	var monde := Node3D.new()
	root.add_child(monde)
	for hz in [10,30,60,120]:
		contacts = 0
		var fx := Appuis.new()
		fx.installer(monde)
		for i in hz*4:
			var t: float = float(i)/hz
			fx.suivre(t*1.58-.04,Vector3.BACK*5.3*t,0.,false,sol)
		if contacts != 0: erreurs += 1
		for i in hz*4:
			var t: float = float(i)/hz
			fx.suivre(t*1.58-.04,Vector3.BACK*5.3*t,0.,true,sol)
		if contacts != 13: erreurs += 1
		if absf(fx.touches[0].position.y-.362)>.001: erreurs += 1
		fx._process(.25)
		if fx.touches[0].visible or fx.touches[1].visible: erreurs += 1
		fx.suivre(7.,Vector3.ZERO,0.,true,sol)
		if contacts != 13: erreurs += 1
		fx.free()
	var pays=load("res://route3d/sol_pays/sud.gd").new()
	root.add_child(pays)
	pays.set_process(false)
	for essai in [[-6.39,54.,Appuis.Sol.TERRE],[-6.39,71.,Appuis.Sol.HERBE],[0.,90.,Appuis.Sol.AUCUN]]:
		var p=pays.pos(essai[0],essai[1])
		var surface=pays._sol_appui(p)
		print("Sol ", p, " : ", surface)
		if surface.x!=essai[2] or absf(surface.y-p.y)>.001: erreurs+=1
	print("Appuis : ", erreurs, " erreur(s)")
	quit(int(erreurs>0))
