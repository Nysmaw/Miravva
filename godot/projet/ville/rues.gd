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

func joindre(rang:Array,l:Array,profondeur:Array,haut:Array):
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
				if s>0 or rang[i].name=="ChezToi": continue # pignon extérieur de la maison en pierre ou du pan coupé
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
