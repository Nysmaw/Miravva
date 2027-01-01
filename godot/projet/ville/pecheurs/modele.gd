@tool
extends "res://chantier/atelier.gd"
const ENDUIT = 4
const TOILE = 5
const TUILE_PIGNON = 6
const LAIT = Color("ffe6be")
const OCRE = Color("daab79")
const AZUR = Color("387ec1")
const VITRE = Color("324457")
const TUILES = Color("16469a")

func construire(pignon:bool):
	bloc(Y*1.72,Vector3(6,3.44,5),LAIT,Basis.IDENTITY,ENDUIT)
	for i in 4:
		var rot := Basis(Y,i*PI/2.)
		var l := 6. if i%2==0 else 5.
		var pied := rot.z*(5.5-l/2.)
		var n := int(l*1.6) if fin else 1
		for j in (2 if fin else 1):
			for k in n:
				var p := pied+rot.x*((k+.5)*l/n-l*.5)
				var h := .32 if fin else .64
				bloc(p+Y*h*(j+.5),Vector3(l/n-.012,h-.012,.15),CRAIE.lerp(OCRE,.23*((k+j)%3)),rot,PIERRE)
		for j in 6:
			bloc(pied+rot.x*(l*.5-.13)+Y*(j+.5)*.51,Vector3(.35,.5,.21),OCRE if j%2 else CRAIE,rot,PIERRE)
		bloc(pied+Y*3.25,Vector3(l+.22,.18,.19),CHENE,rot)
		if i%2:
			if pignon and i==3: continue
			fenetre(pied+Y*1.74,rot,false)
		else:
			for s in [-1,1]:
				fenetre(pied+Vector3(s*1.96,1.74,0),rot,i==0 and not pignon)
	toiture(pignon)
	porte(pignon)
	if pignon:
		grenier()
	else:
		auvent()

func toiture(pignon:bool):
	var r := Basis(Y,-PI/2. if pignon else 0.)
	var l := 5.84 if pignon else 6.76
	var d := 3.38 if pignon else 2.98
	var h := 2.7 if pignon else 1.77
	var sommet := Y*(3.34+h)
	var pente := Vector2(d,h).length()
	var n := ceili(pente/.326) if fin else 1
	for s in [-1,1]:
		var rot := r*Basis(X,s*atan2(h,d))
		for j in n:
			var p:Vector3 = sommet+rot.z*(s*(j+.5)*pente/n)
			bloc(p,Vector3(l,.136,pente/n+.04),TUILES,rot*Basis(X,.045*s if fin else 0.),TUILE_PIGNON if pignon else TUILE)
		bloc(r.z*(s*(d-.11))+Y*3.27,Vector3(l,.19,.19),CHENE,r)
		for i in 9:
			bloc(r.x*((i-4)*(l-.8)/8)+r.z*(s*(d-.29))+Y*3.18,Vector3(.13,.19,.48),TECK,rot)
		var q:Vector3 = r.x*(l*.5-.39)*s
		var b := q+Y*3.4
		var a:Vector3 = b-r.z*(d-.27)*s
		var c:Vector3 = b+r.z*(d-.27)*s
		var haut := q+sommet
		bouchon(a,haut,c,LAIT,ENDUIT)
		bouchon(c,haut,a,LAIT,ENDUIT)
		for t in [-1,1]:
			var bout:Vector3 = r.x*(l*.5-.04)*s
			poutre(bout+sommet,bout+Y*3.34+r.z*t*d,.19,CHENE)
			poutre(q+r.x*s*.09+Y*3.34,q+r.x*s*.09+Y*3.34+r.z*t*d*.64+Y*h*.34,.12,TECK)
	rond(sommet-r.x*l*.51,sommet+r.x*l*.51,.145,TUILES,10)
	if fin:
		for i in 16:
			var p := sommet+r.x*(i/16.-.5)*l
			rond(p,p+r.x*.033,.154,AZUR,8)

func fenetre(p:Vector3,r:Basis,volets:bool):
	bloc(p+r.z*.065,Vector3(.91,1.26,.15),BRUN,r)
	bloc(p+r.z*.15,Vector3(.73,1.07,.04),VITRE,r,METAL)
	bloc(p-Y*.68+r.z*.13,Vector3(1.12,.125,.31),CRAIE,r,PIERRE)
	bloc(p+Y*.68+r.z*.09,Vector3(1.05,.14,.22),OCRE,r,PIERRE)
	bloc(p+r.z*.19,Vector3(.05,1.08,.055),MIEL,r)
	bloc(p+r.z*.19+Y*.13,Vector3(.76,.054,.06),MIEL,r)
	if volets:
		for s in [-1,1]:
			var q:Vector3 = p+r.x*.69*s+r.z*.13
			bloc(q,Vector3(.42,1.21,.11),AZUR,r)
			if fin:
				for t in [-1,1]:
					bloc(q+r.z*.055+Y*.4*t,Vector3(.36,.07,.045),FER,r,METAL)
					bloc(q+r.z*.055+r.x*.09*t,Vector3(.016,1.19,.01),TUILES,r)

func porte(arche:bool):
	var base := Z*2.5
	bloc(base+Y*1.04,Vector3(1.35,2.08,.16),BRUN)
	for s in [-1,1]:
		for i in 5:
			bloc(base+X*.68*s+Y*(i+.5)*.407,Vector3(.24,.396,.37),CRAIE,Basis.IDENTITY,PIERRE)
	if arche:
		rond(base+Y*2.02,base+Y*2.02+Z*.13,.58,BRUN,20)
		for j in 11:
			var r := Basis(Z,(j-5)*PI/11.)
			bloc(base+Y*2.02+r.y*.68,Vector3(.19,.26,.38),OCRE if j%2 else CRAIE,r,PIERRE)
	else:
		bloc(base+Y*2.14,Vector3(1.58,.22,.38),CHENE)
	for j in 7:
		var x := (j-3)*.153
		var h := 2.+(sqrt(.29-x*x) if arche else 0.)
		bloc(base+Vector3(x,h*.5,.13),Vector3(.148,h,.088),TECK if j%2 else CHENE)
	bloc(base+Y*.065+Z*.21,Vector3(1.55,.13,.58),CRAIE,Basis.IDENTITY,PIERRE)
	if fin:
		for h in [.42,1.83]:
			bloc(base+Vector3(-.32,h,.19),Vector3(.41,.069,.055),FER)
		anneau(base+Vector3(.34,1.09,.24),Z,.087,.033,BRONZE,12)

func auvent():
	var r := Basis(X,.37)
	for s in [-1,1]:
		var a := Vector3(1.05*s,2.93,2.5)
		poutre(a,a+r.z*1.25,.092,CHENE)
		poutre(a-Y*.85,a+r.z*.86,.092,TECK)
	bloc(Vector3(0,2.78,3.05),Vector3(2.42,.067,1.35),LAIT,r,TOILE)
	for i in 9:
		var x := (i-4)*.266
		bloc(Vector3(x,2.46,3.674),Vector3(.269,.18+.07*cos(x*3.),.045),CRAIE,Basis.IDENTITY,TOILE)
	if not fin:return
	var p := Vector3(-1.75,0,2.99)
	rond(p,p+Y*.64,.365,CHENE,14)
	for i in 9:
		anneau(p+Y*(.04+i*.074),Y,.36,.065,MIEL if i%2 else TECK,14)
	for i in 10:
		var q := p+X.rotated(Y,i*TAU/10)*.39
		poutre(q,q+Y*.69,.031,CABLE)
	anneau(p+Y*.65,Z,.31,.043,TECK)
	for i in 5:
		anneau(Vector3(1.23,.69,2.65+i*.052),Z,.305-.018*(i%2),.055,CABLE)
	bloc(Vector3(1.23,1.,2.7),Vector3(.069,.07,.45),BRUN)

func grenier():
	var p := Vector3(0,4.14,2.60)
	bloc(p,Vector3(.88,1.16,.16),BRUN)
	for i in 5:
		bloc(p+Vector3((i-2)*.148,0,.1),Vector3(.14,.97,.08),TECK)
	for s in [-1,1]:
		bloc(p+Vector3(0,s*.31,.16),Vector3(.7,.07,.06),FER)
		bloc(p+Vector3(s*1.19,-.12,0),Vector3(.13,1.34,.14),CHENE)
	bloc(Vector3(0,5.57,2.99),Vector3(.2,.21,1.58),CHENE)
	var roue := Vector3(0,5.21,3.56)
	rond(roue-Z*.12,roue+Z*.12,.21,FER,12)
	rond(roue,roue+Z*.15,.095,BRONZE)
	poutre(roue+Y*.12,roue+Y*.31,.08,BRUN)
	poutre(roue-X*.19,roue-X*.19-Y*1.43,.033,CABLE)
	if not fin:return
	anneau(roue-X*.19-Y*1.51,Z,.094,.035,FER,10)
	# Filet suspendu aux deux pitons du mur ouest.
	for i in 12:
		for j in 6:
			poutre(maille(i,j),maille(i+1,j+1),.019,CABLE)
			poutre(maille(i,j+1),maille(i+1,j),.019,CABLE)
	for i in 12:
		poutre(maille(i,0),maille(i+1,0),.05,CHENE)
		if i%3==0:
			var q := maille(i,0)
			rond(q-Y*.09,q+Y*.09,.085,MIEL)
	for i in [0,12]:
		bloc(maille(i,0)+X*.09,Vector3(.47,.1,.1),BRUN)

func maille(i:int,j:int)->Vector3:
	var t := i/12.
	return Vector3(-3.25-.13*sin(j*.54),2.74-.64*sin(t*PI)-j*.23,2.18-t*3.94)
