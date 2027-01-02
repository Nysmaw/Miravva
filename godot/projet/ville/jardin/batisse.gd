extends "res://ville/jardin/pieces.gd"
# N° du plan, jamais l'indice de la liste. Une travée travaille en mètres
# dans son plan vertical, +Z vers l'extérieur. Les pans suivent les arêtes réelles.
const Plan=preload("res://ville/jardin/plan.gd")
const F=preload("res://ville/jardin/facades.gd")
const Vie=preload("res://ville/vie/formes.gd")
const PALETTE=[1,4,3,2,5,0,1,6,0,5,3,4,5,3,2,0]
const PENTES=[2.19,2.66,1.67,2.59,2.23,2.48,2.17,2.35,2.22,2.34,2.57,2.04,2.27,2.19,2.32,1.36]
var n:int
var h:float
var teinte:Color
var peint:Color
var chaume:Color
var ilot
var corps
var t:Transform3D
var jets=0
var lumieres=false
var rive=false
var principale=false
var largeur:float
var z:float
var plancher:float

func regler(parent,maison,num):
	ilot=parent
	corps=maison
	n=num
	h=Plan.HAUTEURS[n-1]
	teinte=Color(F.MURS[PALETTE[n-1]])
	peint=Color(F.VOLETS[(n*3+1)%7])
	chaume=COBALT.lerp(BLEU,(n%5)*.136)

func monter(parent,maison,pol,num):
	regler(parent,maison,num)
	var vitres=SurfaceTool.new()
	var centre=Vector3.ZERO
	for p in pol:centre+=ilot.v(p)/pol.size()
	var pointe=centre+Y*(h+PENTES[n-1])
	var niveaux=[]
	for detail in [true,false]:
		var lot=SurfaceTool.new()
		var toit=get_script().new(detail)
		toit.regler(ilot,corps,n)
		for k in pol.size():
			if n==16 and k==0:continue # Raccord de l'étage du pont conservé.
			var a=ilot.v(pol[k])
			var b=ilot.v(pol[(k+1)%pol.size()])
			var joint=ilot.voisin(n-1,Plan.MAISONS[n-1][k],Plan.MAISONS[n-1][(k+1)%pol.size()])
			var porte=k==Plan.PORTES[n-1]
			var rue=porte or (n==15 and k==0) or (n==16 and k==2)
			var pignons=0
			if rue and n in [4,6,7,9,11,13,15]:pignons=3 if n==6 else 1
			if n==9 and k==0:pignons=1
			if n==8 and k==0:pignons=1
			toit.pan(a,b,pointe,pignons,joint<0)
			if joint>=0:
				var bas=Plan.HAUTEURS[joint]
				if bas<h:
					toit.face(a+Y*bas,b+Y*bas,b+Y*h,a+Y*h,teinte,ENDUIT)
					if h-bas>1.3:toit.poutre(a+Y*(bas+.12),b+Y*(h-.12),.13,BRUN)
				continue
			var trav=get_script().new(detail)
			trav.regler(ilot,corps,n)
			var tr=repere(a,b)
			trav.travee(tr,a.distance_to(b),k,rue)
			lot.append_from(trav.finir(),0,tr)
			if detail and trav.lumieres:
				vitres.append_from(trav.verre.finir(),0,tr)
				lumieres=true
		toit.sorties(pointe)
		lot.append_from(toit.finir(),0,Transform3D.IDENTITY)
		var piece=ilot.lot(corps,lot.commit(),F.MAT)
		piece.name="Detail" if detail else "Silhouette"
		piece.set_meta("tuiles",toit.jets)
		niveaux.append(piece)
	# Même volume et même hystérésis, y compris devant un angle de façade.
	var boite=niveaux[0].get_aabb().merge(niveaux[1].get_aabb())
	for piece in niveaux:piece.custom_aabb=boite
	niveaux[0].visibility_range_end=34.
	niveaux[0].visibility_range_end_margin=2.
	niveaux[1].visibility_range_begin=34.
	niveaux[1].visibility_range_begin_margin=2.
	if lumieres:ilot.ajouter_verre(n,vitres.commit())

func sorties(p):
	if n in [1,5,8,11,15,16]:return
	var pied=p+Vector3(.65 if n%2 else -.65,-2.05,.41)
	var haut=pied+Y*(2.08+.22*sin(n))
	var c=BRIQUE if n%2 else GRES
	bloc((pied+haut)*.5,Vector3(.52,haut.y-pied.y,.47),c,I,PIERRE)
	for k in [0,.28]:pierre(haut-Y*k,.64,.105,.6)
	rond(haut,haut+Y*.19,.152,BRIQUE,8)
	if fin and n in [3,7,12]:
		ilot.get_node("../Vie").poser(Vie.new().fumee(),haut+Y*.18,5,46.).add_to_group("interieur")
	if fin and n in [6,10]:
		ilot.get_node("../Vie").poser(Vie.new().mouette(false),p+Y*.1,4,38.,n).add_to_group("interieur")

# Un pan est un éventail de triangles. La hauteur du bord extérieur
# dessine soit une croupe soit une suite de pignons indépendants.
func pan(a,b,sommet,nb,libre):
	var r=repere(a,b)
	var u=r.basis.x
	var v=r.basis.z
	var l=a.distance_to(b)
	var bord=.83 if libre and l>2.65 else .09
	var points=[]
	var m=maxi(1,nb)
	for i in m:
		var g=a.lerp(b,i/float(m))+Y*h
		var d=a.lerp(b,(i+1.)/m)+Y*h
		points.append(g)
		if nb:
			var pic=(g+d)*.5+Y*(PENTES[n-1]*(.96 if nb==1 or i==1 else .73))
			points.append(pic)
			var recul=v*.47
			bouchon(g+recul,d+recul,pic+recul,GRES if n==9 else teinte,PIERRE if n==9 else ENDUIT)
			poutre(g+recul,d+recul,.145,NOYER)
			poutre((g+d)*.5+recul,pic+recul,.117,BRUN)
			var o=(g+d)*.5+Y*(pic.y-h)*.36+v*.58
			var rayon=minf(.42,l/m*.128)
			rond(o,o+v*.08,rayon,VITRE,14)
			anneau(o+v*.09,v,rayon,.083,CRAIE,14)
			for e in [u,Y]:poutre(o+v*.12-e*rayon,o+v*.12+e*rayon,.048,MIEL)
			for q in [g,d]:
				bouchon(q,q+recul,pic+recul,TECK,BOIS)
				bouchon(q,pic+recul,q+recul,TECK,BOIS)
			# Continuité du pignon sur le retrait latéral de l'étage.
			face(g,d,d+recul,g+recul,NOYER)
	points.append(b+Y*h)
	for j in points.size()-1:
		var g=points[j]
		var d=points[j+1]
		var f=g+v*bord
		var e=d+v*bord
		bouchon(g,d,sommet,chaume,METAL)
		if libre:
			face(f,e,d,g,chaume,METAL)
			face(g,d,e,f,NOYER)
			poutre(f,e,.155,NOYER)
			poutre(f+Y*.084,e+Y*.084,.081,BLEU,0.,METAL)
			var count=maxi(1,int(g.distance_to(d)/.58))
			for k in count:
				var q=g.lerp(d,(k+.5)/count)-Y*.09
				poutre(q,q+v*bord,.11,BRUN)
		if fin:
			if libre:rang(f,e,g,d,0)
			var rows=maxi(3,roundi(((g+d)*.5).distance_to(sommet)/.37))
			for k in rows:
				var t0=k/float(rows)
				var t1=(k+1.)/rows
				rang(g.lerp(sommet,t0),d.lerp(sommet,t0),g.lerp(sommet,t1),d.lerp(sommet,t1),k+1)
		if j or not libre:poutre(g+Y*.055,sommet+Y*.07,.117,chaume)
	poutre(a+Y*(h+.066),sommet+Y*.065,.123,chaume)

func rang(a,b,c,d,k):
	var compte=maxi(1,roundi(a.distance_to(b)/.355))
	for i in compte:
		var bleu=chaume.lerp(Color("4383cf"),.34+.31*sin(i*7.7+k*3.4+n))
		var x=i/float(compte)
		var y=(i+1.)/compte
		var p=a.lerp(b,x)
		var q=a.lerp(b,y)
		var g=c.lerp(d,x)
		var f=c.lerp(d,y)
		var haut=(p+q)*.5+Y*(.069+.013*cos(k*8+i))
		# Sur les rangs hauts, le bombé se termine à plat sous le rang suivant.
		if k>=4:
			bouchon(p,haut,g,bleu,METAL)
			bouchon(g,haut,f,bleu,METAL)
			bouchon(haut,q,f,bleu,METAL)
			bouchon(p,q,haut,COBALT,METAL)
			jets+=4
			continue
		var fond=(g+f)*.5+Y*.021
		bouchon(p,haut,fond,bleu,METAL)
		bouchon(p,fond,g,bleu,METAL)
		bouchon(haut,q,f,bleu,METAL)
		bouchon(haut,f,fond,bleu,METAL)
		bouchon(p,q,haut,COBALT,METAL)
		jets+=5

func travee(tr,l,k,rue):
	t=tr
	principale=rue
	rive=k in Plan.CANAL[n]
	largeur=l
	var pont=n>=15
	var base=4.65 if pont else 0.
	plancher=base if pont else (2.79 if n==3 else 3.14)
	z=(.42+.057*(n%4)) if l>2.65 else .16
	if n==8 and rue:z=.10 # Dégagement au-dessus de la volée.
	var w=l*.5
	if rive and not pont:plaque(-w,-1.92,l,1.93,GRES,0,PIERRE)
	if not pont:bout(w)
	# Le plancher, ses retours et les extrémités de poutres ferment la saillie.
	bloc(Vector3(0,plancher,z*.5),Vector3(l,.186,z+.18),NOYER)
	for s in [-1,1]:
		bloc(Vector3((w-.042)*s,(plancher+h)*.5,z*.5),Vector3(.084,h-plancher,z+.02),BRUN)
	var nb=maxi(2,roundi(l/.62))
	for i in nb:
		var x=(i+.5)*l/nb-w
		if n==8 and rue and x<1.46:continue
		bloc(Vector3(x,plancher-.144,z*.5),Vector3(.142,.147,z+.29),BRUN)
		poutre(Vector3(x,plancher-.51,.035),Vector3(x,plancher-.17,z-.036),.105,NOYER)
		if pont:pierre(Vector3(x,plancher-.21,z*.5),.211,.155,z+.075)
	if fin:volume(corps,t,Vector3(0,(h+plancher-.18)*.5,z*.5),Vector3(l,h-plancher+.18,z))
	var deux=h-plancher>4.5
	if deux:
		var milieu=plancher+(h-plancher)*.509
		etage(w,plancher,milieu,z,0)
		var plus=.224 if n==4 and rue else 0.
		etage(w,milieu,h,z+plus,1)
		if plus:
			bloc(Vector3(0,milieu,z+.11),Vector3(l,.23,.44),NOYER)
			for s in [-1,1]:bloc(Vector3(s*(w-.051),(h+milieu)*.5,z+.11),Vector3(.102,h-milieu,.23),BRUN)
	else:etage(w,plancher,h,z,0)
	if rue:caractere(w)
	elif rive and l>=4.5:
		if n in [1,3,7,10]:
			if fin:
				var a=t*Vector3(-w+.3,plancher+.92,z+.39)
				var b=t*Vector3(w-.3,plancher+.92,z+.39)
				ilot.get_node("../Vie").poser(Vie.new().lessive(a,b,n%4),Vector3.ZERO,2,33.)
			for s in [-1,1]:poutre(Vector3((w-.3)*s,plancher+.92,z),Vector3((w-.3)*s,plancher+.92,z+.44),.045,FER)
		elif n in [4,6,9,12,14]:galerie(-.23,plancher+.26,l*.56,false)
		if n in [5,8,13]:
			for i in 4:pierre(Vector3(.17,-.13-i*.23,.17+i*.32),1.41,.28,.34)
	if not rue and l>3 and n<15:
		for s in [-1,1]:anneau(Vector3(w*.66*s,.41,.13),Z,.105,.032,FER,10)

func etage(w,bas,haut,saillie,numero):
	var l=2*w
	var ech=haut-bas
	var count=clampi(int((l+.24)/1.94),1,4) if l>1.55 else 0
	if principale and n in [6,11]:count=3 if n==6 else 1
	var pas=l/maxi(count,1)
	var y=bas+ech*.512
	var r=minf(.48,.214*pas)
	var dy=minf(.76,ech*.257)
	var x0=-w
	var structure=n in [1,4,7,10,15,16]
	for i in count:
		var x=-w+(i+.5)*pas
		if principale and ((n==5 and i==count-1) or n==11 or (n==8 and i==1)):continue
		plaque(x0,bas,x-r-x0,ech,teinte,saillie)
		plaque(x-r,bas,2*r,y-dy-bas,teinte,saillie)
		plaque(x-r,y+dy,2*r,haut-y-dy,teinte,saillie)
		var chaud=(i+n+numero)%3!=0 and pas>1.92
		fenil(Vector3(x,y,saillie),r,dy,chaud,peint)
		lumieres=lumieres or chaud
		x0=x+r
		if numero==0 and (n+i)%2==1 and not (principale and n in [1,6,7,8,10,14]):
			floraison(Vector3(x,y-dy-.195,saillie+.2),minf(1.13,pas*.58))
		if fin and not chaud and i==0 and principale:rideau(Vector3(x,y,saillie-.147),r,dy)
	plaque(x0,bas,w-x0,ech,teinte,saillie)
	bloc(Vector3(0,haut-.075,saillie+.014),Vector3(l,.166,.155),NOYER)
	for i in maxi(count,1)+1:
		var x=clampf(i*pas-w,-w+.082,w-.082)
		if structure or i==0 or i==count:
			bloc(Vector3(x,(bas+haut)*.5,saillie+.026),Vector3(.132,ech,.136),NOYER)
			if fin:
				for yy in [bas+.092,haut-.126]:rond(Vector3(x,yy,saillie+.087),Vector3(x,yy,saillie+.107),.031,MIEL,6)
		if i<count and structure:
			for s in [-1,1]:
				var c=Vector3((i+.5)*pas-w,bas+.085,saillie+.052)
				poutre(c-X*s*(pas*.5-.14),c+X*s*(pas*.5-.14)+Y*minf(.6,y-dy-bas-.23),.095,BRUN)
			if ech>3.1:
				var a=Vector3((i+.5)*pas-w,haut-.14,saillie+.04)
				for s in [-1,1]:poutre(a+X*s*(pas*.5-.13),a+X*s*(pas*.25)-Y*.47,.11,BRUN)

func bout(w):
	var l=w*2
	var porte_x=0.
	if principale:
		porte_x=clampf([-.87,0,.32,-.64,-.71,0,0,2.39,1.01,1.19,0,-1.99,.48,-2.36][n-1],-w+.88,w-.88)
		if fin:ilot.seuils.append(t*Vector3(porte_x,0,1.12))
	var large=.98 if n==7 else (.694 if n==6 else .525)
	var baies=[]
	if principale:
		baies.append([porte_x,large,true])
		for s in [-1,1]:
			var dispo=w-porte_x*s-large
			if dispo>1.65 and n!=8:
				for j in (2 if dispo>3.65 else 1):
					baies.append([porte_x+s*(large+dispo*((j+.5)/2. if dispo>3.65 else .52)),.425,false])
	elif l>1.7:
		var nb=maxi(1,int(l/2.1))
		for k in nb:baies.append([(k+.5)*l/nb-w,.424,false])
	baies.sort_custom(func(a,b):return a[0]<b[0])
	var debut=-w
	for baie in baies:
		var x=baie[0]
		if principale and n==9 and x < -w+2.7 and not baie[2]:continue
		var r=baie[1]
		maconnerie(debut,x-r)
		if principale and n==13 and x<0.:
			oeil_de_boeuf(x,r)
			banc(x)
		elif baie[2]:
			if n==7:atelier(x)
			else:huis(x,r)
			plaque(x-r,2.22,2*r,plancher-2.22,SABLE,0,PIERRE)
		else:
			var chaud=(roundi(x*3)+n)%2==0 or n==12
			if absf(x)+.94>w or (principale and absf(x-porte_x)<1.76):chaud=false
			plaque(x-r,0,r*2,.918,GRES,0,PIERRE)
			plaque(x-r,2.202,r*2,plancher-2.202,SABLE,0,PIERRE)
			fenil(Vector3(x,1.56,0),r,.642,chaud,peint)
			lumieres=lumieres or chaud
			if principale and n==12:
				rouleaux(x)
				arc(Vector3(x,2.182,.13),.485)
			elif principale and n==14 and fin and x>1.:
				pierre(Vector3(x,.84,.19),1.08,.109,.53)
				ilot.get_node("../Vie").poser(Vie.new().chat(),t*Vector3(x,.9,.266),1,22.,t.basis.get_euler().y).add_to_group("interieur")
			elif n%3==0:floraison(Vector3(x,.78,.197),1.)
		debut=x+r
	maconnerie(debut,w)
	if l>1.35:
		for s in [-1,1]:
			for k in (8 if fin else 3):
				var taille=.207+.085*(k%2)
				var dh=(plancher-.14)/(8 if fin else 3)
				pierre(Vector3(s*(w-taille*.5-.012),dh*(k+.5),.053),taille,dh-.014,.092,CRAIE if k%2 else GRES)
	if principale:
		var sens=1 if porte_x<=0 else -1
		var p=X*sens*(w-.476)+Z*.406
		if n==8:p=Vector3(w-.54,0,.49)
		if n!=13:metier(p)
		if n==8:lanterne(Vector3(1.59,2.38,.11))
		else:lanterne(Vector3(porte_x+sens*(large+.194),2.52,.11))
		lumieres=true

func maconnerie(a,b):
	if b<=a:return
	plaque(a,0,b-a,plancher,GRES,0,PIERRE)
	if fin:blocs(a,b,0,.76,3,GRES)

func huis(x,r):
	var p=X*x
	var couleur=CHENE.lerp(peint,.14*n if n<5 else .28)
	pierre(p+Vector3(0,.067,.145),r*2+.36,.134,.44)
	bloc(p+Y*1.14,Vector3(2*r,2.25,.065),NOYER)
	for i in (8 if fin else 3):
		var pas=2*r/(8 if fin else 3)
		bloc(p+Vector3(-r+(i+.5)*pas,1.165,.065),Vector3(pas-.008,2.09,.076),couleur.lightened(.053*(i%2)))
	for s in [-1,1]:
		pierre(p+X*s*(r+.084)+Y*1.127,.174,2.26,.27)
		var q=p+Y*(1.15+s*.74)+Z*.133
		bloc(q,Vector3(1.93*r,.079,.045),FER)
		if fin:
			for dx in [-.76,.76]:rond(q+X*dx*r,q+X*dx*r+Z*.048,.026,BRONZE,6)
	anneau(p+Vector3(r*.61,1.09,.17),Z,.085,.025,BRONZE,10)
	if n in [4,6,9,12,13]:arc(p+Y*2.206+Z*.06,r)
	else:pierre(p+Y*2.28,2*r+.43,.168,.34)
	if n in [5,10,14]:store(p+Y*2.804,1.86,peint)

func arc(p,r):
	for i in 12:
		var a=Vector3(cos(PI*i/12.),sin(PI*i/12.),0)
		var b=Vector3(cos(PI*(i+1)/12.),sin(PI*(i+1)/12.),0)
		bouchon(p,p+a*r,p+b*r,VITRE,METAL)
		poutre(p+a*(r+.066),p+b*(r+.066),.143,CRAIE,.178,PIERRE)
		if i%3==0:poutre(p+Z*.025,p+a*r+Z*.025,.046,MIEL)

func floraison(p,l):
	if fin:
		for k in 6:
			var q=p+X*(k-2.5)*l*.146+Y*.194
			rond(q-Y*.13,q+Y*.1,.105,VERT.lightened(.058*(k%3)),5)
			rond(q+Z*.068,q+Z*.16,.071,Color("fa5671") if (k+n)%2 else Color("ffc355"),6)
	bloc(p,Vector3(l,.167,.29),BRIQUE)
	bloc(p+Y*.06,Vector3(l+.053,.061,.335),TUILE_ROUGE.lightened(.19))

func rideau(p,r,dy):
	var tissu=Vie.new()
	for s in [-1,1]:
		for j in 3:
			for k in [0,2,1,0,3,2]:
				var a=j+int(k==1 or k==2)
				var bas=float(k>=2)
				tissu.poids=Vector2(.16*bas,0)
				tissu.sommet(p+Vector3(s*(r-.05-a*.057),dy*(1.-2.*bas),.013*(a%2)),Color("ffdaa2"),Z)
	var vie=ilot.get_node("../Vie")
	vie.poser(tissu.finir(),t.origin,2,18.,t.basis.get_euler().y)

func caractere(w):
	match n:
		1:galerie(0,plancher+.11,2*w-.53,false)
		3:
			lucarne(.42,w)
			liane(Vector3(-.72,0,.24),2.68,true)
			appentis(Vector3(.05,2.77,.01),w*2-.36,1.05)
		4:
			galerie(-.5,plancher+.12,2.48,false)
			appentis(Vector3(-.66,2.91,0),1.87,.91)
		5:tour_ronde(w-1.11)
		6:galerie(0,plancher+.14,4.52,true)
		7:
			var q=Vector3(0,h-.23,z)
			poutre(q,q+Z*1.52,.184,NOYER)
			poutre(q-Y*.8,q+Z*1.04,.136,BRUN)
			anneau(q+Z*1.33-Y*.26,X,.206,.063,FER,12)
			rond(q+Z*1.13-Y*.21,q+Z*1.13-Y*1.84,.022,CABLE)
			anneau(q+Z*1.13-Y*1.94,Z,.103,.025,FER)
		8:escalier(w)
		9:
			liane(Vector3(-w+.54,0,.16),5.24,false)
			appentis(Vector3(-w+1.35,2.74,.01),2.43,.97)
			bloc(Vector3(-w+1.35,1.108,.38),Vector3(2.28,2.216,.82),GRES,I,PIERRE)
			fenetre(Vector3(-w+1.35,1.14,.795),I,.39,false,peint)
			if fin:volume(corps,t,Vector3(-w+1.35,1.1,.38),Vector3(2.28,2.21,.82))
		10:
			galerie(-.4,plancher+.15,3.98,false)
			for s in [-1,1]:floraison(Vector3(-.4+s*1.19,plancher+.96,z+.95),1.14)
		11:
			for i in 2:
				var p=Vector3(0,4.47+i*2.6,z+.32)
				bloc(p,Vector3(1.69,2.55,.707),BRUN)
				fenetre(p+Z*.35,I,.59,true,peint)
				arc(p+Y*.712+Z*.47,.55)
				for s in [-1,1]:
					bloc(p+X*s*.85,Vector3(.035,1.46,.52),VITRE,I,METAL)
					bloc(p+X*s*.88,Vector3(.035,.061,.58),MIEL)
			appentis(Vector3(0,h+.062,z),1.99,1.01)
			if fin:volume(corps,t,Vector3(0,5.74,z+.34),Vector3(1.74,5.2,.717))
		12:
			toile(Vector3(.68,2.989,0),minf(w*2-1.46,4.37))
		13:
			anneau(Vector3(-.245,2.57,.289),X,.203,.033,FER)
		14:
			galerie(0,3.348,w*2-.822,false)
			for i in 5:
				var a=Vector3((i-2)*(w-.49)*.5,3.32,z+.806)
				poutre(a,a+Y*2.36,.129,BRUN)
			for i in 16:
				var a=Vector3((i-7.5)*(2*w-.55)/16.,5.72,z)
				poutre(a,a+Z*1.21,.12,CHENE)
				if fin:
					for k in 4:
						var p=a+Vector3(.13*cos(i),.064*sin(k+i),.29*k)
						rond(p,p+Z*.36,.153,VERT.lightened(.11*sin(i*k)),6)
			bloc(Vector3(0,5.611,z+.815),Vector3(2*w-.46,.156,.17),BRUN)
		15,16:
			for i in 5:
				var p=Vector3((i-2)*(w-.39)*.5,4.43,z*.39)
				pierre(p,.254,.198,z+.38)
				pierre(p-Y*.17,.194,.166,z+.1)

func galerie(x,y,l,pierre_taillee):
	var p=Vector3(x,y,z)
	var c=CRAIE if pierre_taillee else CHENE
	var style=PIERRE if pierre_taillee else BOIS
	bloc(p+Z*.38,Vector3(l,.152,.88),c,I,style)
	var count=ceili(l/.29)
	for i in count+1:
		var q=p+X*(l-.115)*(i/float(count)-.5)
		var d=.102 if i%4==0 or pierre_taillee else .048
		bloc(q+Y*.47+Z*.783,Vector3(d,.848,d),c if d>.1 else NOYER,I,style)
		if pierre_taillee and fin:pierre(q+Y*.477+Z*.783,.154,.24,.14)
		if i%4==0:poutre(q-Y*.54,q+Z*.67-Y*.083,.12,CRAIE if pierre_taillee else BRUN,0.,style)
	for s in [-1,1]:
		var a=p+X*s*(l-.11)*.5
		poutre(a+Y*.914,a+Y*.914+Z*.8,.111,c,0.,style)
	bloc(p+Y*.914+Z*.79,Vector3(l,.123,.155),c,I,style)
	if n!=6:floraison(p+Y*.82+Z*.94,1.08)
	if fin:volume(corps,t,p+Y*.467+Z*.4,Vector3(l,1.09,.86))

func appentis(p,l,d):
	var a=p-X*l*.5
	var b=p+X*l*.5
	var delta=Z*d-Y*(.46*d)
	bloc(p+delta*.5,Vector3(l,.118,delta.length()),chaume,Basis(X,.431),METAL)
	for s in [a,b]:
		poutre(s,s+delta,.123,NOYER)
		poutre(s-Y*(d*.92),s+delta*.78,.088,BRUN)
	poutre(a+delta,b+delta,.121,BRUN)
	if fin:
		for i in 4:rang(a+delta*(1.-i*.25)+Y*.065,b+delta*(1.-i*.25)+Y*.065,a+delta*(.75-i*.25)+Y*.065,b+delta*(.75-i*.25)+Y*.065,i)
	if fin and p.y<4:volume(corps,t,p+delta*.5,Vector3(l,.46*d,d))

func lucarne(x,w):
	var p=Vector3(x,h-.41,.12)
	bloc(p,Vector3(minf(2*w-.2,2.48),1.88,1.88),teinte,I,ENDUIT)
	fenetre(p+Z*.96,I,.514,true,peint)
	var q=p+Y*.93+Z*.969
	bouchon(q-X*1.24,q+X*1.24,q+Y*.91,CREME,ENDUIT)
	for s in [-1,1]:
		var a=q+X*s*1.4
		var b=q+Y
		poutre(a+Z*.19,b+Z*.19,.16,NOYER)
		bloc((a+b)*.5-Z*.909,Vector3(a.distance_to(b),.143,2.26),BLEU,Basis(Z,-s*.62),METAL)

func tour_ronde(x):
	var p=X*x+Z*.345
	rond(p+Y*2.71,p+Y*7.52,1.023,teinte,16,ENDUIT)
	for y in [2.78,3.01,6.41,7.44]:rond(p+Y*(y-.084),p+Y*y,1.094,CRAIE,16,PIERRE)
	for k in [-1,0,1]:
		var r=Basis(Y,k*.834)
		var q=p+r.z*1.026
		fenetre(q+Y*4.86,r,.226,false,peint)
		bloc(q+Y*6.914,Vector3(.225,.52,.08),VITRE,r,METAL)
		poutre(q+Y*2.87,p+Y*2.31+r.z*.3,.176,BRUN)
	var pic=p+Y*10.36
	for i in 16:
		var a=p+Y*7.51+Z.rotated(Y,TAU*i/16.)*1.29
		var b=p+Y*7.51+Z.rotated(Y,TAU*(i+1)/16.)*1.29
		bouchon(a,b,pic,BLEU.lightened(.08*(i%3)),METAL)
		poutre(a,b,.136,NOYER)
		if i%2==0:poutre(a,pic,.071,COBALT)
	rond(pic-Y*.13,pic+Y*.269,.073,BRONZE)
	if fin:volume(corps,t,p+Y*5.1,Vector3(1.97,4.91,2.046))

func escalier(w):
	# Les marches et le palier partagent une même cote de seuil.
	var debut=-w+.29
	var fin_volee=.03
	var droite=1.39
	var seuil=plancher+.106
	var pas=(fin_volee-debut)/15.
	var montee=seuil/16.
	var milieu=(droite+fin_volee)*.5
	for i in 15:
		var y=montee*(i+1)
		var x=debut+(i+.5)*pas
		pierre(Vector3(x,(y-.065)*.5,.471),pas,y-.065,.942,SABLE)
		pierre(Vector3(x-.011,y-.0325,.51),pas+.022,.065,1.02,CREME)
	# Le palier repose sur la maçonnerie, avec une tablette en saillie.
	pierre(Vector3(milieu,(seuil-.156)*.5,.471),droite-fin_volee,seuil-.156,.942,SABLE)
	# Assises décalées sur le flanc, sur un fond continu de mortier.
	for j in 16:
		var gauche=debut+j*pas
		var bas=j*montee
		var hauteur=montee-(.156 if j==15 else .065)
		var k=0
		while gauche<droite-.001:
			var l=.535 if (j%2==0 or k>0) else .295
			if droite-gauche<l+.22:l=droite-gauche
			var couleur=CRAIE.lerp(GRES,.18+.12*sin(7*j+5*k))
			var haut=hauteur if k==0 or j==15 else montee
			pierre(Vector3(gauche+l*.5,bas+haut*.5,.949),l-.009,haut-.009,.032,couleur)
			gauche+=l
			k+=1
	pierre(Vector3(milieu,seuil-.078,.52),droite-fin_volee,.156,1.04,CREME)
	var haut=seuil+.92
	var a=Vector3(debut+pas*.5,montee+.92,.951)
	var b=Vector3(fin_volee+pas*.5,haut,.951)
	var c=Vector3(droite-.055,haut,.951)
	poutre(a,b,.087,NOYER)
	poutre(b,c,.087,NOYER)
	poutre(c,Vector3(c.x,haut,z),.087,NOYER)
	for i in range(0,15,2):
		var pied=Vector3(debut+(i+.5)*pas,(i+1)*montee,.951)
		poutre(pied,pied+Y*.92,.082,BRUN)
	for i in 5:
		var q=b.lerp(c,i*.25)
		poutre(q-Y*.92,q,.081,BRUN)
		if i in [0,4]:bloc(q+Y*.058,Vector3(.126,.069,.126),MIEL)
	for i in [1,2]:
		var q=c-Z*.28*i
		poutre(q-Y*.92,q,.078,BRUN)
	floraison(Vector3(milieu,haut-.28,1.08),.91)
	var porte=Vector3(milieu,seuil,z+.044)
	bloc(porte+Y*1.065,Vector3(1.01,2.13,.098),NOYER)
	for i in 8:
		bloc(porte+Vector3((i-3.5)*.122,1.055,.061),Vector3(.116,2.096,.058),CHENE.lightened(.045*(i%2)))
	for signe in [-1,1]:
		pierre(porte+Vector3(signe*.561,1.065,.047),.122,2.13,.182)
		var penture=porte+Vector3(0,1.11+signe*.72,.112)
		bloc(penture,Vector3(.955,.078,.042),FER)
		for dx in [-.39,.39]:rond(penture+X*dx,penture+X*dx+Z*.048,.026,BRONZE,6)
	anneau(porte+Vector3(.31,1.09,.162),Z,.085,.025,BRONZE,10)
	pierre(porte+Vector3(0,2.203,.048),1.346,.146,.255)
	appentis(Vector3(2.39,2.823,.018),1.806,.794)
	if fin:volume(corps,t,Vector3((debut+droite)*.5,seuil*.5,.508),Vector3(droite-debut,seuil,1.016))

func atelier(x):
	# Vraie niche fermée au fond, avec chants, établi et deux vantaux.
	var p=Vector3(x,0,-.8)
	bloc(p+Y*1.16,Vector3(2.13,2.36,.13),NOYER)
	for y in [0.,2.257]:bloc(Vector3(x,y,-.379),Vector3(2.12,.112,.87),BRUN)
	for s in [-1,1]:
		bloc(Vector3(x+s,1.12,-.36),Vector3(.124,2.284,.87),BRUN)
		var a=Basis(Y,-s*.38)
		bloc(Vector3(x+s,1.1,.07)+a.x*s*.481,Vector3(.918,2.19,.106),CHENE,a)
		for y in [.29,1.9]:bloc(Vector3(x+s, y,.07)+a.x*s*.481+a.z*.061,Vector3(.921,.103,.055),NOYER,a)
		bloc(p+X*s*.68+Y*.44+Z*.498,Vector3(.114,.889,.12),TECK)
	bloc(p+Y*.944+Z*.46,Vector3(1.822,.15,.61),MIEL)
	for i in 4:bloc(p+Vector3(.23,1.067+.071*i,.35),Vector3(1.,.07,.23),SABLE)

func toile(p,l):
	for i in 15:
		var q=p+X*((i+.5)/15.-.5)*l
		var col=Color("bd4458") if i%2 else CREME
		for j in 6:
			var a=j*PI/12.
			var b=(j+1)*PI/12.
			var u=q+Vector3(0,.596*(cos(a)-1),sin(a))
			var v=q+Vector3(0,.596*(cos(b)-1),sin(b))
			bloc((u+v)*.5,Vector3(l/15.,.043,u.distance_to(v)),col,Basis(X,atan2(u.y-v.y,v.z-u.z)),TOILE)
		bloc(q+Vector3(0,-.695,1.),Vector3(l/15.,.206,.054),col,I,TOILE)
	if fin:volume(corps,t,p+Vector3(0,-.38,.483),Vector3(l,.811,1.016))

func rouleaux(x):
	for j in 5:
		var p=Vector3(x+(j-2)*.154,.95,.164)
		rond(p,p+Y*(.37+.19*sin(j)),.075,[VOLET,BRIQUE,CREME,BLEU,MIEL][j],8)
	bloc(Vector3(x,.876,.155),Vector3(1.08,.133,.411),TECK)
	for i in 2:bloc(Vector3(x-.18+i*.34,1.82,.095),Vector3(.268,.738,.044),peint if i else TUILE_ROUGE,I,TOILE)

func oeil_de_boeuf(x,r):
	var p=Vector3(x,1.71,0)
	var fond=p-Z*.18
	plaque(x-r,0,2*r,p.y-r,GRES,0,PIERRE)
	plaque(x-r,p.y+r,2*r,plancher-p.y-r,SABLE,0,PIERRE)
	for k in 24:
		var a=Vector3(cos(k*TAU/24.),sin(k*TAU/24.),0)
		var b=Vector3(cos((k+1)*TAU/24.),sin((k+1)*TAU/24.),0)
		var u=a*r/maxf(absf(a.x),absf(a.y))
		var v=b*r/maxf(absf(b.x),absf(b.y))
		face(p+a*r,p+u,p+v,p+b*r,SABLE,PIERRE)
		face(p+a*r,p+b*r,fond+b*r,fond+a*r,CRAIE,PIERRE)
		bouchon(fond,fond+a*r,fond+b*r,VITRE,METAL)
	anneau(p+Z*.046,Z,r+.022,.137,CRAIE)
	for a in [X,Y]:poutre(fond-a*r+Z*.05,fond+a*r+Z*.05,.056,MIEL)

func banc(x):
	bloc(Vector3(x,.466,.383),Vector3(1.484,.109,.463),TECK)
	for s in [-1,1]:bloc(Vector3(x+s*.532,.207,.377),Vector3(.125,.488,.371),BRUN)
	if fin:volume(corps,t,Vector3(x,.245,.37),Vector3(1.48,.49,.492))

func liane(p,haut,violet):
	var nb=ceili(haut*6.)
	for j in nb:
		var q=p+Y*(haut*j/nb)+X*.119*sin(j*.91)
		if q.y>plancher-.24:q+=Z*z
		rond(q-Y*.116,q+Y*.116,.073,VERT,5)
		if fin:
			for i in 4:
				var a=q+Vector3(.226*sin(i+j),.113*cos(j-i),.06)
				rond(a,a+Z*.087,.119,VERT.lightened(.135*sin(i+j)),6)
				if violet and j%2==0:rond(a+Z*.092,a+Z*.09-Y*.253,.074,Color("be8bdb"),6)

func metier(p):
	if n in [8,9]:return
	if n in [1,7,11]:
		for i in 3:
			for j in 3-i:
				var a=p+Vector3((j-1+i*.5)*.212,.106+i*.184,-.251)
				rond(a,a+Z*.472,.105,BRUN,7)
				rond(a+Z*.472,a+Z*.485,.086,MIEL,7)
	elif n in [4,10,12]:
		rond(p,p+Y*.72,.308,CHENE,10,BOIS)
		for y in [.11,.61]:anneau(p+Y*y,Y,.308,.038,FER,10)
		if n==10:floraison(p+Y*.76,.51)
	else:
		rond(p,p+Y*.503,.264,BRIQUE,9)
		anneau(p+Y*.45,Y,.282,.052,TUILE_ROUGE,9)
		for j in 6:
			var q=p+Vector3(sin(j)*.16,.52,.156*cos(j))
			rond(q,q+Y*(.166+.08*sin(j)),.126,VERT.lightened(j*.017),6)
	if fin:volume(corps,t,p+Y*.312,Vector3(.591,.625,.56))
