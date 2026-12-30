@tool
extends "res://ville/place.gd"

# Coordonnées monde. Les extrémités du palier sont celles du pont existant.
func construire():
	var r := Basis(Vector3.UP,SUD)
	var a := r*Vector3(-3,0,26.8)
	var b := r*Vector3(3,0,26.8)
	var trace := PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z),
		Vector2(10,28),Vector2(17,28.6),Vector2(21.3,31.2),Vector2(22,39),
		Vector2(21.5,49),Vector2(18,53.1),Vector2(10,54),Vector2(4,54),
		Vector2(-5,53.2),Vector2(-8,49),Vector2(-7.6,35),Vector2(-6,30),Vector2(2,28)])
	daller(trace)
	for i in range(1,trace.size()):
		var u:=trace[i]
		var v:=trace[(i+1)%trace.size()]
		var p:=Vector3(u.x,0,u.y)
		var q:=Vector3(v.x,0,v.y)
		pose((p+q)*.5-Vector3.UP*.965,Vector3(.38,1.9,p.distance_to(q)+.1),CREME,"Dalles",Basis(Vector3.UP,atan2(q.x-p.x,q.z-p.z)))
		if i!=8: bord(p,q)
	porte()

var battants := []

func porte():
	# Deux vantaux pleins sous une voûte de claveaux calcaires.
	repere.origin=Vector3(7,0,53.45)
	obstacle(Vector3(0,2.7,0),Vector3(6.6,5.6,1.28))
	sol.collision_layer=1
	var mur:=StaticBody3D.new()
	mur.collision_layer=2
	add_child(mur)
	var forme:=CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=Vector3(6.6,5.6,1.28)
	forme.position=Vector3(7,2.7,53.45)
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
		t.tween_property(pivot,"rotation:y",sign(pivot.position.x-7.)*1.48,.9)
	await t.finished

func fermer():
	for pivot in battants: pivot.rotation.y=0.
