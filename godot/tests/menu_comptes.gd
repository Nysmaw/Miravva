extends SceneTree
class Simulation:
	extends "res://comptes/service.gd"
	var creation=false
	var supprime=false
	func demander(_adresse:String,creer:bool):
		creation=creer
		return {}
	func verifier(_adresse:String,code:String):
		if code!="123456":return false
		id="01234567-abcd-0123-4567-0123456789ab"
		return true
	func partie(args:Dictionary):
		return {"revision":0} if args.is_empty() else {"revision":1}
	func appel(route:String,_params:Dictionary,_prive=false,_essai=true) -> Dictionary:
		supprime=route.ends_with("effacer_miravva")
		return {"supprime":supprime}

func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	test.call_deferred()

func toucher(b):
	for presse in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=presse
		e.position=b.get_global_rect().get_center()
		root.push_input(e,true)
		await process_frame
	for i in 4:await process_frame

func test():
	root.size=Vector2i(390,844)
	change_scene_to_file("res://comptes/menu.tscn")
	await scene_changed
	for i in 6:await process_frame
	var menu=current_scene.get_child(0)
	var liste=menu.colonne
	var api=Simulation.new()
	menu.sync.api.free()
	menu.sync.api=api
	menu.sync.add_child(api)
	print("Accueil ",liste.size)
	await toucher(liste.get_child(2))
	if not liste.get_child(2) is LineEdit:
		print("Échec du toucher Connexion")
		quit(1)
		return
	await toucher(liste.get_child(-1))
	await toucher(liste.get_child(3))
	assert(liste.get_child(2) is LineEdit)
	liste.get_child(2).text="test@example.invalid"
	await toucher(liste.get_child(3))
	assert(api.creation)
	liste.get_child(2).text="123456"
	await toucher(liste.get_child(4))
	assert(liste.get_child(2).text=="Nouvelle aventure")
	await toucher(liste.get_child(2))
	assert(menu.info.text=="Partie synchronisée.")
	await toucher(liste.get_child(-1))
	liste.get_child(2).text="SUPPRIMER"
	await toucher(liste.get_child(3))
	assert(not api.supprime)
	liste.get_child(2).text="123456"
	await toucher(liste.get_child(3))
	assert(api.supprime and api.id=="")
	await toucher(liste.get_child(-1))
	for i in 15:await process_frame
	assert(current_scene.scene_file_path=="res://histoire/ouverture.tscn")
	print("Accueil, connexion, création et invité OK")
	quit()
