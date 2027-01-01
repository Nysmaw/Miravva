extends SceneTree
# Le passage d'une cellule à la suivante ne dépend pas du cap du héros.
func _initialize():
	run.call_deferred()

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	var m=ville.get_node("Masquage")
	var cam=ville.get_node("Socle").cam
	m.activer(true)
	if not m.actif:
		push_error("Table absente ou signature périmée")
		quit(1)
		return
	var erreurs:=0
	var n:=0
	for pont in preload("res://ville/plan.gd").PONTS:
		for i in 72:
			var a:=Vector3(pont[0],3.7,pont[1])
			var b:=Vector3(pont[2],3.7,pont[3])
			cam.position=a.lerp(b,i/71.)+Vector3.BACK.rotated(Vector3.UP,i*.51)*6.
			m._process(0.)
			var masque=m.cache
			cam.rotate_y(PI)
			m._process(0.)
			if masque!=m.cache: erreurs+=1
			if masque:n+=1
			for j in m.maisons.size():
				for lot in m.lots[j]:
					if (lot.layers==0)!=bool(masque & (1<<j)): erreurs+=1
	m.activer(false)
	for j in m.maisons.size():
		for lot in m.lots[j]:
			if not lot.layers: erreurs+=1
	print("720 positions, ",n," avec masquage, erreurs ",erreurs)
	quit(int(erreurs>0 or n==0))
