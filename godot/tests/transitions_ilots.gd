extends SceneTree
# À lancer sous Compatibility avec --fixed-fps 60 et --disable-vsync.
const Plan=preload("res://ville/plan.gd")
var s
var m
var vues:=0
var murs:=0
var erreurs:=0
var changements:={}
var pire:=0
var total:=[0,0]
var triangles:=[0,0]
var appels:=[0,0]
var avant:={}
var apres:={}
func _initialize():run.call_deferred()

func placer(p:Vector3,angle:float):
	s.heros.position=p
	s.heros.reset_physics_interpolation()
	s.cmd.yaw=angle
	s.cible=Vector3.ZERO
	s.bras=1.
	s.passage.actif=-1
	s._process(.05)
	s.cam.reset_physics_interpolation()
	s.passage.actualiser(p)
	m._process(0.)

func run():
	var ville=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(ville)
	s=ville.get_node("Socle")
	m=ville.get_node("Masquage")
	s.cam.make_current()
	s.cmd.visible=true
	s.get_node("Ecran").visible=false
	physics_interpolation=false
	await physics_frame
	await physics_frame
	paused=true
	Engine.time_scale=0.
	var g=m.lointain
	assert(m.actif and g.modeles.size()==10)
	var nb=0
	for nom in g.modeles:
		for piece in g.modeles[nom]:
			nb+=1
			assert(piece.normal!=piece.reduit)
			assert(piece.reduit.surface_get_array_index_len(0)<piece.normal.surface_get_array_index_len(0) or piece.normal.surface_get_array_index_len(0)==0)
	assert(nb==49)
	# Repérer de vraies bascules en marchant dans les deux sens.
	var routes=[]
	# Approche des deux digues, du quai vers les phares.
	routes.append([Vector3(26.8,0,-13),Vector3(33,0,-40)])
	routes.append([Vector3(-43.5,0,-12.5),Vector3(-42,0,-39)])
	for chemin in Plan.CHEMINS+Plan.DIGUES:
		var ligne=[]
		for d in chemin: ligne.append(Vector3(d[0],0,d[1]))
		routes.append(ligne)
	var mur=[]
	for ligne in ville.get_node("Muraille").traces:
		for point in ligne: mur.append(point+Vector3.UP*7.6)
	routes.append(mur)
	for route in routes:
		for sens in 2:
			var depart=true
			var limite=0
			for i in range(1,route.size()):
				var a:Vector3=route[i-1]
				var b:Vector3=route[i]
				var pas=maxi(1,ceili(a.distance_to(b)))
				for j in pas:
					var p=a.lerp(b,float(j)/pas)
					var angle=atan2(a.x-b.x,a.z-b.z) if p.y<2. else atan2(p.x,p.z)
					avant.clear()
					for nom in g.modeles:
						for e in g.modeles[nom]: avant[e]=e.loin
					placer(p,angle)
					var focus=""
					apres.clear()
					for nom in g.modeles:
						for e in g.modeles[nom]:
							apres[e]=e.loin
							if e.loin!=avant[e] and s.cam.is_position_in_frustum(e.centre):
								if focus=="" or changements.get(nom,0)<changements.get(focus,0): focus=nom
					if not depart and focus!="" and limite<(12 if p.y>2 else 4) and changements.get(focus,0)<10:
						changements[focus]=changements.get(focus,0)+1
						limite+=1
						await comparer(p,focus)
					depart=false
			route.reverse()
	print("Vues ",vues," mur ",murs," bascules ",changements," pic ",pire," erreurs ",erreurs)
	print("Sommes µs ",total," triangles ",triangles," appels ",appels)
	m.activer(false)
	for groupe in g.modeles.values():
		for e in groupe: assert(e.objet.mesh==e.normal)
	quit(int(erreurs>0 or murs==0 or changements.size()!=10 or vues<10))

func comparer(p,focus):
	# A et B au même instant. Chronométrer la deuxième image de chaque état.
	# Comparer deux images consécutives sans intercaler la remise à zéro
	# de tous les modèles du banc de mesure (elle change l’ordre de dessin).
	for e in avant: e.regler(avant[e])
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var pixels=root.get_texture().get_image().get_data()
	for e in apres: e.regler(apres[e])
	await RenderingServer.frame_post_draw
	var ref=root.get_texture().get_image().get_data()
	for i in ([0,1] if vues%2==0 else [1,0]):
		for e in apres: e.regler(i==1 and apres[e])
		await RenderingServer.frame_post_draw
		var debut=Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var us=Time.get_ticks_usec()-debut
		var tris=root.get_render_info(0,1)
		var dessins=root.get_render_info(0,2)
		total[i]+=us
		triangles[i]+=tris
		appels[i]+=dessins
		print("MESURE,",vues,",",i,",",us,",",tris,",",dessins)
	var pic=0
	if pixels!=ref:
		for k in pixels.size(): pic=maxi(pic,absi(pixels[k]-ref[k]))
	print("Bascule ",vues," ",focus," ",p," écart maximal ",pic)
	pire=maxi(pire,pic)
	if pic>0: erreurs+=1
	for e in apres:e.regler(apres[e])
	vues+=1
	if p.y>2: murs+=1
