extends Node3D
# Petit hameau des Écluses, côté Port-Écume. Le canal, le pont-levis et la place viendront ensuite.
# x et z en repère ville, angle identique à celui de fabrication/maison_a/maison.py.
# Place gardée pour la maison B : (-274.9 ; -120.1), façade vers Port-Écume, angle -138.
const MAISONS=[
	{"nom":"MaisonEclusier","variante":"","place":Vector2(-310.6,-100.7),"angle":-88.},
	{"nom":"MaisonLongue","variante":"longue/","place":Vector2(-285.3,-110.7),"angle":-150.},
	{"nom":"MaisonMiroir","variante":"miroir/","place":Vector2(-266.4,-126.4),"angle":-146.},
	{"nom":"MaisonTerrasse","variante":"terrasse/","place":Vector2(-261.1,-112.3),"angle":-168.}]
const Maison=preload("res://ville/maison_a/treille.gd")
var hasard=RandomNumberGenerator.new()
func installer(h):
	hasard.seed=1608
	for d in MAISONS:
		var maison=Maison.new()
		var p=h.terre.local([d.place.x,d.place.y])
		maison.name=d.nom
		maison.variante=d.variante
		maison.force=Vector3(1.72,1.60,1.40)
		maison.rotation.y=deg_to_rad(d.angle)
		# Le seuil suit l'herbe devant la porte ; le socle descend de 60 cm sous la maison.
		var seuil=Vector3(p.x,0,-p.y)+maison.basis.z*2.3
		maison.position=Vector3(p.x,h.terre.altitude(seuil.x,-seuil.z),-p.y)
		add_child(maison)
		sol(h,maison)
		fleurs(h,maison)
		for o in maison.obstacles:obstacle(h,maison,o[0],o[1])
		for o in maison.obstacles:
			if o[1].y>2. and o[1].x>1.:h.volume(maison.to_global(o[0]-Vector3.UP*.1),o[1]+Vector3(.2,.1,.2),maison.rotation.y)
		h.volume(maison.to_global(maison.obstacles[0][0]+Vector3.UP*1.5),Vector3(maison.obstacles[0][1].x+.4,.7,1.6),maison.rotation.y)
	h.secteurs.clear()
	h.indexer()

# Les marcheurs du pays évitent des disques, la caméra évite des boîtes.
func obstacle(h,maison,centre,t):
	if t.x==t.z:
		disque(h,maison,centre,t.x*.5)
		return
	var nx=maxi(1,ceili(t.x/.45))
	var nz=maxi(1,ceili(t.z/.45))
	var r=minf(.2,minf(t.x,t.z)*.5)
	for i in nx+1:
		for j in nz+1:
			if i in [0,nx] or j in [0,nz]:disque(h,maison,centre+Vector3((t.x*.5-r)*(2.*i/nx-1.),0,(t.z*.5-r)*(2.*j/nz-1.)),r)

func disque(h,maison,q,r):
	var p=maison.to_global(q)
	h.obstacles.append(Vector3(p.x,-p.z,r+.32))

# Un carré de 14 m qui épouse le terrain, juste au-dessus de l'herbe.
func sol(h,maison):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N=28
	for i in N+1:
		for j in N+1:
			var uv=Vector2(i,j)/N
			var p=maison.to_global(Vector3(uv.x*14.-7.5,0,uv.y*14.-7.5))
			st.set_uv(uv)
			st.add_vertex(Vector3(p.x,h.terre.altitude(p.x,-p.z)+.035,p.z))
	for i in N:
		for j in N:
			var k=i*(N+1)+j
			for v in [k,k+1,k+N+1,k+1,k+N+2,k+N+1]:st.add_index(v)
	var lot=MeshInstance3D.new()
	lot.name="Ombre"+maison.name
	lot.mesh=st.commit()
	lot.material_override=ShaderMaterial.new()
	lot.material_override.shader=load("res://ville/maison_a/sol.gdshader")
	lot.material_override.set_shader_parameter("ombre",load("res://ville/maison_a/"+maison.variante+"sol.webp"))
	lot.visibility_range_end=90.
	add_child(lot)

# Quelques fleurs peintes au pied des murs, jamais devant la porte ni le banc.
func fleurs(h,maison):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var murs=[]
	for o in maison.obstacles:
		if o[1].y>2. and o[1].x>1.:murs.append(Rect2(o[0].x-o[1].x*.5,o[0].z-o[1].z*.5,o[1].x,o[1].z))
	var places=[]
	for r in murs:
		for i in int(r.size.x/.6):places.append(Vector3(r.position.x+.3+i*.6,0,r.position.y-.24))
		for i in int(r.size.y/.55):
			places.append(Vector3(r.position.x-.26,0,r.position.y+.2+i*.55))
			places.append(Vector3(r.end.x+.26,0,r.position.y+.2+i*.55))
	for o in maison.obstacles:
		if o[1].x==o[1].z:places.append(o[0]*Vector3(1,0,1)+Vector3(-.12,0,o[1].z*.5+.13))
	for q in places:
		if hasard.randf()<.2 or murs.any(func(r):return r.grow(.1).has_point(Vector2(q.x,q.z))):continue
		var p=maison.to_global(q+Vector3(hasard.randf_range(-.13,.13),0,hasard.randf_range(-.1,.1)))
		p.y=h.terre.altitude(p.x,-p.z)-.03
		var genre=[0,0,3,3,4,1][hasard.randi()%6]
		var t=hasard.randf_range(.42,.68)
		for k in 2:
			var a=hasard.randf()*PI+k*PI*.5
			var d=Vector3(cos(a),0,sin(a))*t*.44
			var haut=Vector3.UP*t
			var coins=[p-d,p+d,p+d+haut,p-d+haut]
			var bords=[Vector2(genre/5.+.004,.79),Vector2((genre+1)/5.-.004,.79),Vector2((genre+1)/5.-.004,.06),Vector2(genre/5.+.004,.06)]
			for i in [0,1,2,0,2,3]:
				st.set_color(Color.WHITE*hasard.randf_range(.92,1.05))
				st.set_uv(bords[i])
				st.add_vertex(coins[i])
	var lot=MeshInstance3D.new()
	lot.name="Fleurs"+maison.name
	lot.mesh=st.commit()
	lot.material_override=h.mat("bouquet",{"feuille":"fleurs.webp"})
	lot.visibility_range_end=70.
	add_child(lot)
