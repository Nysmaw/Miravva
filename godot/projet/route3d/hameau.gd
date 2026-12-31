extends "res://route3d/sud.gd"
# Les maisons, clôtures et le moulin de sud.gd existent déjà dans paysage.scn.
const PUITS=Vector2(-74.,125.)
const PIERRE=Color(.82,.67,.5)
const VOLETS=Color(.19,.34,.37)

func installer(puits_xy=PUITS):
	# Le lot de la barrière contient aussi le panneau et la clôture du fort.
	# Retirer seulement les triangles de l'entrée du sentier de cette instance.
	for n in h.paysage.get_children():
		var a=n.get_aabb()
		if not n.material_override.shader.resource_path.ends_with("/patine.gdshader"):continue
		if not a.has_point(point(-12.,h.sentier(-12.))+Y*.4):continue
		var tab=n.mesh.surface_get_arrays(0)
		var indices=PackedInt32Array()
		for i in range(0,tab[Mesh.ARRAY_INDEX].size(),3):
			var p=tab[Mesh.ARRAY_VERTEX][tab[Mesh.ARRAY_INDEX][i]]
			if absf(p.x+12.)<1. and absf(-p.z-h.sentier(-12.))<4.:continue
			for j in 3:indices.append(tab[Mesh.ARRAY_INDEX][i+j])
		tab[Mesh.ARRAY_INDEX]=indices
		n.mesh=ArrayMesh.new()
		n.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,tab)
	h.obstacles=h.obstacles.filter(func(o):return not (absf(o.x+12.)<.1 and absf(o.y-h.sentier(-12.))<4.))
	bois=h.Lot.new()
	matiere=h.mat("patine",{"grain":"peint_bois.jpg"})
	for i in fermes.size():
		var f=fermes[i]
		var moulin=i==0
		var p=point(f.x,h.eau(f.x)+10.2 if moulin else f.y)
		var angle=0. if moulin else [.48,1.28,-.35,.86][int(absf(f.x))%4]
		var a=5.1 if moulin else 4.1
		var debut=bois.pts.size()
		if h.has_method("rive"):chaume(p,angle,a,moulin)
		for k in [-1,1]:
			for j in [-1,1]:
				volets(p+X*j*2.15+Z*k*3.71+Y*1.68,X,Z*k,i)
				volets(p+X*k*(a+.2)+Z*j*1.81+Y*1.69,Z,X*k,i)
			var seuil=p+Z*k*3.71
			bloc(seuil,Vector3(1.8,.29,.8),PIERRE)
			for j in 7:bloc(seuil+X*(j-3)*.17+Y*1.34,Vector3(.158,2.52,.07),MIEL*(.72+.1*(j%3)))
			for y in [.42,2.22,2.73]:bloc(seuil+Y*y+Z*k*.06,Vector3(1.39,.12,.1),BRUN)
			bloc(seuil+X*.42+Y*1.3+Z*k*.14,Vector3(.12,.12,.12),PAILLE)
			var rive=p+Y*(5.46 if moulin else 3.8)+Z*k*4.44
			for j in (0 if h.has_method("rive") else 52):
				var bas=rive+X*(a+.66)*(j/25.5-1.)
				barre(bas-Y*(.18+.08*sin(j*4.)),bas+Y*.64-Z*k*.63,.154,PAILLE*(.79+.18*cos(j*2.2)))
			for j in 19:
				var t=j/18.*2.-1.
				obstacle(p+Vector3(a*t,0,3.55*k).rotated(Y,angle),.34)
				obstacle(p+Vector3(a*k,0,3.55*t).rotated(Y,angle),.31)
		for j in range(debut,bois.pts.size()):bois.pts[j]=p+(bois.pts[j]-p).rotated(Y,angle)
	bois.installer(h,matiere)
	h.get_child(-1).visibility_range_end=48.
	bois=h.Lot.new()
	puits(point(puits_xy.x,puits_xy.y))
	bois.installer(h,matiere)
	h.get_child(-1).visibility_range_end=83.
	h.secteurs.clear()
	h.indexer()

func volets(p,u,v,i):
	for j in 6:
		var q=p+u*(j-2.5)*.198
		barre(q-Y*.78,q+Y*.78,.187,(VOLETS if i%2 else MIEL)*(.74+.09*(j%3)))
	for y in [-.8,-.52,.52,.8]:
		var q=p+Y*y+v*.1
		barre(q-u*.72,q+u*.72,.113,BRUN)
	for k in [-1,1]:
		var q=p+u*k*.32+v*.11
		barre(q-u*k*.24-Y*.5,q+u*k*.24+Y*.5,.087,BRUN)

func puits(p):
	obstacle(p,1.23)
	for rang in 5:
		for i in 16:
			var a=(i+.5*(rang%2))*TAU/16.
			var u=Vector3(cos(a),0,sin(a))
			var v=u.cross(Y)
			var q=p+u*(1.06 if rang==4 else 1.)+Y*(rang*.26-.07)
			barre(q-v*.19,q+v*.19,.39,PIERRE*(.78+.17*sin(i*7.+rang*4.)),.25)
	for k in [-1,1]:
		var m=p+Z*k*1.03
		barre(m+Y*.8,m+Y*3.42,.18,BRUN)
		for i in 9:
			var a=p+Y*(3.52-i*.083)+X*k*(.09+i*.168)
			barre(a-Z*1.48,a+Z*1.48,.21,MIEL*(.93-.16*(i%2)))
		barre(m+Y*1.92,m+Y*2.64+X*k*.86,.13,BRUN)
	barre(p+Y*2.13-Z*1.47,p+Y*2.13+Z*1.47,.24,MIEL)
	barre(p+Y*2.13,p+Y*.34,.045,PAILLE)
	bloc(p+Y*.43,Vector3(1.17,.1,1.17),Color(.08,.33,.41))

# Une couverture continue avec un ourlet arrondi et un faîtage bombé.
func chaume(p,angle,a,moulin):
	var lot=h.Lot.new()
	var centre=p+Y*(5.6 if moulin else 3.94)
	var u=X.rotated(Y,angle)
	var v=Z.rotated(Y,angle)
	var nb=ceili((a+.94)*16.)
	for k in [-1,1]:
		for j in nb+1:
			var x=(a+.94)*(2.*j/nb-1.)
			var touffe=sin(j*3.47+angle)*.052+.054*sin(j*9.1+k)
			var profil=[Vector2(4.09,-.46),Vector2(4.57,-.44),Vector2(4.81,-.32),Vector2(4.86,-.11),Vector2(4.72,.15),Vector2(4.46,.36),Vector2(3.41,1.22),Vector2(2.29,2.13),Vector2(1.09,3.3),Vector2(.42,3.98),Vector2(.2,4.14),Vector2(0.,4.18)]
			for l in profil.size():
				var q=profil[l]
				var b=touffe*(1.-smoothstep(3.,7.,l))
				var r=centre+u*x+v*k*(q.x+b)+Y*(q.y-b+.027*sin(3.*x))
				var t=lot.pts.size()
				lot.point(r,Vector2(x,6.-q.y+.43*q.x),Color.WHITE*(.74+.26*smoothstep(0.,4.,l)))
				var m=profil.size()
				if j and l:lot.face(t-m-1,t-1,t,t-m)
				if j==0 or j==nb:
					if l>1:lot.face(t-1,t,t-l,t-l)
	lot.installer(h,h.mat("essai/chaume",{}))
