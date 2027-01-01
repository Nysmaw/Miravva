extends RefCounted
# Simulation en mètres. L'est est à gauche à la sortie de Port-Écume.
var h
var bois
var roche
var herbe
var matiere
var fermes=[Vector2(-54,101.2),Vector2(-67,111),Vector2(-82,119),Vector2(-72,135),Vector2(-58,142)]
var secteurs=[[],[],[]]
var proche=false
var dialogue
var dit=false
var duree=0.
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const BRUN=Color(.29,.105,.039)
const MIEL=Color(.63,.286,.088)
const FER=Color(.076,.083,.103)
const PAILLE=Color(.96,.72,.306)
const CHAUX=Color(.99,.78,.51)
func _init(route):
	if route.get("terre")!=null:
		for i in fermes.size():fermes[i].x-=65.
	h=route
func r(a,b):return h.r(a,b)
func point(x,s):return h.pos(x,s)
func bloc(p,dimensions,ton):
	h.boite(bois,p,dimensions,ton)
func barre(a,b,largeur,ton,ep=0.):
	var u=(b-a).normalized()
	var v=u.cross(Y if absf(u.y)<.98 else Z).normalized()*largeur*.5
	var w=u.cross(v).normalized()*(ep if ep else largeur)*.5
	for d in [[v,w],[w,-v],[-v,-w],[-w,v]]:
		var o=d[0]
		var l=d[1]
		bois.quad(a+o-l,a+o+l,b+o+l,b+o-l,ton*(.85+.15*o.normalized().y),Vector2(.5,b.distance_to(a)))
	bois.quad(b+v+w,b-v+w,b-v-w,b+v-w,ton)
func obstacle(p,rayon):
	h.obstacles.append(Vector3(p.x,-p.z,rayon+.32))
func vider(distance):
	for paire in [[bois,matiere],[roche,h.mat("calcaire",{"pierre":"roche.jpg"})],[herbe,h.mat("brins",{})]]:
		if paire[0].pts.size():
			paire[0].installer(h,paire[1])
			h.get_child(-1).visibility_range_end=distance
	bois=h.Lot.new()
	roche=h.Lot.new()
	herbe=h.Lot.new()

func sol_sud(xx,raccord):
	# Départ sur la dernière rangée exacte de la v6. Dalles hors du champ non dessinées.
	var piste=h.mat("piste",{"vert":"prairie.webp","ocre":"argile.webp","humus":"litiere.webp"})
	var vue_loin=h.Lot.new()
	var xs=PackedFloat32Array(xx)
	var ys=[raccord]
	var s=raccord
	while s<334.:
		s+=.94 if s<201. else minf(10.,1.+(s-201.)*.19)
		ys.append(s)
	var n=xs.size()
	for i in range(n-1):
		var x=xs[i]
		var k=ceili((xs[i+1]-x)/(1.34 if x<84. and x> -20. else 5.))
		for j in range(1,k):xs.append(lerpf(x,xs[i+1],float(j)/k))
	xs.sort()
	for iz in range(0,ys.size()-1,32):
		for ix in range(0,xs.size()-1,40):
			var g=h.Lot.new()
			var l=mini(41,xs.size()-ix)
			for j in range(iz,mini(iz+33,ys.size())):
				s=ys[j]
				var arbres=h.arbres.filter(func(t):return absf(t.y-s)<t.z*6.)
				for a in range(ix,ix+l):
					var x=xs[a]
					var p=point(x,s)
					if j==0:
						var b=xx.bsearch(x)
						if b>0 and b<xx.size():p.y=lerpf(h.hauteur(xx[b-1],s),h.hauteur(xx[b],s),inverse_lerp(xx[b-1],xx[b],x))
					var ecart=x-h.axe(s)
					var bord=absf(ecart)-1.94
					var d=(s-h.rails(x))*.94
					if x> -8. and x<88. and absf(d)-2.15<bord:
						ecart=d
						bord=absf(d)-2.15
					if x<h.axe(s):bord=minf(bord,absf(s-h.sentier(x))-1.22+maxf(-83.-x,0.))
					bord-=.13*sin(1.43*s+x)+.14*sin(.97*x-.77*s)
					var ombre=0.
					for t in arbres:
						var dist=Vector2(x-t.x-.75*t.z,s-t.y+.65*t.z).length()
						ombre=maxf(ombre,1.-smoothstep(3.15*t.z,5.85*t.z,dist))
					var calcaire=smoothstep(19.,76.,x)*(1.-smoothstep(4.,19.,absf(d)))*(1.-smoothstep(93.,105.,x))
					# Ombres de contact peintes aux pieds des bâtiments, du chariot et des talus.
					for maison_xy in fermes:
						var m=Vector2((x-maison_xy.x-.93)*.78,s-maison_xy.y+.52)
						ombre=maxf(ombre,1.-smoothstep(3.,6.4,m.length()))
					ombre=maxf(ombre,1.-smoothstep(1.,2.67,Vector2((x-29.4)*.68,s-h.rails(29.)+3.45).length()))
					ombre=maxf(ombre,smoothstep(43.,62.,x)*smoothstep(1.7,5.,absf(d))*(1.-smoothstep(6.,10.,absf(d))))
					var i=g.pts.size()
					g.point(p,Vector2(bord,ecart),Color(ombre,1.-smoothstep(10.,15.,x+99.+2.5*sin(s*.09)),calcaire))
					if i>=l and i%l:g.face(i-l-1,i-1,i,i-l)
			g.installer(h,piste)
			h.get_child(-1).set_meta("region",1)
			# Un quadrillage simplifié au-delà du pont, avec les mêmes sommets aux bords.
			var lignes=int(g.pts.size()/l)

			for j in range(0,lignes,4):
				for a in range(0,l,4):
					var id=j*l+a
					vue_loin.point(g.pts[id],g.uv[id],g.couleurs[id])
					var i=vue_loin.pts.size()-1
					var largeur=ceili(l/4.)
					if j and a:vue_loin.face(i-largeur-1,i-1,i,i-largeur)
	vue_loin.installer(h,piste)
	h.get_child(-1).set_meta("region",2)
func roue(p,rayon,moulin):
	var axe=Z
	var n=24 if moulin else 16
	var t=.17 if moulin else .078
	for i in n:
		var a=TAU*i/n
		var b=TAU*(i+1)/n
		var u=X*cos(a)+Y*sin(a)
		var v=X*cos(b)+Y*sin(b)
		for j in ([-1,1] if moulin else [0]):
			var q=p+axe*j*.59
			barre(q+u*rayon,q+v*rayon,t,BRUN)
			if i%2==0:barre(q,q+u*rayon,t*.65,MIEL)
		if moulin:barre(p+u*rayon-axe*.69,p+u*rayon+axe*.69,.28,MIEL,.19)
		else:barre(p+u*(rayon+.045),p+v*(rayon+.045),.048,FER)
	var moyeu=.91 if moulin else .17
	barre(p-axe*moyeu,p+axe*moyeu,t*1.72,BRUN)
func maison(x,s,moulin=false):
	var p=point(x,s)
	var depart=bois.pts.size()
	var a=5.1 if moulin else 4.1
	var b=3.55
	var haut=5.6 if moulin else 3.94
	bloc(p+Y*(haut*.5-.55),Vector3(a*2,haut+1.1,b*2),CHAUX)
	var toit=p+Y*haut
	for k in [-1,1]:
		var mur=toit+X*k*a
		bois.quad(mur+Z*b,mur-Z*b,mur+Y*3.55,mur+Y*3.55,CHAUX)
		for i in [-1,1]:
			barre(mur+Z*i*b,mur+Y*3.55,.25,BRUN)
		for i in [-1,0,1]:
			var q=mur+Z*i*b
			barre(q-Y*(haut+.65),q,.19,BRUN)
		for j in [0.,1.24,haut-.12]:
			barre(mur-Y*j-Z*b,mur-Y*j+Z*b,.18,BRUN)
		for j in [-1,1]:
			var f=mur+Z*j*1.81-Y*(haut-1.69)+X*k*.09
			bloc(f,Vector3(.22,1.63,1.22),FER if j==1 else BRUN)
			bloc(f+X*k*.12,Vector3(.1,.089,1.38),MIEL)
			bloc(f+X*k*.12,Vector3(.1,1.65,.09),MIEL)
		var pied=toit+Z*k*(b+.82)-Y*.14
		var sommet=toit+Y*3.74
		for i in 6:
			var u=float(i)/6.
			var bas=pied.lerp(sommet,u)-Y*.22*sin(PI*u)
			var fin=pied.lerp(sommet,u+.18)-Y*.22*sin(PI*(u+.18))
			var v=X*(a+.74)
			bois.quad(bas-v,bas+v,fin+v,fin-v,PAILLE*r(.78,1.12),Vector2(12.,.9))
			barre(bas-v,bas+v,.21,PAILLE*.68)
		barre(pied-X*(a+.72),pied+X*(a+.72),.46,PAILLE)
		for i in [-1,0,1]:
			var q=toit+X*i*a+Z*k*b
			barre(q-Y*(haut+.55),q,.22,BRUN)
		for i in [-1,1]:bloc(p+X*i*2.15+Z*k*b+Y*1.68,Vector3(1.22,1.57,.22),FER)
		bloc(p+Z*k*b+Y*1.32,Vector3(1.35,2.77,.25),BRUN)
	bloc(toit+Y*2.47-X*2.5-Z*1.55,Vector3(.91,4.1,.94),CHAUX*.68)
	bloc(toit+Y*4.51-X*2.5-Z*1.55,Vector3(1.11,.28,1.18),BRUN)
	var angle=0. if moulin else [.48,1.28,-.35,.86][int(absf(x+65.))%4]
	for j in range(depart,bois.pts.size()):bois.pts[j]=p+(bois.pts[j]-p).rotated(Y,angle)
	if moulin:
		var q=Vector3(x+1.,1.64,-h.eau(x+65.)-3.5)
		roue(q,3.15,true)
		barre(q,q-Z*5.,.53,BRUN)
		for j in [-1,1]:
			var base=q+X*j*2.6+Z*.91
			barre(base-Y*3.6,q+Z*.91,.38,BRUN)
func barriere(x,s,dir,n):
	for j in range(-n,n+1):
		var b=point(x+dir.x*j*1.65,s-dir.z*j*1.65)
		barre(b-Y*.3,b+Y*1.4,.175,BRUN)
		obstacle(b,.23)
		if j==n:continue
		var q=point(b.x+dir.x*1.65,-b.z-dir.z*1.65)
		for i in [.43,1.11]:barre(b+Y*i,q+Y*i,.155,MIEL)
		obstacle(b.lerp(q,.5),.23)
		if abs(j)<=1:barre(b+Y*.37,q+Y*1.2,.106,BRUN)
func panneau():
	var p=point(-4.42,h.FOURCHE+3.46)
	barre(p-Y*.22,p+Y*3.48,.24,BRUN)
	obstacle(p,.19)
	for k in [1,-1]:
		var q=p+Z*.16+Y*(2.84 if k==1 else 2.1)
		var a=1.48 if k==1 else 1.16
		bloc(q,Vector3(a*2.,.65,.18),BRUN)
		var m=q+Z*.09+X*a*k
		if k==1:
			bois.quad(m-Y*.325,m+X*.42,m+Y*.325,m+Y*.325,BRUN)
		else:
			var fleche=q+Z*.114-X*.89
			barre(fleche-Y*.18,fleche+Y*.18,.047,CHAUX)
			for cote in [-1,1]:barre(fleche+Y*.18,fleche+X*.13*cote+Y*.026,.042,CHAUX)
		for j in [-1,1]:barre(m+Y*j*.313-X*2.*a*k,m+Y*j*.313,.038,MIEL)
	bloc(p+Y*3.48,Vector3(.34,.14,.34),MIEL)
func voie():
	for i in 106:
		var x=-5.+i*.765
		var p=point(x,h.rails(x))-Y*.027
		var cote=(point(x+.18,h.rails(x+.18))-p).normalized().cross(Y)
		barre(p-cote*.91,p+cote*.91,.204,Color(.53,.285,.136)*r(.74,1.),.092)
		for k in [-1,1]:
			var q=point(x+.765,h.rails(x+.765))-Y*.027
			var v=(point(x+.945,h.rails(x+.945))-q).normalized().cross(Y)
			barre(p+Y*.082+cote*.61*k,q+Y*.082+v*.61*k,.083,FER,.097)
			barre(p+Y*.122+cote*.61*k,q+Y*.122+v*.61*k,.045,Color(.39,.36,.33),.078)
func pierre(p,rayon,haut,ton,solide=true):
	var a=r(-.14,.14)
	var pts=[]
	for i in 8:
		var angle=TAU*i/8.+a
		pts.append(Vector3(clampf(cos(angle)*1.3,-1.,1.),0,clampf(sin(angle)*1.3,-1.,1.))*rayon*r(.71,.91))
	for i in 8:
		var u=pts[i]
		var v=pts[(i+1)%8]
		var m=p+u*.78+Y*haut*(1.+.105*sin(i*2.35+p.x))
		var n=p+v*.78+Y*haut*(1.+.105*sin(((i+1)%8)*2.35+p.x))
		roche.quad(p+u-Y*haut*.34,p+v-Y*haut*.34,n,m,ton*(.72+.29*u.normalized().dot(Vector3(-.72,0,.7))))
		roche.quad(m,n,p+Y*haut,p+Y*haut,ton)
	if solide:obstacle(p,rayon*1.17)
func chariot(x=29.):
	var p=point(x,h.rails(x)-3.45)+Y*.05
	for j in [-1,1]:
		var q=p+X*j*1.04
		obstacle(q,.97)
		barre(q-Y*.13-Z*.75,q+Y*1.71-Z*.75,.13,BRUN)
		barre(q-Y*.13+Z*.75,q+Y*1.71+Z*.75,.13,BRUN)
		for k in 4:
			bloc(q+Y*(.84+k*.233),Vector3(.135,.21,1.66),MIEL*(.82+.1*k))
			bloc(p+Z*j*.75+Y*(.84+k*.233),Vector3(2.08,.208,.114),MIEL*(.89+.05*k))
		for k in [-1,1]:
			roue(p+X*j*.86+Z*k*.93+Y*.535,.555,false)
	bloc(p+Y*.68,Vector3(2.37,.19,1.7),BRUN)
	for k in [-1,1]:barre(p-X+Z*k*.51+Y*.66,p-X*3.5+Z*k*.51,.13,BRUN)
	for j in 9:
		pierre(p+X*(j%3-1)*.62+Z*r(-.34,.34)+Y*(1.37+.21*floor(j/3.)),r(.31,.52),r(.39,.71),CHAUX,false)
	for i in 6:obstacle(p+X*(.5*i-3.5),.68)
	for k in [-1,1]:obstacle(p+Z*k*.88,.39)
func chantier():
	for k in [-1,1]:
		for i in 21:
			var x=44.+i*2.35
			var cote=r(5.8,7.6) if i<10 else r(10.,14.)
			if i==9 or i==10:cote=5.28
			var s=h.rails(x)+k*cote
			var q=point(x,s)
			for j in range(1+mini(3,i/4)):
				var a=q+Y*2.19*j+Z*k*(-j*1.55)
				pierre(a,2.57,r(2.41,3.12),Color(.97,.883,.73)*r(.85,1.1),j==0)
	for i in 16:
		var s=h.rails(93.)+i*2.54-19.
		for j in range(3+int(i<5 or i>11)):
			var x=90.+j*2.7-r(0.,1.4)-.025*pow(s-183.,2.)
			var p=point(x,s)
			pierre(p+Y*2.65*j,2.88,r(2.9,3.4),Color(.97,.91,.81)*r(.83,1.12),false)
	for i in 10:
		var x=r(74.,84.)
		var p=point(x,h.rails(x)+r(3.,7.)*(1 if i%2 else -1))
		pierre(p,r(.71,1.69),r(.86,2.),CHAUX,false)
	# Potence du chantier à l'arrêt, visible à travers la passe.
	var base=point(81.,179.)
	barre(base-Y*.53,base+Y*7.,.39,BRUN)
	barre(base+Y*6.66-Z*6.,base+Y*6.66+Z,.34,MIEL)
	barre(base+Y*2.1,base+Y*6.56-Z*4.,.27,BRUN)
	for k in [-1,1]:barre(base+Y*2.1,base+X*k*1.75-Y*.3,.28,BRUN)
	for k in [-1,1]:barre(base+Y*6.64-Z*(5.+k*.15),base+Y*3.26-Z*(5.+k*.15),.049,FER)
	bloc(base+Y*3.28-Z*5.,Vector3(.32,.44,.49),FER)
	for i in 26:
		var x=r(16.,61.)
		var s=h.rails(x)+r(3.9,9.)*(1 if i%2 else -1)
		var rad=r(.34,1.03)
		pierre(point(x,s),rad,minf(r(.34,1.2),rad*1.12),Color(.96,.87,.72))
	for i in 170:
		var x=r(1.,72.)
		var p=point(x,h.rails(x)+r(-2.21,2.21))
		pierre(p,r(.031,.102),r(.02,.07),CHAUX,false)
func bosquets():
	# Les lots de chênes restent indépendants, pour réutiliser l'effacement caméra.
	for i in 128:
		var x=r(6.,60.) if i<75 else r(-39.,50.)
		var s=r(112.,163.) if i<75 else r(164.,211.)
		if absf(x-h.axe(s))<5. or absf(s-h.rails(x))<5.6 or (x>30. and absf(s-h.rails(x))<17.):continue
		if x<0 and s<164.:continue
		if h.get("terre")!=null and not h.terre.arbre(x,s):continue
		if absf(s-h.FOURCHE)<6. and x<9.:continue
		var ok=true
		for a in h.arbres:
			if Vector2(a.x-x,a.y-s).length()<4.25:ok=false
		if not ok:continue
		var t=r(.77,1.32)
		var p=point(x,s)
		h.arbres.append(Vector3(x,s,t))
		h.branches=h.Lot.new()
		h.couronne=h.Lot.new()
		h.nature.chene(p,t,false,i%4)
		obstacle(p,t*1.24)
		for a in [[h.branches,h.bois],[h.couronne,h.feuilles]]:
			a[0].installer(h,a[1])
			var n=h.get_child(-1)
			n.set_meta("arbre",Vector4(p.x,p.y,p.z,t))
			n.visibility_range_end=57.
	for i in 23:
		var x=r(11.,45.)
		var s=h.rails(x)+r(3.3,7.9)*(-1 if i%2 else 1)
		if absf(x-28.)<4.:continue
		var p=point(x,s)
		var t=r(.18,.42)
		var m=p+Y*r(.26,.64)
		h.branches=h.Lot.new()
		h.rameau([p-Y*.18,m],[t*1.37,t],8)
		for j in 8:
			var u=h.radial(TAU*j/8)
			var v=h.radial(TAU*(j+1)/8)
			bois.quad(m,m+u*t,m+v*t,m,PAILLE)
			barre(p+u*t*2.-Y*.09,m-Y*.12,.13,BRUN)
		for a in range(0,h.branches.pts.size()):
			bois.point(h.branches.pts[a],h.branches.uv[a],BRUN)
		var offset=bois.pts.size()-h.branches.pts.size()
		for a in h.branches.indices:bois.indices.append(offset+a)
		obstacle(p,t*1.48)
func construire():
	var graine=h.nature.hasard.state
	bois=h.Lot.new()
	roche=h.Lot.new()
	herbe=h.Lot.new()
	matiere=h.mat("patine",{"grain":"peint_bois.jpg","pierre":"roche.jpg"})
	maison(-119.,h.eau(-54.)+10.2,true)
	for q in fermes.slice(1):maison(q.x,q.y)
	for i in [-1,1]:barriere(-130.,127.+i*9.,X,5)
	vider(115.)
	panneau()
	vider(69.)
	bosquets()
	vider(57.)
	voie()
	chariot()
	chariot(68.)
	vider(86.)
	chantier()
	vider(95.)
	prairie()
	for i in 7:
		var lot=h.Lot.new()
		h.nature.chemin(lot,100.+i*10.,110.+i*10.)
		lot.installer(h,h.mat("brins",{}))
		if lot.pts.size():h.get_child(-1).visibility_range_end=23.
	for j in 4:
		for i in 218:
			var x=j*12.+r(-6.,6.)
			var s=h.rails(x)+r(1.69,5.)*(1 if i%2 else -1)
			if absf(x-h.axe(s))>1.82:h.nature.touffe(herbe,point(x,s),r(.13,.41),.53,5)
		vider(22.)
	h.nature.hasard.state=graine
func interface(ui):
	for k in [1,-1]:
		var l=Label3D.new()
		l.text="La carrière" if k==1 else "Le fort"
		l.font_size=72
		l.pixel_size=.0061
		l.outline_size=4
		l.modulate=Color(1.,.925,.71)
		l.position=point(-4.42,h.FOURCHE+3.46)+Y*(2.84 if k==1 else 2.1)+Z*.269
		if k<0:l.position.x+=.12
		l.visibility_range_end=28.
		h.add_child(l)
	dialogue=Label.new()
	dialogue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	dialogue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_color_override("font_color",Color("fff0cb"))
	dialogue.add_theme_constant_override("outline_size",7)
	dialogue.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(dialogue)
	dialogue.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	dialogue.hide()
	h.get_viewport().size_changed.connect(disposer)
	disposer()

func disposer():
	var ecran=h.get_viewport().get_visible_rect().size
	var largeur=ecran.x*.94
	var px=clampi(int(minf(ecran.x/22.,ecran.y/23.)),13,36)
	dialogue.add_theme_font_size_override("font_size",px)
	dialogue.size=Vector2(largeur,0)
	dialogue.position=Vector2((ecran.x-largeur)*.5,ecran.y-dialogue.size.y-ecran.y*.035)

func detail(p):
	if proche!=(-p.z>64.):
		proche=not proche
		for n in secteurs[1]:n.visible=proche
		for n in secteurs[2]:n.visible=not proche
func actualiser(p,dt):
	if not dit and -p.z>=103.:
		dit=true
		duree=8.6
	if duree>0.:
		duree=maxf(0.,duree-dt)
		var phrase="Binôme  ·  Le hameau sud ! Ils savent peut-être quelque chose, là-bas ?" if duree>4.5 else "Héros  ·  Notre mission, c'est la carrière. Pas le temps de faire un détour."
		if phrase!=dialogue.text:
			dialogue.text=phrase
			disposer()
		dialogue.visible=duree>0.
func prairie():
	var pres=h.Lot.new()
	var arbustes=h.Lot.new()
	for i in 46:
		var s=r(103.,164.)
		var x=h.axe(s)+r(2.6,14.)*(-1 if i%2 else 1)
		if absf(s-h.sentier(x))<2.6 or absf(s-h.rails(x))<3.:continue
		var type=i%5
		for j in 17:
			var p=point(x+r(-1.,1.),s+r(-1.6,1.6))-Y*.03
			var taille=r(.24,.56)
			for k in 2:
				var u=h.radial(k*PI/2.+.47)*taille*.5
				var debut=pres.pts.size()
				pres.quad(p-u,p+u,p+u+Y*taille,p-u+Y*taille,Color.WHITE)
				for n in range(debut,debut+4):
					var bandes=[.0,.22,.393,.595,.79,1.]
					pres.uv[n].x=lerpf(bandes[type],bandes[type+1],pres.uv[n].x)
					pres.uv[n].y=lerpf(.08,.81,pres.uv[n].y)
	for t in h.arbres:
		if t.y<105. or t.x>37. or t.y>195.:continue
		for j in 6:
			var x=t.x+r(-2.6,2.6)
			var s=t.y+r(-2.6,2.6)
			if absf(s-h.rails(x))<3. or absf(x-h.axe(s))<3.:continue
			for i in 3:h.touffe(arbustes,point(x,s)-Y*.33,r(2.,3.2),r(1.,1.97),i*1.1,Color(.7,.82,.59))
	pres.installer(h,h.fleurs)
	h.get_child(-1).visibility_range_end=57.
	arbustes.installer(h,h.feuilles)
	h.get_child(-1).visibility_range_end=77.
