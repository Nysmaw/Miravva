@tool
extends "res://ville/place.gd"

func construire():
	porte()

var battants := []

func porte():
	# Deux vantaux pleins sous une voûte de claveaux calcaires.
	repere.origin=Vector3(-2,0,87.45)
	obstacle(Vector3(0,2.7,0),Vector3(6.6,5.6,1.28))
	sol.collision_layer=1
	var mur:=StaticBody3D.new()
	mur.collision_layer=2
	add_child(mur)
	var forme:=CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=Vector3(6.6,5.6,1.28)
	forme.position=Vector3(-2,2.7,87.45)
	mur.add_child(forme)
	for s in [-1,1]:
		for j in 6:
			pose(Vector3(2.62*s,.25+.5*j,0),Vector3(1.25,.49,1.3),CREME.lerp(SABLE,.14*(j%3)))
		for y in [.21,2.82]:
			pose(Vector3(2.62*s,y,0),Vector3(1.45,.38,1.5),SABLE)
			pose(Vector3(2.62*s,y+.12,0),Vector3(1.48,.06,1.52),BLEU)
		var pivot:=Node3D.new()
		add_child(pivot)
		pivot.position=repere.origin+Vector3(s*2.08,0,0)
		battants.append(pivot)
		var debut:int=lots.Pierre.size()
		for j in 7:
			var x:float=(j+.5)*.294
			var h:=3.+sqrt(maxf(0.,4.4-x*x))
			pose(Vector3(s*x,h*.5,0),Vector3(.292,h,.42),BOIS.lerp(Color("672f21"),.24+.16*(j%2)))
		for y in [.52,2.42,3.54]:
			pose(Vector3(1.02*s,y,-.235),Vector3(1.94,.17,.12),Color("293d4f"))
		pose(Vector3(.23*s,1.52,-.27),Vector3(.17,.31,.16),OR)
		var bois:=MultiMesh.new()
		bois.transform_format=MultiMesh.TRANSFORM_3D
		bois.use_colors=true
		bois.mesh=formes.Pierre
		bois.instance_count=lots.Pierre.size()-debut
		for j in bois.instance_count:
			var piece=lots.Pierre.pop_back()
			bois.set_instance_transform(j,pivot.transform.inverse()*piece[0])
			bois.set_instance_color(j,piece[1])
		var vantail:=MultiMeshInstance3D.new()
		vantail.multimesh=bois
		pivot.add_child(vantail)
	for i in 17:
		var t:=PI*(i+.5)/17.
		var rot:=Basis(Vector3.BACK,t)
		pose(Vector3(0,3,0)+rot.x*2.52,Vector3(1.12,.51,1.25),CREME if i%2 else CREME.lerp(SABLE,.3),"Pierre",rot)
	pose(Vector3(0,5.5,0),Vector3(.61,1.44,1.48),SABLE)
	pose(Vector3(0,5.53,-.76),Vector3(.34,.34,.08),BLEU,"Pierre",Basis(Vector3.BACK,PI/4))
	repere=Transform3D.IDENTITY

func ouvrir():
	# La barrière reste en place pendant la cinématique, commandes coupées.
	var t:=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for pivot in battants:
		t.tween_property(pivot,"rotation:y",sign(pivot.position.x+2.)*1.48,.9)
	await t.finished

func fermer():
	for pivot in battants: pivot.rotation.y=0.
