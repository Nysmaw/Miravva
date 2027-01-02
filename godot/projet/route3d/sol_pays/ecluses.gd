extends Node3D
# Futur village des Écluses. Première maison : celle de l'éclusier, tournée vers la route de Port-Écume.
const PLACE=Vector2(-310.6,-100.7) # x et z en repère ville
const ANGLE=-88. # même valeur dans fabrication/maison_a/maison.py
var maison=preload("res://ville/maison_a/treille.gd").new()
func installer(h):
	var p=h.terre.local([PLACE.x,PLACE.y])
	maison.name="MaisonEclusier"
	maison.force=Vector3(1.72,1.60,1.40)
	maison.position=Vector3(p.x,h.terre.altitude(p.x,p.y),-p.y)
	maison.rotation.y=deg_to_rad(ANGLE)
	add_child(maison)
	maison.get_node("Maison").visibility_range_end=170.
	sol(h)
	fleurs(h)
	# Les marcheurs du pays évitent des disques, la caméra évite des boîtes.
	for o in maison.OBSTACLES:
		var t=o[1]
		if t.x==t.z:disque(h,o[0],t.x*.5)
		else:
			var nx=maxi(1,ceili(t.x/.45))
			var nz=maxi(1,ceili(t.z/.45))
			var r=minf(.2,minf(t.x,t.z)*.5)
			for i in nx+1:
				for j in nz+1:
					if i in [0,nx] or j in [0,nz]:disque(h,o[0]+Vector3((t.x*.5-r)*(2.*i/nx-1.),0,(t.z*.5-r)*(2.*j/nz-1.)),r)
	h.volume(maison.to_global(Vector3(-.12,1.6,0)),Vector3(5.5,3.4,3.5),maison.rotation.y)
	h.volume(maison.to_global(Vector3(-.12,3.3,0)),Vector3(5.7,.7,1.6),maison.rotation.y)
	h.secteurs.clear()
	h.indexer()

func disque(h,q,r):
	var p=maison.to_global(q)
	h.obstacles.append(Vector3(p.x,-p.z,r+.32))

# Un carré de 14 m qui épouse le terrain, juste au-dessus de l'herbe.
func sol(h):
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
	lot.name="Ombre"
	lot.mesh=st.commit()
	lot.material_override=ShaderMaterial.new()
	lot.material_override.shader=load("res://ville/maison_a/sol.gdshader")
	lot.material_override.set_shader_parameter("ombre",load("res://ville/maison_a/sol.webp"))
	lot.visibility_range_end=90.
	add_child(lot)

# Quelques fleurs peintes au pied des murs et des poteaux, jamais devant la porte ni le banc.
func fleurs(h):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hasard=RandomNumberGenerator.new()
	hasard.seed=1608
	var places=[]
	for i in 9:places.append(Vector3(-2.7+i*.62,0,-1.85))
	for i in 6:places.append(Vector3(2.78,0,-1.5+i*.58))
	for i in 5:places.append(Vector3(-3.05,0,-1.5+i*.5))
	for p in [Vector3(-1.66,0,1.86),Vector3(-4.35,0,3.15),Vector3(-4.1,0,2.85),Vector3(-1.62,0,3.18),Vector3(-3.1,0,2.35),Vector3(-4.4,0,.95),Vector3(2.62,0,2.1),Vector3(2.9,0,1.75)]:places.append(p)
	for q in places:
		if hasard.randf()<.14:continue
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
	lot.name="Fleurs"
	lot.mesh=st.commit()
	lot.material_override=h.mat("bouquet",{"feuille":"fleurs.webp"})
	lot.visibility_range_end=70.
	add_child(lot)
