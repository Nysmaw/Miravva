extends Node3D
# Les maisons d'une rangée ont le même repère. Les limites sont exprimées
# sur leur axe X local, +Z étant la façade. Aucune modification du modèle source.
var cache := {}

func _ready():
	var rue := [$"../Populaires/Volets",$"../Angles/PanCoupe"]
	var terrasse := $"../Populaires/Terrasse"
	var sud := [$"../Sud/ChezToi"]
	for m in rue+sud+[terrasse]:
		cache[m.name]=m
	for m in rue+sud+[terrasse]:
		match String(m.name):
			"Volets":
				adapter(m,2.34,2.34,2.25)
				combles(m)
			"PanCoupe": adapter(m,3.08,3.08,3.)
			"Terrasse": pass
			"ChezToi": pass # La maison isolée garde ses façades d’origine.



	# Le modèle de la rangée de la taverne ne dépend plus de la rue du héros.
	var loggia=preload("res://ville/palais/maison.gd").new()
	add_child(loggia)
	adapter(loggia,4.11,4.07,4.)
	cache.Loggia=loggia
	var taverne := [
		copie("Volets",-50.80,17.78,-3.03,"89c4ba"),
		copie("Loggia",-57.16,18.94,-3.03,"ffe3b4"),
		copie("Terrasse",-63.63,19.22,-3.03,"eda573")]
	loggia.free()
	adapter(taverne[2],2.34,2.34,2.25)
	joindre(taverne,[2.25,4.,2.25],[3.,3.5,3.],[8.25,9.3,5.57])
	get_child(-1).add_to_group("raccord_ouest")
	var prospecteur := [
		copie("Volets",32.13,47.17,2.313,"edab8c"),
		copie("PanCoupe",28.56,43.08,2.313,"fae6be")]
	joindre(prospecteur,[2.25,3.],[3.,3.],[8.25,9.54])
	get_child(-1).add_to_group("raccord_est")
	for maison in rue+sud+taverne+prospecteur+[terrasse]:
		maison.add_to_group("maisons_rues")

	quais()
	cache.Volets.free()
	ruelle()
	var aile=preload("res://ville/aile.gd").new()
	aile.name="Aile"
	add_child(aile)
	# Le modèle du pan coupé sert encore aux autres îles.
	cache.PanCoupe.free()
	cache.clear()

# Le triangle du pignon, sous le toit. Posé sur le modèle, avant les copies.
func combles(m:Node3D):
	var o=preload("res://chantier/atelier.gd").new(false)
	for s in [-1,1]:
		var x=Vector3.RIGHT*2.268*s
		var a=x+Vector3(0,8.2,-3.05*s)
		var b=x+Vector3(0,8.2,3.05*s)
		o.bouchon(a,x+Vector3.UP*9.72,b,Color("ffce72"),4)
	ajouter(m,o)

# La maison isolée de la rue garde ses deux murs latéraux.
func pignons(m:Node3D):
	var o=preload("res://chantier/atelier.gd").new(false)
	for s in [-1,1]:
		o.bloc(Vector3(2.25*s,4.125,0),Vector3(.026,8.25,6.),Color("ffce72"),Basis.IDENTITY,4)
	ajouter(m,o)
	# Fenêtres du pignon libre, côté canal.
	var f=preload("res://ville/populaires/modele.gd").new(true)
	for y in [1.46,4.15,6.91]:
		f.fenetre(Vector3(-2.25,y,.54),Basis(Vector3.UP,-PI/2.),.39,y>2.,f.TURQUOISE)
	ajouter(m,f)

func ajouter(m:Node3D,o):
	var lot:MeshInstance3D=m.get_node("Proche")
	var st:=SurfaceTool.new()
	st.append_from(lot.mesh,0,Transform3D.IDENTITY)
	st.append_from(o.finir(),0,Transform3D.IDENTITY)
	lot.mesh=st.commit()

# Entre Volets6 et la maison 7 : mur de cour avec porte fermée côté rue,
# simple mur côté canal. Le coin ne sert plus de cul-de-sac.
func ruelle():
	var o=preload("res://chantier/atelier.gd").new(true)
	var corps:=StaticBody3D.new()
	corps.name="Ruelle"
	corps.collision_layer=3
	add_child(corps)
	for mur in [[Vector3(31.62,0,50.70),Vector3(33.50,0,51.73),3.1,true],[Vector3(35.60,0,46.90),Vector3(36.12,0,47.18),3.1,false]]:
		var u:Vector3=(mur[1]-mur[0]).normalized()
		var base:=Basis(u,Vector3.UP,u.cross(Vector3.UP))
		var p:Vector3=(mur[0]+mur[1])*.5
		var l:float=mur[0].distance_to(mur[1])+.1
		var h:float=mur[2]
		o.bloc(p+Vector3.UP*h*.5,Vector3(l,h,.3),Color("e6bb86"),base,4)
		o.bloc(p+Vector3.UP*(h+.07),Vector3(l,.16,.46),o.CRAIE,base,o.PIERRE)
		if mur[3]:
			var f:Vector3=p+base.z*.15
			o.bloc(f+Vector3.UP*1.08,Vector3(1.16,2.16,.1),o.BRUN,base)
			for i in 6:
				o.bloc(f+Vector3.UP*1.06+u*(i-2.5)*.17+base.z*.07,Vector3(.161,2.04,.06),o.CHENE if i%2 else o.TECK,base)
			for s in [-1,1]:
				o.bloc(f+u*.66*s+Vector3.UP*1.08,Vector3(.19,2.16,.22),o.CRAIE,base,o.PIERRE)
			o.bloc(f+Vector3.UP*2.26,Vector3(1.6,.22,.26),o.CRAIE,base,o.PIERRE)
			o.bloc(f+Vector3.UP*.05,Vector3(1.5,.1,.4),o.CRAIE,base,o.PIERRE)
			o.anneau(f+Vector3.UP*1.05+u*.33+base.z*.13,base.z,.09,.03,o.BRONZE,10)
		var c:=CollisionShape3D.new()
		c.shape=BoxShape3D.new()
		c.shape.size=Vector3(l,8.,.34)
		c.transform=Transform3D(base,p+Vector3.UP*4.)
		corps.add_child(c)
	var lot:=MeshInstance3D.new()
	lot.mesh=o.finir()
	lot.material_override=preload("res://ville/populaires/chaux.tres")
	corps.add_child(lot)

func copie(modele:String,x:float,z:float,angle:float,teinte:String)->Node3D:
	var maison:=Node3D.new()
	# Conserver les identifiants historiques des copies encore présentes.
	var numero=get_child_count()+1
	if numero>=5:numero+=1
	if numero>=14:numero+=1
	maison.name=modele+str(numero)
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
			# Le proxy Portee ne sert qu’aux ombres.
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
			# Le débord du toit est aplati contre le mur mitoyen. N'en garder que
			# la rive claire : les tuiles et le bois écrasés au même plan scintillent.
			if m.name=="Volets" and p.y>7.9:
				var debord:bool=(v[f[i]].x<=-g and v[f[i+1]].x<=-g and v[f[i+2]].x<=-g) or (v[f[i]].x>=d and v[f[i+1]].x>=d and v[f[i+2]].x>=d)
				if debord and not (absf(normales[f[i]].x)>.9 and normales[f[i]].x*p.x>0. and couleur[f[i]].b>.6 and couleur[f[i]].r>.8):continue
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
				if rang[i].name=="Volets9" and s<0:
					# Le pignon plein du Tonnelier ferme les 6,3 premiers mètres.
					m.bloc(Vector3(x,7.265,p.z),Vector3(.026,1.97,6.),m.CRAIE,Basis.IDENTITY,4)
					continue
				if rang[i].name=="Volets13" and s<0:
					# Au-dessus de ce niveau le passage a son propre pignon.
					m.bloc(Vector3(x,2.25,p.z),Vector3(.026,4.5,6.),m.CRAIE,Basis.IDENTITY,4)
					continue
				if (not quai and s>0 and rang[i].name!="Terrasse4") or rang[i].name=="ChezToi" or (quai and rang[i].name.begins_with("Terrasse")): continue # pignon extérieur de la maison en pierre ou du pan coupé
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

# Ordre local de gauche à droite. Les collisions restent individuelles.
const QUAIS=[
	[deg_to_rad(209.8),["Volets",-54.41,34.62,"f7cc80"],["Terrasse",-58.5,36.97,"9ac5b9"],["Volets",-62.60,39.31,"ffdeae"]],
	[deg_to_rad(-85.),["Terrasse",-37.41,19.20,"e99b71"],["Volets",-37.82,14.5,"9fcaba"]],
	[deg_to_rad(13.75),["Terrasse",-65.90,8.17,"e9a580"],["Terrasse",-61.30,7.03,"94cabb"]],
	[deg_to_rad(130.21),["Volets",41.54,30.16,"f6c477"]]
]

# Derrière les terrasses, les petites pierres et les menuiseries des
# pignons se lisent en applique, comme les fenêtres des palais.
class TerrasseQuai extends "res://ville/populaires/modele.gd":
	var mitoyen:float
	func bloc(p:Vector3,t:Vector3,col:Color,r:=Basis.IDENTITY,style:=BOIS):
		if p.z<2.45 and t.z<.3 and (p.z< -2.96 or absf(p.x)>2.17) and r.z.dot(p)>2.15:
			if r.z.x*mitoyen>.95 and p.y<5.55:return
			var u=r.x*t.x*.5
			var v=r.y*t.y*.5
			var a=p+r.z*t.z*.5
			face(a-u-v,a+u-v,a+u+v,a-u+v,col,style)
		else:super(p,t,col,r,style)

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
		# Même ordre de création et mêmes noms. Après demi-tour, l’axe X
		# local va de Volets13 à Terrasse12.
		var teintes=[]
		for d in ligne.slice(1):teintes.append(Color(d[3]))
		if rang[0].name=="Terrasse12":
			for liste in [rang,largeur,prof,haut,teintes]:liste.reverse()
		joindre(rang,largeur,prof,haut,true)
		var jonction:=get_child(-1) as MeshInstance3D
		var st:=SurfaceTool.new()
		if rang[0].name=="Volets9":
			var ouest=preload("res://ville/populaires/modele.gd").new(false)
			var bout=rang[0].to_local(rang[2].global_position)+Vector3.RIGHT*2.27
			for y in [1.46,4.15,6.91]:
				for z in [-1.4,1.4]:
					ouest.fenetre(bout+Vector3(0,y,z),Basis(Vector3.UP,PI/2.),.38,y>2.,ouest.TURQUOISE)
			st.append_from(ouest.finir(),0,Transform3D.IDENTITY)
		if rang[0].name=="Volets17":
			# Le pignon libre sur le canal est maintenant le côté +X.
			var pignon=preload("res://ville/populaires/modele.gd").new(true)
			for y in [1.46,4.15,6.91]:
				pignon.fenetre(Vector3(2.25,y,0),Basis(Vector3.UP,PI/2.),.39,false,pignon.TURQUOISE)
			st.append_from(pignon.finir(),0,Transform3D.IDENTITY)
		st.append_from(jonction.mesh,0,Transform3D.IDENTITY)
		for i in rang.size():
			var maison:Node3D=rang[i]
			var g:MeshInstance3D=maison.get_node("Proche")
			if rang[0].name=="Terrasse15":
				var modele=TerrasseQuai.new(true)
				modele.mitoyen=1. if i==0 else -1.
				modele.construire(true)
				g.mesh=modele.finir()
			var teinte:Color=teintes[i]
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
		var groupe:MeshInstance3D=rang[0].get_node("Proche")
		groupe.mesh=st.commit()
		groupe.set_instance_shader_parameter("enduit",Color(0,0,0,0))
		groupe.custom_aabb=rang[0].get_node("Proche").mesh.get_aabb().grow(.15)
		jonction.free()
		if rang[0].name=="Terrasse15":separer_terrasses(groupe)

# Les fleurs, volets et garde-corps sont concentrés au sud. Un unique
# volume englobant les enverrait tous au GPU depuis la rue perpendiculaire.
func separer_terrasses(groupe:MeshInstance3D):
	var a=groupe.mesh.surface_get_arrays(0)
	var pts=a[Mesh.ARRAY_VERTEX]
	var ids=a[Mesh.ARRAY_INDEX]
	var lots=[PackedInt32Array(),PackedInt32Array()]
	for i in range(0,ids.size(),3):
		var u=pts[ids[i]]
		var v=pts[ids[i+1]]
		var w=pts[ids[i+2]]
		var indice=0 if minf(u.z,minf(v.z,w.z))>=2.46 else 1
		lots[indice].append_array(ids.slice(i,i+3))
	for i in lots.size():
		var lot=groupe if i==0 else MeshInstance3D.new()
		if i:
			lot.material_override=groupe.material_override
			groupe.get_parent().add_child(lot)
		# Compacter les sommets pour obtenir la boîte exacte de chaque partie.
		var outil=SurfaceTool.new()
		a[Mesh.ARRAY_INDEX]=lots[i]
		var piece=ArrayMesh.new()
		piece.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		outil.create_from(piece,0)
		outil.deindex()
		outil.index()
		lot.mesh=outil.commit()
		lot.custom_aabb=lot.mesh.get_aabb()
