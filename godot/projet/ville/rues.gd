extends Node3D
# Les maisons d'une rangée ont le même repère. Les limites sont exprimées
# sur leur axe X local, +Z étant la façade. Aucune modification du modèle source.
var cache := {}

func _ready():
	var rue := [$"../Populaires/Volets",$"../Palais/Tourelle",$"../Palais/Loggia",$"../Angles/PanCoupe"]
	var terrasse := $"../Populaires/Terrasse"
	var sud := [$"../Sud/ChezToi",$"../MaisonNord"]
	for m in rue+sud+[terrasse]:
		cache[m.name]=m
	for m in rue+sud+[terrasse]:
		match String(m.name):
			"Volets": adapter(m,2.34,2.34,2.25)
			"Tourelle","Loggia": adapter(m,4.11,4.07,4.)
			"PanCoupe": adapter(m,3.08,3.08,3.)
			"Terrasse": pass
			"ChezToi": adapter(m,3.,1.85,1.85)
			"MaisonNord": adapter(m,2.296,6.,2.3)
	joindre(rue,[2.25,4.,4.,3.],[3.,3.5,3.5,3.],[8.25,9.3,9.3,9.54])
	joindre(sud,[1.85,2.3],[1.85,2.9],[5.5,5.7])

	var taverne := [
		copie("Volets",-50.80,17.78,-3.03,"89c4ba"),
		copie("Loggia",-57.16,18.94,-3.03,"ffe3b4"),
		copie("Terrasse",-63.63,19.22,-3.03,"eda573"),
		copie("PanCoupe",-69.03,19.70,-3.03,"98c9b8")]
	adapter(taverne[2],2.34,2.34,2.25)
	joindre(taverne,[2.25,4.,2.25,3.],[3.,3.5,3.,3.],[8.25,9.3,5.57,9.54])
	var prospecteur := [
		copie("Volets",32.13,47.17,2.313,"edab8c"),
		copie("PanCoupe",28.56,43.08,2.313,"fae6be")]
	joindre(prospecteur,[2.25,3.],[3.,3.],[8.25,9.54])
	for maison in rue+sud+taverne+prospecteur+[terrasse]:
		maison.add_to_group("maisons_rues")

	quais()
	for pierre in [$"../MaisonNord",$"../MaisonNordEst"]:
		for cle in ["Facade","Verre"]: pierre.get_node(cle).visibility_range_end=12.
		pierre.get_node("DeLoin").visibility_range_begin=12.

func copie(modele:String,x:float,z:float,angle:float,teinte:String)->Node3D:
	var maison:=Node3D.new()
	maison.name=modele+str(get_child_count())
	add_child(maison)
	maison.position=Vector3(x,0,z)
	maison.rotation.y=angle
	for element in cache[modele].get_children():
		if element is MeshInstance3D or element is StaticBody3D:
			var enfant=element.duplicate()
			maison.add_child(enfant)
			if enfant is MeshInstance3D:
				enfant.set_instance_shader_parameter("enduit",Color(teinte))
	return maison

func adapter(m:Node3D,g:float,d:float,largeur:float):
	var pierre:=m.has_node("Facade")
	for lot in m.get_children():
		if lot is StaticBody3D and pierre:
			for c in lot.get_children():
				if c.position.x < -g or c.position.x > d: c.free()
		if not lot is MeshInstance3D or lot.name=="Ombre": continue
		if lot.name=="Portee":
			lot.mesh=m.get_node("DeLoin").mesh
			continue
		var a:Array=lot.mesh.surface_get_arrays(0)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var f:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var normales:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
		var couleur:PackedColorArray=a[Mesh.ARRAY_COLOR]
		var faces:=PackedInt32Array()
		for i in range(0,f.size(),3):
			var p:Vector3=(v[f[i]]+v[f[i+1]]+v[f[i+2]])/3.
			if pierre:
				# Retirer la galerie latérale, les pots et le banc du côté mitoyen.
				if p.x < -g-.025 or p.x > d+.025:
					if p.y<5.4 or absf(p.x)>largeur+.72: continue
				if absf(p.x)>largeur-.33 and absf(p.z)<largeur-.04 and p.y<5.45 and ((p.x<0 and g<3.) or (p.x>0 and d<3.)): continue
			elif (absf(p.x)>largeur-.01 and absf(normales[f[i]].x)>.98
					and (m.name!="PanCoupe" or p.x<0.)
					and (m.name!="Terrasse" or p.y<5.57)
					and absf(couleur[f[i]].a-.4)<.02):
				continue
			faces.append(f[i])
			faces.append(f[i+1])
			faces.append(f[i+2])
		for i in v.size():
			var p:=v[i]
			p.x=clampf(p.x,-g,d)
			v[i]=p
		a[Mesh.ARRAY_VERTEX]=v
		a[Mesh.ARRAY_INDEX]=faces
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		lot.mesh=mesh
		if lot.name in ["Facade","Proche","Verre"]: lot.visibility_range_end=14.
		if lot.name=="DeLoin": lot.visibility_range_begin=14.

func joindre(rang:Array,l:Array,profondeur:Array,haut:Array,quai:=false):
	var m=preload("res://chantier/atelier.gd").new(false)
	var lot:=MeshInstance3D.new()
	add_child(lot)
	lot.global_transform=rang[0].global_transform
	for i in rang.size():
		var p:=lot.to_local(rang[i].global_position)
		for s:int in [-1,1]:
			var j:=i+s
			var x:float=p.x+s*l[i]
			if j<0 or j>=rang.size():
				if (not quai and s>0) or rang[i].name=="ChezToi" or (quai and rang[i].name.begins_with("Terrasse")): continue # pignon extérieur de la maison en pierre ou du pan coupé
				m.bloc(Vector3(x,haut[i]*.5,p.z),Vector3(.026,haut[i],2.*profondeur[i]),m.CRAIE,Basis.IDENTITY,4)
				continue
			var voisin:=lot.to_local(rang[j].global_position)
			var milieu:float=(x+voisin.x-s*l[j])*.5
			# Pilastre d'angle, sur chaque bout exposé du mur commun.
			var bas:float=minf(haut[i],haut[j])
			for dir:int in [-1,1]:
				var z:float=p.z+dir*profondeur[i]
				var autre:float=voisin.z+dir*profondeur[j]
				if dir*(z-autre)<-.001: continue
				m.bloc(Vector3(milieu,bas*.5,(z+autre)*.5),Vector3(maxf(.25,absf(x-milieu)*2.+.04),bas,absf(z-autre)+.14),m.CRAIE,Basis.IDENTITY,m.PIERRE)
			if haut[i]>bas:
				m.bloc(Vector3(x,(haut[i]+bas)*.5,p.z),Vector3(.025,haut[i]-bas,2.*profondeur[i]),m.CRAIE,Basis.IDENTITY,4)
			if i<j:
				m.bloc(Vector3(milieu,bas-.08,p.z),Vector3(.31,.18,2.*profondeur[i]),m.CRAIE,Basis.IDENTITY,m.PIERRE)
	lot.mesh=m.finir()
	lot.material_override=preload("res://ville/populaires/chaux.tres")
	lot.visibility_range_end=70.

# Ordre local de gauche à droite. Les collisions restent individuelles.
const QUAIS=[
	[.512,["Terrasse",-25.32,55.25,"efaf8b"],["Volets",-21.21,52.94,"ffe3b4"],["Terrasse",-17.09,50.63,"99cebd"]],
	[.337,["Terrasse",-44.96,60.96,"ffe1ad"],["Volets",-40.51,59.39,"86c5bd"],["Tourelle",-34.56,56.84,"efae88"]],
	[-2.61,["Volets",-48.84,51.59,"ed9c73"],["Terrasse",-52.91,53.98,"ffdf99"]],
	[-2.509,["Terrasse",-40.38,45.55,"f2bd78"],["Volets",-44.18,48.34,"98c9b8"]],
	[.52,["Volets",-62.60,39.31,"f7cc80"],["Terrasse",-58.5,36.97,"9ac5b9"],["Volets",-54.41,34.62,"ffdeae"]],
	[1.658,["Terrasse",-37.41,19.20,"e99b71"],["Volets",-37.82,14.5,"9fcaba"]],
	[-1.502,["Volets",-70.,25.63,"ffdd95"],["Terrasse",-69.68,30.34,"e9a580"],["Terrasse",-69.35,35.05,"94cabb"]],
	[-.869,["Volets",41.54,30.16,"f6c477"]]
]

func quais():
	for ligne in QUAIS:
		var rang:=[]
		var largeur:=[]
		var prof:=[]
		var haut:=[]
		for i in range(1,ligne.size()):
			var d:Array=ligne[i]
			var m:=copie(d[0],d[1],d[2],ligne[0],d[3])
			m.add_to_group("maisons_rues")
			rang.append(m)
			largeur.append(4. if d[0]=="Tourelle" else 2.25)
			prof.append(3.5 if d[0]=="Tourelle" else 3.)
			haut.append({"Volets":8.25,"Terrasse":5.57,"Tourelle":9.3}[d[0]])
		joindre(rang,largeur,prof,haut,true)
		var jonction:=get_child(-1) as MeshInstance3D
		for niveau in ["Proche","DeLoin"]:
			var st:=SurfaceTool.new()
			st.append_from(jonction.mesh,0,Transform3D.IDENTITY)
			for i in rang.size():
				var maison:Node3D=rang[i]
				var g:MeshInstance3D=maison.get_node(niveau)
				var teinte:=Color(ligne[i+1][3])
				var a:=g.mesh.surface_get_arrays(0)
				var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
				var c:PackedColorArray=a[Mesh.ARRAY_COLOR]
				var n:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
				var f:PackedInt32Array=a[Mesh.ARRAY_INDEX]
				var index:=PackedInt32Array()
				var l:float=largeur[i]
				for k in range(0,f.size(),3):
					var p:Vector3=(v[f[k]]+v[f[k+1]]+v[f[k+2]])/3.
					var normal:=n[f[k]]
					var j:=i+int(signf(p.x))
					if j>=0 and j<rang.size() and j!=i:
						var voisin:Vector3=maison.to_local(rang[j].global_position)
						if absf(p.x)>l-.015 and absf(p.z-voisin.z)<prof[j] and p.y<minf(haut[i],haut[j]) and absf(normal.x)>.93:
							continue
					if niveau=="DeLoin" and p.y<haut[i]-.2:
						# Sur le verre, les volets et les jardinières, garder le parement.
						if absf(p.z)>prof[i]+.01 and normal.z*signf(p.z)<.1: continue
						if absf(p.x)>l+.01 and normal.x*signf(p.x)<.1: continue
					index.append(f[k])
					index.append(f[k+1])
					index.append(f[k+2])
				for k in v.size():
					var col:=c[k]
					if absf(col.a-.4)<.02:
						var moduler:=col.lerp(teinte,.88)
						moduler.a=col.a
						c[k]=moduler
					if (v[k].x<0 and i>0) or (v[k].x>0 and i+1<rang.size()):
						v[k].x=clampf(v[k].x,-l-.085,l+.085)
				a[Mesh.ARRAY_VERTEX]=v
				a[Mesh.ARRAY_COLOR]=c
				a[Mesh.ARRAY_INDEX]=index
				var piece:=ArrayMesh.new()
				piece.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
				st.append_from(piece,0,jonction.global_transform.affine_inverse()*maison.global_transform)
				if i: g.free()
			var groupe:MeshInstance3D=rang[0].get_node(niveau)
			groupe.mesh=st.commit()
			groupe.set_instance_shader_parameter("enduit",Color(0,0,0,0))
			groupe.custom_aabb=rang[0].get_node("Proche").mesh.get_aabb().grow(.15)
			groupe.visibility_range_begin=0. if niveau=="Proche" else 13.
			groupe.visibility_range_end=13. if niveau=="Proche" else 145.
		jonction.free()
