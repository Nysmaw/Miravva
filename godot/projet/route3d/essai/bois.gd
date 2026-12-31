extends "../sud.gd"
# Les deux versants du virage utilisent les mêmes graines par tranche de 10 m.
var modele=[]
var epines=[]
var raccord=[]
func installer():
	if h.fort:
		var mer=MeshInstance3D.new()
		mer.mesh=PlaneMesh.new()
		mer.mesh.size=Vector2(1200,1200)
		mer.position=Vector3(0,-1,-380)
		mer.material_override=h.mat("mer",{})
		h.add_child(mer)

	frontieres()
	for i in 4:
		h.branches=h.Lot.new()
		h.couronne=h.Lot.new()
		var p=point(0,0)
		h.nature.chene(p,1.,false,i)
		modele.append(gabarit(p))
		h.branches=h.Lot.new()
		h.couronne=h.Lot.new()
		sapin(p,10.+i)
		epines.append(gabarit(p))
	for s in range(190 if h.fort else 210,500 if h.fort else 340,10):
		bande(s)
	terrain()
	if not h.fort:
		for i in fermes.size():
			var f=fermes[i]
			var moulin=i==0
			var p=point(f.x,h.eau(f.x)+10.2 if moulin else f.y)
			var angle=0. if moulin else [.48,1.28,-.35,.86][int(absf(f.x))%4]
			h.volume(p+Y*2.35,Vector3(10.6 if moulin else 8.6,5.9,7.65),angle)
			h.volume(p+Y*5.7,Vector3(11.9 if moulin else 9.85,4.2,9.),angle)
		h.volume(point(-78,125)+Y*1.7,Vector3(2.8,3.8,2.7))
		h.volume(Vector3(-53,1.64,-h.eau(-54)-3.5),Vector3(6.6,6.6,2.5))

func degager():
	# Réutiliser la rangée de sommets exacte du terrain de la carrière.
	for n in h.paysage.get_children():
		var a=n.get_aabb()
		var shader=n.material_override.shader.resource_path.get_file()
		if shader=="lisiere.gdshader":n.visible=false
		if shader=="piste.gdshader" and n.get_meta("region",0)==1:
			if -a.position.z>250.:
				h.prolongement.secteurs[1].erase(n)
				n.queue_free()
			elif absf(-a.position.z-h.SEUIL)<.02:
				for v in n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					if absf(-v.z-h.SEUIL)<.02 and not raccord.has(v.x):raccord.append(v.x)
		if shader=="calcaire.gdshader" and absf(a.position.z+171.63)<.2:n.queue_free()
		if shader=="patine.gdshader" and absf(a.position.z+168.09)<.2:
			var tab=n.mesh.surface_get_arrays(0)
			var ids=PackedInt32Array()
			for i in range(0,tab[Mesh.ARRAY_INDEX].size(),3):
				if tab[Mesh.ARRAY_VERTEX][tab[Mesh.ARRAY_INDEX][i]].z< -166.:continue
				for j in 3:ids.append(tab[Mesh.ARRAY_INDEX][i+j])
			tab[Mesh.ARRAY_INDEX]=ids
			n.mesh=ArrayMesh.new()
			n.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,tab)
	raccord.sort()
	h.obstacles=h.obstacles.filter(func(o):return not (o.x>=-18.1 and o.x<1. and (absf(o.y-168.)<.1 or absf(o.y-170.)<.1)))
	assert(raccord.size()>10)

func gabarit(p):
	var resultat=[]
	for pair in [[h.branches,h.bois],[h.couronne,h.feuilles]]:
		var lot=pair[0]
		for i in lot.pts.size():lot.pts[i]-=p
		lot.installer(h,pair[1])
		var n=h.get_child(-1)
		resultat.append([n.mesh,pair[1]])
		h.remove_child(n)
		n.free()
	return resultat

func sapin(p,haut):
	h.rameau([p-Y*.6,p+Y*1.8,p+Y*haut],[.43,.28,.045],7)
	for j in 9:
		var niveau=j/9.
		var rayon=2.52*(1.-niveau)+.25
		for i in 7:
			var a=i*TAU/7.+j*2.4
			var d=h.radial(a)
			var q=p+Y*(1.9+(haut-2.)*niveau)+d*rayon*r(.81,1.04)
			var v=d.cross(Y)*(.55*rayon+.19)
			var b=p+Y*(q.y-p.y+rayon*.53+1.12)
			var ton=Color(.19,.57,.53)*(.58+.42*niveau)*r(.74,1.24)
			h.couronne.quad(q-v,q+v,b+v*.32,b-v*.32,ton)
			h.couronne.quad(q-v,q+v,p+Y*(q.y-p.y+.37),p+Y*(q.y-p.y+.37),ton*.67)
	for k in 3:h.touffe(h.couronne,p+Y*(haut-1.42),1.7,1.6,k*1.05,Color(.28,.65,.56))

func bande(s):
	h.rng.seed=341+s
	h.nature.hasard.seed=412+s
	var racines=h.Lot.new()
	var pins=s>=330
	for i in (15 if pins else 12):
		var b=s+r(0.,10.)
		var d=(r(5.,9.) if i<4 else r(10.,46.))*(1 if i%2 else -1)
		var x=h.axe(b)+d
		if b>301. and b<336. and d<11.:continue
		if x< -88. or x>h.rive(b)-6.:continue
		if x>h.rive(b)-21. and i%3:continue
		if b>369. and b<436. and absf(d)<34.:continue
		if b>328. and b<380. and d>0. and d<(b-309.)*.36+7.:continue
		if b<356. and b>330. and d<0. and absf(d)<11.:continue
		if h.arbres.any(func(t):return absf(t.y-b)<4. and Vector2(t.x-x,t.y-b).length()<3.65):continue
		var p=point(x,b)
		var t=r(.9,1.34)
		h.arbres.append(Vector3(x,b,t))
		obstacle(p,(.41 if pins else .7)*t)
		var angle=r(0.,TAU)
		for couple in (epines if pins else modele)[i%4]:
			var n=MeshInstance3D.new()
			n.mesh=couple[0]
			n.material_override=couple[1]
			n.position=p
			n.rotation.y=angle
			n.scale=Vector3.ONE*t
			n.visibility_range_end=88.
			h.add_child(n)
			h.zones.append([n,b,98.])
		h.volume(p+Y*3.,Vector3(.88,7.,.88)*t)
		for j in 2:h.nature.touffe(racines,p+h.radial(j*2.41)*r(.48,1.8),r(.3,.57),.22,5)
	if s<380:
		for j in 52:
			var b=s+r(0.,10.)
			var x=h.axe(b)+r(1.59,6.)*(-1 if j%2 else 1)
			h.nature.touffe(racines,point(x,b),r(.09,.43),.48,5)
	if racines.pts.size():
		racines.installer(h,h.mat("brins",{}))
		h.get_child(-1).visibility_range_end=25.

func terrain():
	var mat=h.mat("piste",{"vert":"prairie.webp","ocre":"argile.webp","humus":"litiere.webp"})
	var xs=[]
	for x in range(-130,111):
		if x%4==0 or (x>=-77 and x<=-11 and x%2==0) or (x>=-51 and x<=-7):xs.append(float(x))
	xs.append_array([150.,190.,240.])
	var debut=144. if h.fort else h.SEUIL
	var fin=558. if h.fort else 378.
	for rang in range(ceili((fin-debut)/24.)):
		var g=h.Lot.new()
		for j in 25:
			var s=debut+rang*24.+j
			var proches=h.arbres.filter(func(t):return absf(s-t.y)<10.)
			for x in xs:
				var p=point(x,s)
				if h.fort and s<238. and x>60.:p.y-=smoothstep(60.,108.,x)*30.*(1.-smoothstep(211.,238.,s))
				if s==debut and raccord.size():
					var k=clampi(raccord.bsearch(x),1,raccord.size()-1)
					p.y=lerpf(h.hauteur(raccord[k-1],s),h.hauteur(raccord[k],s),inverse_lerp(raccord[k-1],raccord[k],x))
				var ombre=0.
				for t in proches:
					var d=Vector2(x-t.x-.65*t.z,s-t.y+.6*t.z).length()
					ombre=maxf(ombre,1.-smoothstep(2.*t.z,5.3*t.z,d))
				var dx=x-h.axe(s)
				var bord=absf(dx)-1.94-.13*sin(1.43*s+x)-.14*sin(.97*x-.77*s)
				if s>h.NORD and s<h.NORD+40. and absf(dx)<26.:
					bord=-1.05-.97*(1.-smoothstep(5.,7.,Vector2(dx,s-h.NORD-19.).length()))
					if absf(dx)<2.:bord=-2.
					if absf(dx-16.)<7. and absf(s-h.NORD-29.)<5.:bord=-3.
					ombre=maxf(ombre,.56*smoothstep(23.,26.,absf(dx)))
					for f in [Vector4(15.5,9.,6.5,4.3),Vector4(-16.,12.,4.,8.),Vector4(-14.5,29.,4.,3.)]:
						var m=(Vector2(dx,s-h.NORD)-Vector2(f.x+.8,f.y-.4)).abs()-Vector2(f.z,f.w)
						ombre=maxf(ombre,.8*(1.-smoothstep(0.,2.,maxf(m.x,m.y))))
				var i=g.pts.size()
				g.point(p,Vector2(bord,dx),Color(ombre,1.-smoothstep(10.,15.,x+99.+2.5*sin(s*.09)),0,1.-smoothstep(-19.,-1.,x-h.rive(s))*smoothstep(207.,216.,s)))
				var l=xs.size()
				if i>=l and i%l:g.face(i-l-1,i-1,i,i-l)
		g.installer(h,mat)
		h.zones.append([h.get_child(-1),debut+rang*24.+12.,183.])

func frontieres():
	# Crêtes rocheuses jointives aux extrémités, qui rencontrent l'eau.
	roche=h.Lot.new()
	h.rng.seed=34109
	if h.fort:
		for i in 48:
			var x=-101.+i*2.15
			if x>h.CENTRE-25. and x<h.CENTRE+25.:continue
			var p=point(x,425.+r(-.56,.56))
			pierre(p,2.,r(2.2,4.4),Color(.64,.47,.36),false)
			obstacle(p,1.58)
			h.volume(p+Y*1.35,Vector3(3.1,3.8,3.2))
	else:
		for i in 61:
			var p=point(86.+r(-.31,.31),97.+i*2.01)
			pierre(p,1.94,r(2.2,5.1),Color(.64,.47,.36),false)
			obstacle(p,1.56)
			h.volume(p+Y*1.5,Vector3(3.3,4.,3.3))
	roche.installer(h,h.mat("calcaire",{"pierre":"roche.jpg"}))
	h.get_child(-1).visibility_range_end=100.
