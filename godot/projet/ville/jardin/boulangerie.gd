extends "res://ville/jardin/pieces.gd"

func batir(ilot,corps,pol):
	var a=ilot.v(pol[2])
	var b=ilot.v(pol[3])
	var c=ilot.v(pol[0])
	var d=ilot.v(pol[1])
	var rue=repere(a,b)
	var canal=repere(c,d)
	ilot.solide(corps,pol,0.,RIVE)
	ilot.seuils.append(rue*Vector3(-1.61,0,1.05))
	# Les murs mitoyens s'arrêtent aux égouts des toits voisins.
	face(d+Y*6.5,a+Y*6.5,a+Y*RIVE,d+Y*RIVE,CREME,ENDUIT)
	toiture(a,b,c,d)
	var proche=SurfaceTool.new()
	var loin=SurfaceTool.new()
	proche.append_from(finir(),0,Transform3D.IDENTITY)
	var simple=get_script().new(false)
	simple.face(d+Y*6.5,a+Y*6.5,a+Y*RIVE,d+Y*RIVE,CREME,ENDUIT)
	simple.toiture(a,b,c,d)
	loin.append_from(simple.finir(),0,Transform3D.IDENTITY)
	var lum=StandardMaterial3D.new()
	lum.vertex_color_use_as_albedo=true
	lum.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for t in [rue,canal]:
		var cote=t==rue
		var m=get_script().new(true)
		var l=(a.distance_to(b) if cote else c.distance_to(d))*.5
		m.facade(l,cote)
		proche.append_from(m.finir(),0,t)
		var legere=get_script().new(false)
		legere.facade(l,cote)
		loin.append_from(legere.finir(),0,t)
		var vitrail=ilot.lot(corps,m.verre.finir(),lum)
		vitrail.transform=t
		vitrail.layers=1 if cote else ilot.Zone.CANAL
		vitrail.cast_shadow=0
		volume(corps,t,Vector3(0,5.6,.25),Vector3(l*2,4.52,.5))
	# Même centre et même hystérésis pour que les deux niveaux basculent ensemble.
	var pres=ilot.lot(corps,proche.commit(),ilot.F.MAT)
	var distance=ilot.lot(corps,loin.commit(),ilot.F.MAT)
	pres.name="Fournil"
	distance.name="FournilLointain"
	var limites=pres.get_aabb().merge(distance.get_aabb())
	for piece in [pres,distance]:
		piece.custom_aabb=limites
	pres.visibility_range_end=44.
	pres.visibility_range_end_margin=2.
	distance.visibility_range_begin=44.
	distance.visibility_range_begin_margin=2.
	volume(corps,rue,Vector3(-1.61,2.52,.47),Vector3(1.84,.49,.95))
	volume(corps,rue,Vector3(.88,.4,.18),Vector3(2.94,.8,.42))

func toiture(a,b,c,d):
	var avant=repere(a,b).basis.z
	var arriere=repere(c,d).basis.z
	var f=(a+b)*.5+Y*SOMMET+avant*.92
	var g=(d+c)*.5+Y*SOMMET+arriere*.84
	for bord in [[a,d],[b,c]]:
		var p=bord[0]+Y*RIVE+avant*.92
		var q=bord[1]+Y*RIVE+arriere*.84
		if bord[0]==b:
			var tmp=p
			p=q
			q=tmp
			tmp=f
			f=g
			g=tmp
		face(f,g,q,p,COBALT,METAL)
		face(p,q,g,f,NOYER)
		poutre(p,q,.15,NOYER)
		if not fin:continue
		for j in 15:
			var y=j/15.
			var bas=(j+1)/15.
			var debut=f.lerp(p,y)
			var fin_rang=g.lerp(q,y)
			var gauche=f.lerp(p,bas)
			var droite=g.lerp(q,bas)
			for k in 23:
				var bleu=COBALT.lerp(Color("4093ff"),.43+.38*sin(5.5*j+14.2*k))
				var lev=.033+.012*sin(4*k+j)
				for s in 3:
					var u=(k+s/3.)/23.
					var v=(k+(s+1)/3.)/23.
					var h=Y*(lev+(.05 if s>0 else 0.))
					var h2=Y*(lev+(.05 if s<2 else 0.))
					var x=gauche.lerp(droite,u)+h
					var z=gauche.lerp(droite,v)+h2
					var depart=debut.lerp(fin_rang,u)+h*.27
					var suivant=debut.lerp(fin_rang,v)+h2*.27
					bouchon(depart,suivant,z,bleu,METAL)
					bouchon(depart,z,x,bleu,METAL)
					face(x,z,z-h2,x-h,COBALT,METAL)
	for i in 20:
		var u=i/20.
		var v=(i+1)/20.
		rond(f.lerp(g,u)+Y*(.105-.065*sin(PI*u)),f.lerp(g,v)+Y*(.105-.065*sin(PI*v)),.135,BLEU,9)

func facade(l,rue):
	if rue:boutique(l)
	else:rez_canal(l)
	var z=SAILLIE
	bloc(Vector3(0,SOLIVE-.08,.21),Vector3(2*l,.23,.69),NOYER)
	for i in 9:
		var x=(l-.14)*(i-4)/4.
		bloc(Vector3(x,3.25,.31),Vector3(.17,.21,.81),BRUN)
		poutre(Vector3(x,2.92,0),Vector3(x,3.21,.48),.115,NOYER)
	for s in [-1,1]:
		var q=X*s*l
		bloc(q+Y*5.69+Z*.26-X*s*.035,Vector3(.07,4.42,.52),BRUN)
	var x0=-l
	for x in [-l*.58,0,l*.58]:
		var w=.435 if x else .36
		plaque(x0,SOLIVE,x-w-x0,RIVE-SOLIVE,CREME,z)
		plaque(x-w,SOLIVE,2*w,.88,CREME,z)
		plaque(x-w,5.98,2*w,RIVE-5.98,CREME,z)
		fenil(Vector3(x,5.17,z),w,.81,x!=0)
		if x!=0:fleurs(Vector3(x,4.19,z+.16),1.04)
		x0=x+w
	plaque(x0,SOLIVE,l-x0,RIVE-SOLIVE,CREME,z)
	for h in [3.58,6.21,7.83]:
		bloc(Vector3(0,h,z+.04),Vector3(2*l,.19,.16),NOYER)
	for s in [-1,1]:
		for x in [l-.11,.75]:
			bloc(Vector3(s*x,5.69,z+.048),Vector3(.16,4.39,.18),NOYER)
			for h in [3.61,6.21,7.83]:
				rond(Vector3(s*x,h,.66),Vector3(s*x,h,.69),.04,MIEL)
		for j in [0,1]:
			var x=s*(.76 if j else l-.1)
			var b=s*(l-.1 if j else .76)
			poutre(Vector3(x,6.27,.59),Vector3(b,7.77,.59),.139,BRUN)
		poutre(Vector3(s*(l-.13),3.64,.59),Vector3(s*.82,4.18,.59),.132,BRUN)
	fenil(Vector3(0,7.,.72),.42,.51,true)
	bouchon(Vector3(-l,RIVE,z),Vector3(l,RIVE,z),Vector3(0,SOMMET,z),CREME,ENDUIT)
	for s in [-1,1]:
		for k in 6:
			var p=Vector3(s*l,RIVE,z).lerp(Vector3(0,SOMMET,z),k/6.)
			bloc(p+Z*.16,Vector3(.128,.16,.41),BRUN)
			if k in [2,4]:poutre(Vector3(p.x,7.89,.59),p+Z*.07,.117,BRUN)
		poutre(Vector3(s*l,RIVE-.02,.84),Vector3(0,SOMMET,.84),.21,NOYER)
		poutre(Vector3(s*l,RIVE+.06,.935),Vector3(0,SOMMET+.079,.935),.069,MIEL)
	poutre(Vector3(0,7.9,.61),Vector3(0,SOMMET,.61),.155,BRUN)
	anneau(Vector3(0,8.85,.76),Z,.48,.12,CRAIE,20)
	rond(Vector3(0,8.85,.69),Vector3(0,8.85,.75),.46,VITRE,20)
	for axe in [X,Y]:poutre(Vector3(0,8.85,.8)-axe*.45,Vector3(0,8.85,.8)+axe*.45,.055,MIEL)

func pain(p,taille):
	var col=Color("ffab41")
	if not fin:
		rond(p-X*taille*.88,p+X*taille*.88,taille*.44,col,6)
		return
	for k in 8:
		var a=PI*k/8
		var b=PI*(k+1)/8
		var u=p-X*cos(a)*taille
		var v=p-X*cos(b)*taille
		for j in 10:
			var s=(Y*cos(TAU*j/10)+Z*sin(TAU*j/10))*taille*.47
			var t=s.rotated(X,TAU/10)
			var couleur=col.lightened(.17+.16*cos(a*3.))
			bouchon(u+s*sin(a),u+t*sin(a),v+t*sin(b),couleur,METAL)
			bouchon(u+s*sin(a),v+t*sin(b),v+s*sin(b),couleur,METAL)
	for k in [-1,0,1]:
		var q=p+X*k*taille*.39
		poutre(q+Vector3(-.085,.408,.225)*taille,q+Vector3(.085,.096,.454)*taille,taille*.077,CREME)

func boutique(l):
	# Fond de mortier au nu intérieur des blocs, y compris au joint avec N3.
	plaque(-l,0,l-.37,SOLIVE,Color("c4a683"),-.006,2)
	plaque(2.14,0,l-2.14,SOLIVE,Color("c4a683"),-.006,2)
	plaque(-.37,0,2.51,.81,GRES,-.006,2)
	plaque(-l,0,2*l,SOLIVE,NOYER,-.28,2)
	entree(-1.61,.546)
	lanterne(Vector3(-.7,2.52,.05))
	for ab in [[-l,-2.23],[-.99,-.48],[2.25,l]]:
		blocs(ab[0],ab[1],0,3.39,11,GRES)
	blocs(-.48,2.25,0,.81,3,GRES)
	blocs(-2.23,-.99,2.3,3.39,4,GRES)
	var p=Vector3(.885,1.63,0)
	var w=1.255
	var q=p-Z*.2
	lueur(q-X*w-Y*.88,q+X*w-Y*.88,q+X*w,q-X*w)
	for i in 16:
		var a=X*cos(PI*i/16.)+Y*sin(PI*i/16.)
		var b=X*cos(PI*(i+1)/16.)+Y*sin(PI*(i+1)/16.)
		var u=p+a*w
		var v=p+b*w
		halo(q,q+a*w,q+b*w)
		face(v,u,Vector3(u.x,3.39,0),Vector3(v.x,3.39,0),SABLE,PIERRE)
		poutre((u+a*.072)-Z*.046,(v+b*.072)-Z*.046,.164,CRAIE,.37,PIERRE)
		if i%4==0:poutre(q+Z*.089,q+a*w+Z*.089,.048,NOYER)
	for s in [-1,1]:
		pierre(p+X*s*(w+.064)-Y*.42-Z*.04,.17,.87,.36)
		bloc(q+X*s*.62-Y*.4+Z*.08,Vector3(.05,.88,.06),BRUN)
	pierre(p+Y*1.35,.24,.31,.37)
	bloc(p-Y*.82+Z*.09,Vector3(2.94,.152,.59),BRUN)
	bloc(p+Z*.018,Vector3(2.59,.094,.39),BRUN)
	# Miches sur la tablette basse, petits pains de tailles différentes en haut.
	for i in 4:
		pain(p+Vector3((i-1.5)*.57,-.619,.059),.267)
	for i in 6:
		var r=.18+.019*cos(i*5.)
		pain(p+Vector3((i-2.5)*.385,.047+r*.47,.059),r)
	for i in [-1,1]:
		var bord=q+X*i*1.222+Z*.047
		for j in 4:
			var a=bord-X*i*j*.047
			bloc(a-Y*.419,Vector3(.048,.83,.046),Color("f7c776").lightened(.12*(j%2)),I,TOILE)
			poutre(a,a-X*i*(.189+j*.05)+Y*.69,.059,CREME,.051,TOILE)
	for s in [-1,1]:
		bloc(p+Vector3(s*1.16,-.32,.29),Vector3(.09,.71,.12),NOYER)
	bloc(p+Vector3(0,-.17,.29),Vector3(2.35,.08,.103),TECK)
	var console=Vector3(-.44,3.14,.32)
	poutre(console,console+Z*1.09,.076,FER)
	poutre(console+Z*.16-Y*.31,console+Z*.95,.052,FER)
	for s in [-1,1]:
		var a=console+X*s*.22+Z*.991
		poutre(a,a-Y*.41,.029,FER)
	pain(console+Z*.99-Y*.5,.485)
	for j in 3:
		var a=Vector3(1.46+j*.422,0,.48+.17*(j%2))
		var h=.53+.11*(j%2)
		rond(a,a+Y*h,.207,Color("eac99b") if j else TECK,12,TOILE)
		for y in [.11,h-.06]:anneau(a+Y*y,Y,.203,.025,BRUN,12)
		rond(a+Y*h,a+Y*(h+.024),.173,CREME,12)
		if j==0:
			for i in [-1,1]:pain(a+X*i*.12+Y*(h+.082),.116)
			pain(a+Y*(h+.19),.14)
	fleurs(Vector3(-2.369,.13,.45),.4)
	# Fût du pot et treille de capucines sur le montant gauche.
	rond(Vector3(-2.369,0,.45),Vector3(-2.369,.135,.45),.142,BRIQUE)
	for j in (15 if fin else 0):
		var a=Vector3(-2.42+.061*sin(j),.25+j*.112,.32 if j<3 else .155)
		rond(a-Y*.085,a+Y*.097,.022,VERT,6)
		for s in [-1,1]:
			var q2=a+Vector3(s*(.087+.044*sin(j)),.053*cos(j),.083)
			var r=Y*.074
			bouchon(a,q2+r,q2+X*.063*s,VERT.lightened(.13*sin(j)),METAL)
			bouchon(a,q2+X*.063*s,q2+r,VERT,METAL)
			if j%3==0:rond(q2,q2+Z*.059,.044,Color("ff772d"),6)
	for s in [-1,1]:
		var h=1.14+.68*s
		bloc(Vector3(-1.89,h,.147),Vector3(.49,.062,.032),FER)
		for k in 3:rond(Vector3(-2.075+k*.171,h,.165),Vector3(-2.075+k*.171,h,.185),.021,BRONZE,6)

func rez_canal(l):
	plaque(-l,-1.9,2*l,1.53,GRES,0,2)
	blocs(-l,l,-.38,.83,4,GRES)
	var depart=-l
	for x in [-1.76,0.,1.76]:
		plaque(depart,.83,x-.46-depart,SOLIVE-.83,SABLE,0,2)
		fenil(Vector3(x,1.54,0),.46,.71,x!=0.)
		plaque(x-.46,2.25,.92,SOLIVE-2.25,SABLE,0,2)
		depart=x+.46
	plaque(depart,.83,l-depart,SOLIVE-.83,SABLE,0,2)
