@tool
extends "res://chantier/atelier.gd"

const ENDUIT = 4
const TOILE = 5
const LIN = Color("fff5df")
const SABLE = Color("e6bb86")
const OCRE = Color("ffce72")
const MENTHE = Color("b8dda8")
const TURQUOISE = Color("197878")
const LAVANDE = Color("898ed5")
const COBALT = Color("194d9f")
const VITRE = Color("304769")

func construire(terrasse:bool):
	var chaux := MENTHE if terrasse else OCRE
	var hauteur := 5.57 if terrasse else 8.25
	bloc(Y*hauteur*.5,Vector3(4.5,hauteur,6),chaux,Basis.IDENTITY,ENDUIT)
	var rangs := 2 if fin else 1
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		if i%2 and not terrasse: continue # pignons mitoyens
		var l := 6. if i%2 else 4.5
		var p := r.z*(5.25-l*.5)
		var n := int(l/.6) if fin else 1
		for j in rangs:
			for k in n:
				var a := p+r.x*((k+.5)*l/n-l*.5)+Y*((j+.5)*.71/rangs)
				bloc(a,Vector3(l/n-.01,.71/rangs-.01,.14),SABLE if (k+j)%4==0 else CRAIE,r,PIERRE)
		for s in [-1,1]:
			var q:Vector3 = p+r.x*s*(l*.5-.11)
			var nb := roundi(hauteur/.44) if fin else 1
			for j in nb:
				bloc(q+Y*(j+.5)*hauteur/nb,Vector3(.34,hauteur/nb-.009,.21),SABLE if j%3==0 else CRAIE,r,PIERRE)
		if i!=0:
			for j in 3:
				var q := p+Y*(1.46+j*2.7)
				if i%2: q+=Z*(-1.16 if terrasse else .54)
				fenetre(q,r,.39,false,TURQUOISE)
	fenetre(Vector3(1.02,1.44,3),Basis.IDENTITY,.4,false,TURQUOISE)
	for s in [-1,1]:
		fenetre(Vector3(s*1.03,4.15,3),Basis.IDENTITY,.448,true,LAVANDE if terrasse else TURQUOISE)
		if not terrasse:
			fenetre(Vector3(s*1.03,6.91,3),Basis.IDENTITY,.448,true,TURQUOISE)
			jardiniere(Vector3(s*1.03,3.32,3.26))
	porte(terrasse)
	if terrasse: pergola()
	else: toiture()
	if fin and terrasse:
		var p := Vector3(2.19,0,3.146)
		rond(p,p+Y*hauteur,.054,Color("966453"))
		for i in 5: rond(p+Y*i*1.27,p+Y*(i*1.27+.067),.075,FER)

func fenetre(p:Vector3,r:Basis,w:float,volets:bool,col:Color):
	var h := .68 if volets else .54
	bloc(p+r.z*.048,Vector3(2*w+.13,2*h+.12,.14),BRUN,r)
	bloc(p+r.z*.125,Vector3(2*w,2*h,.04),VITRE,r,METAL)
	for s in [-1,1]:
		bloc(p+Y*(h+.092)*s+r.z*.114,Vector3(2*w+.37,.137,.26),CRAIE,r,PIERRE)
		if fin:
			bloc(p+r.x*(w+.072)*s+r.z*.08,Vector3(.114,2*h,.151),SABLE,r,PIERRE)
			bloc(p+r.x*w*.78*s+r.z*.15,Vector3(.13,2*h,.025),Color("e8c99e"),r,TOILE)
		if volets:
			var q:Vector3 = p+r.x*(w+.298)*s+r.z*.18
			bloc(q,Vector3(.416,h*2+.12,.098),col,r)
			if fin:
				for i in 11:
					bloc(q+Y*(i-5)*.118+r.z*.062,Vector3(.32,.058,.046),col.lightened(.14),r)
				for y in [-.54,.54]:
					bloc(q+Y*y+r.z*.084,Vector3(.4,.046,.039),FER,r,METAL)
	bloc(p+r.z*.171,Vector3(.066,2*h,.053),TECK,r)
	bloc(p+r.z*.171+Y*.153,Vector3(2*w,.06,.053),MIEL,r)

func porte(arche:bool):
	var p := Vector3(-.96,0,3.1)
	bloc(p+Y*1.064,Vector3(1.34,2.13,.205),BRUN)
	var n := 8 if fin else 1
	for i in n:
		bloc(p+Vector3(((i+.5)/n-.5)*1.17,1.06,.118),Vector3(1.17/n-.009,2.02,.08),CHENE if i%2 else TECK)
	for s in [-1,1]:
		bloc(p+X*.715*s+Y*1.065,Vector3(.176,2.13,.235),CRAIE,Basis.IDENTITY,PIERRE)
	bloc(p+Y*2.16,Vector3(1.62,.16,.29),BRUN if arche else CRAIE,Basis.IDENTITY,PIERRE)
	bloc(p+Y*.06,Vector3(1.6,.12,.49),SABLE,Basis.IDENTITY,PIERRE)
	if arche:
		var centre := p+Y*2.17
		for i in 12:
			var a := PI*i/12
			var b := PI*(i+1)/12
			var u := X*cos(a)+Y*sin(a)
			var v := X*cos(b)+Y*sin(b)
			bouchon(centre,centre+u*.68,centre+v*.68,VITRE,METAL)
			bloc(centre+(u+v)*.358,Vector3(.196,.192,.252),CRAIE,Basis(Z,(a+b)*.5+PI*.5),PIERRE)
			if i in [3,6,9]: poutre(centre+Z*.056,centre+Z*.056+u*.62,.045,MIEL)
	if fin:
		var q := p+Vector3(.342,1.05,.21)
		anneau(q,Z,.105,.032,BRONZE,12)
		rond(q+Y*.115-Z*.06,q+Y*.115+Z*.043,.054,FER)
		if not arche:
			var lampe := Vector3(-2,2.19,3.52)
			poutre(lampe+Y*.34-Z*.55,lampe+Y*.34,.054,FER)
			rond(lampe-Y*.21,lampe+Y*.21,.139,Color("ffb735"),6)
			rond(lampe+Y*.21,lampe+Y*.35,.188,FER,6)
			rond(lampe-Y*.25,lampe-Y*.19,.166,FER,6)

func toiture():
	var sommet := Y*9.84
	for s in [-1,1]:
		var r := Basis(X,s*atan2(1.68,3.34))
		bloc(Vector3(0,9.,1.67*s),Vector3(5.14,.176,3.74),COBALT,r,TUILE)
		bloc(Vector3(0,8.13,3.31*s),Vector3(5.22,.184,.174),TECK)
		var pied:Vector3 = Y*8.15+X*2.245*s
		bouchon(pied-Z*3.1,pied+Y*1.67,pied+Z*3.1,OCRE,ENDUIT)
		bouchon(pied+Z*3.1,pied+Y*1.67,pied-Z*3.1,OCRE,ENDUIT)
		for t in [-1,1]:
			var p:Vector3 = X*2.55*s
			poutre(sommet+p,Y*8.15+p+Z*3.34*t,.17,CRAIE)
		if fin:
			for i in 8:
				bloc(Vector3((i-3.5)*.62,8.026,3.145*s),Vector3(.128,.19,.46),CHENE,r)
	rond(sommet-X*2.61,sommet+X*2.61,.14,COBALT,10)
	var cheminee := Vector3(-1.48,9.6,-1.21)
	bloc(cheminee,Vector3(.57,1.63,.51),SABLE,Basis.IDENTITY,PIERRE)
	bloc(cheminee+Y*.73,Vector3(.75,.19,.66),TECK)
	bloc(cheminee+Y*.84,Vector3(.39,.05,.35),FER)

func bouquet(p:Vector3,i:int,rose:bool):
	var col := Color("ea2573") if rose else Color("ea3321")
	rond(p-Y*.132,p+Y*.124,.16,Color("46823a") if i%2 else Color("708f2b"),6)
	var fleur := p+Vector3(.055*cos(i),.068,.097)
	rond(fleur-Z*.043,fleur+Z*.112,.105,col,6)
	if fin:
		rond(fleur+Z*.112,fleur+Z*.14,.028,BRONZE,5)
		rond(fleur+X*.09-Y*.15,fleur+X*.09-Y*.047,.067,col.lightened(.17),5)

func jardiniere(p:Vector3):
	bloc(p,Vector3(1.32,.224,.32),TECK)
	bloc(p+Y*.115,Vector3(1.4,.064,.39),MIEL)
	for j in range(0,7,1 if fin else 2):
		bouquet(p+Vector3((j-3)*.199,.186+.064*sin(j*4.),.108),j,false)

func pergola():
	# Terrasse de 2,3 m en retrait, au-dessus du premier étage.
	bloc(Vector3(0,6.93,-1.15),Vector3(4.5,2.78,3.7),MENTHE,Basis.IDENTITY,ENDUIT)
	fenetre(Vector3(.76,6.93,.7),Basis.IDENTITY,.47,false,TURQUOISE)
	bloc(Vector3(-.81,6.61,.722),Vector3(1.14,2.16,.13),CHENE)
	bloc(Y*5.58,Vector3(4.77,.16,6.29),CRAIE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(0,6.03,2.96),Vector3(4.51,.91,.2),SABLE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(0,6.53,2.96),Vector3(4.68,.125,.32),LIN,Basis.IDENTITY,PIERRE)
	var pointe := Vector3(0,9.53,-1.15)
	for s in [-1,1]:
		var u:Vector3 = X*s
		var v:Vector3 = Z*s
		var a := pointe+u*.415
		var b := pointe-u*.415
		var base := Y*8.29-Z*1.15
		face(base+v*2.18-u*2.595,base+v*2.18+u*2.595,a,b,COBALT,TUILE)
		bouchon(base+u*2.595+v*2.18,base+u*2.595-v*2.18,a,COBALT,6)
		for t in [-1,1]:
			rond(a,base+u*2.595+v*2.18*t,.096,COBALT,7)
		bloc(base+v*2.18,Vector3(5.23,.175,.16),TECK)
		bloc(base+u*2.59,Vector3(.14,.175,4.42),TECK)
		bloc(Vector3(2.16*s,6.03,1.82),Vector3(.18,.91,2.3),SABLE,Basis.IDENTITY,PIERRE)
		bloc(Vector3(2.16*s,6.53,1.82),Vector3(.26,.125,2.35),LIN,Basis.IDENTITY,PIERRE)
		bloc(Vector3(1.93*s,7.29,2.94),Vector3(.149,1.58,.149),CHENE)
		if fin:
			var pot := Vector3(1.45*s,6.59,2.91)
			rond(pot,pot+Y*.231,.14,TECK)
			rond(pot+Y*.23,pot+Y*.30,.175,CHENE)
			bouquet(pot+Y*.37,1,true)
	rond(pointe-X*.47,pointe+X*.47,.11,COBALT)
	bloc(Vector3(0,8.03,2.95),Vector3(4.4,.161,.167),CHENE)
	for j in 8:
		bloc(Vector3((j-3.5)*.581,8.151,2.06),Vector3(.124,.139,2.83),TECK)
	for i in 12:
		poutre(fil(i/12.),fil((i+1)/12.),.024,BRUN)
	linge(.184,.254,.782,LIN)
	linge(.483,.181,.866,Color("85b6ef"))
	linge(.72,.144,.49,LIN)
	for i in range(0,37,1 if fin else 2):
		var t := i/36.
		var q := Vector3(-2.24+.152*sin(i*1.7),4.12+minf(t*6.,4.1),3.21+.095*cos(i))
		q.x+=maxf(t-.68,0.)*5.14
		bouquet(q,i,true)
		if fin: bouquet(q+Vector3(.173,.15*sin(i),.076),i+1,true)

func fil(t:float)->Vector3:
	return Vector3(3.86*(t-.5),7.83-.187*sin(t*PI),2.96)

func linge(t:float,largeur:float,h:float,col:Color):
	var n := 8 if fin else 2
	for i in n:
		var a := fil(t+largeur*i/n)
		var b := fil(t+largeur*(i+1)/n)
		var u := a-Y*(h+.025*cos(i))+Z*(.062*sin(i)+.08)
		var v := b-Y*(h+.025*cos(i+1))+Z*(.062*sin(i+1)+.08)
		face(u,v,b,a,col,TOILE)
		face(v,u,a,b,col,TOILE)
	if fin:
		for f in [t+.016,t+largeur-.016]:
			bloc(fil(f),Vector3(.046,.14,.064),MIEL)
