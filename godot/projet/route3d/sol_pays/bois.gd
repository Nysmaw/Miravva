extends "../sud.gd"
# Les deux versants du virage utilisent les mêmes graines par tranche de 10 m.
var modele=[]
var epines=[]
var raccord=[]
func installer():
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
	for s in range(0,int(h.trajet.get_baked_length()),10):bande(s)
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
	var pins=s>h.trajet.get_baked_length()-42.
	for i in (15 if pins else 12):
		var b=s+r(0.,10.)
		var d=(r(5.,9.) if i<4 else r(10.,46.))*(1 if i%2 else -1)
		var xy=h.bois_xy(b,d)
		var x=xy.x
		b=xy.y
		if b>=278. or (b>268. and absf(x-h.CENTRE)<31.):continue
		if not h.terre.arbre(x,b):continue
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
			var xy=h.bois_xy(b,r(2.5,6.)*(-1 if j%2 else 1))
			var x=xy.x
			b=xy.y
			if b>277. or not h.terre.libre(x,b):continue
			h.nature.touffe(racines,point(x,b),r(.09,.43),.48,5)
	if racines.pts.size():
		racines.installer(h,h.mat("brins",{}))
		h.get_child(-1).visibility_range_end=25.

