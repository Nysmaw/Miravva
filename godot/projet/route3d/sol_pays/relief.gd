extends Node3D
const DOSSIER="res://route3d/sol_pays/"
const NX=801
const NZ=831
var plan=JSON.parse_string(FileAccess.get_file_as_string(DOSSIER+"sol.json"))
var h=FileAccess.get_file_as_bytes(DOSSIER+"hauteurs.bin").to_float32_array()
var masque=FileAccess.get_file_as_bytes(DOSSIER+"marche.bin")
var mat=ShaderMaterial.new()
var formes={}
var dalles={}
var precedent=Vector2.INF
var chemins={}
var geysers={}
var tex=PackedByteArray()
func uv(x,s):return Vector2(529.-x*.5,528.+s*.5)
func local(p):return Vector2(-2.-p[0],p[1]-96.)
func _init():
	tex.resize(NX*NZ)
	tex.fill(255)
	for nom in plan.routes:
		var points=PackedVector2Array()
		for q in plan.routes[nom]:points.append(local(q))
		if nom=="hameau":points.append(Vector2(-136.,125.))
		chemins[nom]=points
		for k in range(1,points.size()):
			var a=uv(points[k-1].x,points[k-1].y)
			var b=uv(points[k].x,points[k].y)
			for z in range(maxi(0,floori(minf(a.y,b.y))-6),mini(NZ,ceili(maxf(a.y,b.y))+7)):
				for x in range(maxi(0,floori(minf(a.x,b.x))-6),mini(NX,ceili(maxf(a.x,b.x))+7)):
					var p=Vector2(x,z)
					var d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					tex[x+NX*z]=mini(tex[x+NX*z],roundi(d*255./6.))
func altitude(x,s):
	var p=uv(x,s)
	var a=clampi(floori(p.x),0,NX-2)
	var b=clampi(floori(p.y),0,NZ-2)
	var i=b*NX+a
	var u=p.x-a
	var v=p.y-b
	if u+v<=1.:return h[i]*(1.-u-v)+h[i+1]*u+h[i+NX]*v
	return h[i+NX+1]*(u+v-1.)+h[i+NX]*(1.-u)+h[i+1]*(1.-v)
func libre(x,s):
	var p=Vector2i(uv(x,s).round())
	if p.x<0 or p.y<0 or p.x>=NX or p.y>=NZ or masque[p.x+p.y*NX]!=1:return false
	return altitude(x,s)>-.94 or (absf(x)<1.55 and absf(s-90.)<8.)
func arbre(x,s):
	if not libre(x,s):return false
	var p=Vector2(x,s)
	for pts in chemins.values():
		for i in range(1,pts.size()):
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,pts[i-1],pts[i]))<18.:return false
	return true
func installer(route):
	mat=route.mat("sol_pays/terre",{"vert":"prairie.webp","ocre":"argile.webp","humus":"litiere.webp"})
	mat.set_shader_parameter("relief",ImageTexture.create_from_image(Image.create_from_data(NX,NZ,false,Image.FORMAT_RF,h.to_byte_array())))
	mat.set_shader_parameter("routes",ImageTexture.create_from_image(Image.create_from_data(NX,NZ,false,Image.FORMAT_R8,tex)))
	var ombres=PackedByteArray()
	ombres.resize(NX*NZ)
	for t in route.arbres:
		var p=uv(t.x+.75*t.z,t.y-.65*t.z)
		for j in range(-5,6):
			for i in range(-5,6):
				var q=p.floor()+Vector2(i,j)
				var idx=int(q.y)*NX+int(q.x)
				ombres[idx]=maxi(ombres[idx],roundi(255.*(1.-smoothstep(1.45*t.z,2.95*t.z,p.distance_to(q)))))
	mat.set_shader_parameter("ombres",ImageTexture.create_from_image(Image.create_from_data(NX,NZ,false,Image.FORMAT_R8,ombres)))
	for n in [30,32]:
		for pas in [1,2,4,8]:formes[Vector2i(n,pas)]=grille(n,pas)
	var mer=MeshInstance3D.new()
	mer.mesh=PlaneMesh.new()
	mer.mesh.size=Vector2(2800,2800)
	mer.position=Vector3(258,-1,226)
	mer.material_override=route.mat("mer",{})
	add_child(mer)
	frontieres(route)
	ponts(route)
	reperes()

# Les cellules du masque couvrent 2 m de côté. Regrouper les bandes contiguës
# par secteur pour ne dessiner que les bassins proches.
func frontieres(route):
	var lots={}
	var niveaux=PackedByteArray()
	niveaux.resize(masque.size())
	var eau=plan.bassins_vapeur.eau_y
	var mat_eau=route.mat("essai/bassins",{})
	for i in masque.size():
		if masque[i]==4:niveaux[i]=255
		elif masque[i]==3:
			niveaux[i]=100
			var x=1058-2*(i%NX)
			var z=1056-2*(i/NX)
			var cellule=Vector2i(floori(x/18.),floori(z/18.))
			var p=Vector3(x,eau,z)
			var milieu=Vector3(cellule.x*18+9,eau,cellule.y*18+9)
			if not geysers.has(cellule) or p.distance_squared_to(milieu)<geysers[cellule].distance_squared_to(milieu):
				geysers[cellule]=p
			if i%NX!=0 and masque[i-1]==3:continue
			var j=i+1
			while j%NX!=0 and j<masque.size() and masque[j]==3:j+=1
			var secteur=z/64
			if not lots.has(secteur):lots[secteur]=route.Lot.new()
			var lot=lots[secteur]
			var debut=lot.pts.size()
			for dx in [1,1-2*(j-i)]:
				for dz in [-1,1]:
					var v=Vector3(x+dx,eau,z+dz)
					lot.point(v,Vector2(v.x,-v.z),Color.WHITE)
			lot.face(debut,debut+1,debut+3,debut+2)
	for lot in lots.values():lot.installer(self,mat_eau)
	mat.set_shader_parameter("zones",ImageTexture.create_from_image(Image.create_from_data(NX,NZ,false,Image.FORMAT_R8,niveaux)))

func grille(n,pas):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for z in range(0,n,pas):
		for x in range(0,32,pas):
			var fin=mini(n,z+pas)
			var a=Vector3(-x,0,-z)*2.
			var b=Vector3(-x-pas,0,-z)*2.
			var c=Vector3(-x,0,-fin)*2.
			var d=Vector3(-x-pas,0,-fin)*2.
			if pas==1 or (x>0 and z>0 and x+pas<32 and fin<n):
				for v in [a,b,c,c,b,d]:st.add_vertex(v)
			else:
				var tour=[a,b,d,c,a]
				for k in 4:
					var f=tour[k]
					var g=tour[k+1]
					var m=int(f.distance_to(g)/2.) if [z==0,x+pas==32,fin==n,x==0][k] else 1
					for i in m:
						st.add_vertex((a+d)*.5)
						st.add_vertex(f.lerp(g,float(i)/m))
						st.add_vertex(f.lerp(g,float(i+1)/m))
	st.index()
	var mesh=st.commit()
	mesh.surface_set_material(0,mat)
	return mesh
func actualiser(p):
	if p.distance_squared_to(precedent)<16.:return
	precedent=p
	var centre=Vector2i((uv(p.x,p.y)/32.).floor())
	var actifs={}
	for z in range(maxi(0,centre.y-5),mini(26,centre.y+6)):
		for x in range(maxi(0,centre.x-5),mini(25,centre.x+6)):
			var cle=Vector2i(x,z)
			var o=Vector2(1058,-1056)+Vector2(-x,z)*64.
			var distance=(p-o+Vector2(32,-32)).length()
			if distance>269. and (distance>277. or not dalles.has(cle)):continue
			var ligne=30 if z==25 else 32
			var pas=1 if distance<84. else (2 if distance<129. else (4 if distance<190. else 8))
			var dalle=dalles.get(cle)
			if not dalle:
				dalle=MeshInstance3D.new()
				dalle.position=Vector3(o.x,0,-o.y)
				dalle.custom_aabb=AABB(Vector3(-64,-16,-ligne*2),Vector3(64,120,ligne*2))
				add_child(dalle)
			var forme=formes[Vector2i(ligne,pas)]
			if dalle.mesh!=forme:dalle.mesh=forme
			actifs[cle]=dalle
	for cle in dalles:
		if not actifs.has(cle):dalles[cle].queue_free()
	dalles=actifs

func reperes():
	for k in {"village":"Village","ecluses":"Écluses","fort_est":"Fort est","fort_ouest":"Fort ouest","sources":"Sources chaudes","ruines":"Ruines","phare":"Phare"}:
		var titre={"village":"Village","ecluses":"Écluses","fort_est":"Fort est","fort_ouest":"Fort ouest","sources":"Sources chaudes","ruines":"Ruines","phare":"Phare"}[k]
		var p=local(plan.lieux[k].centre)
		var ile=k in ["phare","ruines"]
		var q=p+Vector2(0,5. if ile else 9.)
		var b=MeshInstance3D.new()
		b.mesh=BoxMesh.new()
		b.mesh.size=Vector3(4.,8.,4.) if ile else Vector3(6.,8.,6.)
		b.position=Vector3(q.x,altitude(q.x,q.y)+1.,-q.y)
		# Aux Écluses, la première maison remplace le bloc provisoire.
		if k=="ecluses":
			nom(titre,b.position+Vector3.UP*5.)
			b.free()
			continue
		b.material_override=StandardMaterial3D.new()
		b.material_override.albedo_color=Color("929da6")
		add_child(b)
		nom(titre,b.position+Vector3.UP*5.)
	for k in plan.sorties:
		var p=local(plan.sorties[k])
		nom(k,Vector3(p.x+2.7,altitude(p.x,p.y)+2.5,-p.y))
func nom(titre,p):
	var l=Label3D.new()
	l.text=titre
	l.position=p
	l.font_size=42
	l.pixel_size=.027
	l.outline_modulate=Color("113447")
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.visibility_range_end=164.
	add_child(l)

# Même axe et même flèche que les ponts de ville. La bascule se fait
# à la culée continentale, les collisions du tablier restent en ville.
func ponts(route):
	for nom_porte in ["est","ouest"]:
		var ligne=plan.ponts_ville[nom_porte]
		var a=local(ligne[0])
		var b=local(ligne[1])
		var lot=route.Lot.new()
		var pas=a.distance_to(b)/28.
		for j in 28:
			var u=(j+.5)/28.
			var y=4.2*u*(1.-u)
			var p=Vector3(0,y-.18,u*28.*pas)
			route.boite(lot,p,Vector3(4.6,.38,pas+.02),Color("ffe6bb"))
			for cote in [-1,1]:
				var q=p+Vector3(cote*2.17,.54,0)
				route.boite(lot,q,Vector3(.36,.74,pas+.02),Color("dfb582"))
				route.boite(lot,q+Vector3.UP*.38,Vector3(.49,.13,pas+.02),Color("ffe6bb"))
		lot.installer(self,route.roc)
		var pont=get_child(-1)
		pont.position=Vector3(a.x,0,-a.y)
		pont.rotation.y=atan2(b.x-a.x,a.y-b.y)
		nom("Port-Écume",pont.position+Vector3.UP*3.4)
