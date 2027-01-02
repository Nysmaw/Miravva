@tool
extends "res://chantier/atelier.gd"

const ENDUIT = 4
const TOILE = 5
const SABLE = Color("e6bb86")
const VITRE = Color("274265")
const COBALT = Color("194d9f")

# Au-delà de 23 m, conserver seulement la face extérieure de chaque détail de fenêtre.
func placage(p:Vector3,t:Vector3,col:Color,r:Basis,style:=BOIS):
	if fin:
		bloc(p,t,col,r,style)
		return
	var u := r.x*t.x*.5
	var v := Y*t.y*.5
	var a := p+r.z*t.z*.5
	face(a-u-v,a+u-v,a+u+v,a-u+v,col,style)
func fenetre(p:Vector3,r:Basis,ogive:bool,double:bool):
	var l := .5 if ogive else .583
	placage(p+r.z*.056,Vector3(2*l+.14,1.57,.14),BRUN,r)
	placage(p+r.z*.135,Vector3(2*l,1.425,.058),VITRE,r,METAL)
	placage(p+r.z*.132-Y*.762,Vector3(2*l+.392,.144,.293),CRAIE,r,PIERRE)
	placage(p+r.z*.19,Vector3(.082,1.478,.064),CRAIE if double else TECK,r)
	placage(p+r.z*.19+Y*.156,Vector3(2*l,.063,.065),MIEL,r)
	for s in [-1,1]:
		placage(p+r.x*s*(l+.07)+r.z*.09,Vector3(.128,1.499,.165),CRAIE,r,PIERRE)
		if not ogive:
			var q:Vector3 = p+r.x*s*(l+.338)+r.z*.173
			placage(q,Vector3(.382,1.572,.105),LAGON,r)
			if fin:
				for k in 10: placage(q+Y*(k-4.5)*.136+r.z*.067,Vector3(.311,.086,.049),Color("339388"),r)
		if double: cintre(p+Y*.719+r.z*.141+r.x*s*.316,r,.31,.31,false)
	if not double: cintre(p+Y*.719+r.z*.141,r,l+.052,.697 if ogive else .423,ogive)

func courbe(t:float,l:float,h:float,ogive:bool)->Vector2:
	return Vector2(l*sin(t*PI*.5),h*(1.-absf(t))*(1.+absf(t)*.43) if ogive else h*cos(t*PI*.5))

func cintre(p:Vector3,r:Basis,l:float,h:float,ogive:bool,ouvert:=false):
	var n := 12 if fin else 6
	for i in n:
		var a := courbe(2.*i/n-1.,l,h,ogive)
		var b := courbe(2.*(i+1)/n-1.,l,h,ogive)
		var u := p+r.x*a.x+Y*a.y
		var v := p+r.x*b.x+Y*b.y
		if ouvert:
			face(u,v,v+Y*(1.305-b.y),u+Y*(1.305-a.y),LIN,ENDUIT)
			face(v,u,u-r.z*.232,v-r.z*.232,SABLE,PIERRE)
		else:
			bouchon(p,v,u,VITRE,METAL)
		if fin: poutre(u,v,.193 if ouvert else .11,CRAIE,0.,PIERRE)
		else:
			face(u,v,v+Y*.115,u+Y*.115,CRAIE,PIERRE)
	if ogive and not ouvert:
		for s in [-1,1]:
			poutre(p+r.x*s*l*.618+r.z*.025,p+Y*h*.55+r.z*.025,.065,CRAIE,0.,PIERRE)

func porte(p:Vector3,r:Basis):
	p+=r.z*.073
	bloc(p+Y*1.027,Vector3(1.354,2.054,.151),BRUN,r)
	var n := 8 if fin else 1
	for i in n:
		bloc(p+Y*1.013+r.x*((i+.5)/n-.5)*1.201+r.z*.091,Vector3(1.201/n-.009,1.978,.068),CHENE if i%2 else TECK,r)
	for s in [-1,1]:
		bloc(p+Y*1.031+r.x*.721*s,Vector3(.185,2.063,.231),CRAIE,r,PIERRE)
	bloc(p+Y*.05,Vector3(1.658,.104,.465),SABLE,r,PIERRE)
	cintre(p+Y*2.043,r,.713,.561,false)
	if fin:
		anneau(p+Y*1.11+r.z*.188,r.z,.127,.032,BRONZE,12)
		rond(p+Y*1.221,p+Y*1.221+r.z*.222,.056,FER)

func lanterne(p:Vector3,r:Basis):
	var q := p+r.z*.399
	poutre(p+Y*.207,q+Y*.207,.063,FER)
	rond(q-Y*.173,q+Y*.145,.135,Color("ffcc4b"),6)
	for s in [-1,1]:
		rond(q+Y*(.174*s-.039),q+Y*(.174*s+.039),.176,FER,6)

func jardiniere(p:Vector3,r:Basis,blanc:bool):
	var bac := p+r.z*.349
	bloc(bac,Vector3(1.233,.212,.36),TECK,r)
	for k in range(-3,4,1 if fin else 2):
		var q := bac+r.x*k*.171+Y*(.173+.048*cos(4*k))
		var col := LIN if blanc else Color("ea316c")
		if fin:
			rond(q-Y*.134,q+Y*.104,.151,Color("558230"),5)
			q+=r.z*.145+Y*.047
			rond(q-r.z*.088,q+r.z*.078,.104,col,6)
			rond(q+r.z*.078,q+r.z*.095,.032,BRONZE,5)
		else:
			placage(q,Vector3(.35,.239,.363),Color("558230"),r,METAL)
			placage(q+Y*.08,Vector3(.26,.177,.419),col,r,METAL)

const LIN = Color("fff3db")
const LAGON = Color("1e7770")
const OR = Color("ffc358")
const IVOIRE = Color("ffe6be")
const PECHE = Color("ffac73")
const ROSE = Color("ffac9f")
const INDIGO = Color("183e85")
const FACE = Basis.IDENTITY

func construire(variante:int):
	match variante:
		0: patio()
		1: villa()
		2: jardin()

# Pavillon à quatre pans. Chaque versant suit le sens de pose de ses tuiles.
func toit(p:Vector3,l:float,d:float,h:float):
	var pic := p+Y*h
	for i in 4:
		var r := Basis(Y,i*PI/2.)
		var q := p+r.z*(d if i%2==0 else l)*.5
		var u := r.x*(l if i%2==0 else d)*.5
		bouchon(q-u,q+u,pic,COBALT,TUILE if i%2==0 else 6)
		bouchon(q+u,q-u,pic,TECK,BOIS)
		poutre(q-u,q+u,.145,CHENE)
		poutre(q+u,pic,.109,BLEU)
		bloc(q-Y*.13,Vector3(2*u.length(),.159,.33),CRAIE,r,PIERRE)
	rond(pic,pic+Y*.151,.092,OR,6)

func rebord(p:Vector3,l:float,d:float):
	bloc(p,Vector3(l+.197,.165,d+.197),CRAIE,FACE,PIERRE)
	if fin: bloc(p-Y*.12,Vector3(l+.12,.091,d+.12),SABLE,FACE,PIERRE)

# Supprimer seulement la face commune, puis remettre les parties à découvert.
func mitoyen(p:Vector3,t:Vector3,col:Color,cote:int):
	var rot=Basis.IDENTITY
	var axes:=[rot.x*t.x*.5,rot.y*t.y*.5,rot.z*t.z*.5]
	for i in 3:
		for s in [-1,1]:
			if i==0 and s==cote:continue
			var r:Vector3=p+axes[i]*s
			var u:Vector3=axes[(i+1)%3]*s
			var v:Vector3=axes[(i+2)%3]
			face(r-u-v,r+u-v,r+u+v,r-u+v,col,ENDUIT)

func flancs(col:Color,h:float,profondeur:float,centre:float,etages:int):
	var cote=-1 if col==PECHE else 1
	mitoyen(Vector3(0,h*.5,centre),Vector3(10,h,profondeur),col,cote)
	for i in [1,2,3]:
		if i==(3 if cote<0 else 1):continue
		var r := Basis(Y,i*PI/2.)
		var l := 10. if i==2 else profondeur
		var p := Z*centre+r.z*(profondeur*.5 if i==2 else 5.)
		bloc(p+Y*.283,Vector3(l,.57,.125),SABLE,r,PIERRE)
		for s in [-1,1]:
			bloc(p+Y*h*.5+r.x*(l*.5-.083)*s,Vector3(.269,h,.17),CRAIE,r,PIERRE)
			for k in etages:
				var q:Vector3 = p+Y*(1.55+3.18*k)+r.x*l*.257*s
				placage(q+r.z*.091,Vector3(1.11,1.62,.175),CRAIE,r,PIERRE)
				placage(q+r.z*.192,Vector3(.876,1.39,.06),VITRE,r,METAL)
				placage(q+r.z*.237,Vector3(.059,1.41,.054),TECK,r)
				placage(q+r.z*.236+Y*.183,Vector3(.89,.064,.043),TECK,r)
				placage(q+r.z*.138-Y*.789,Vector3(1.29,.125,.34),SABLE,r,PIERRE)

func balustrade(p:Vector3,r:Basis,l:float):
	for h in [.105,.94]:
		bloc(p+Y*h,Vector3(l,.167,.232),CRAIE,r,PIERRE)
	var n := ceili(l/.314)
	for k in n+1:
		var q := p+r.x*l*(float(k)/n-.5)
		var large := k==0 or k==n or k%8==0
		var t := .213 if large else .084
		bloc(q+Y*.51,Vector3(t,.782,t),IVOIRE,r,PIERRE)
		if fin and not large:
			rond(q+Y*.309,q+Y*.506,.093,SABLE,6,PIERRE)
		if large: bloc(q+Y*.995,Vector3(.32,.127,.326),LIN,r,PIERRE)

func patio():
	flancs(PECHE,6.46,3.65,-2.675,2)
	toit(Y*6.53-Z*2.675,10.64,4.19,1.55)
	rebord(Y*3.19-Z*2.675,10.,3.65)
	porte(-Z*.845,FACE)
	for s in [-1,1]:
		var aile:Vector3 = X*s*3.81+Z*1.825
		mitoyen(aile+Y*3.227,Vector3(2.38,6.454,5.35),PECHE,mini(s,0))
		if s<0:
			face(Vector3(-5,4.576,1.991),Vector3(-5,4.576,4.5),Vector3(-5,6.454,4.5),Vector3(-5,6.454,1.991),PECHE,ENDUIT)
		toit(aile+Y*6.53,2.95,5.94,1.23)
		rebord(aile+Y*3.2,2.38,5.35)
		for t in [-1,1]:
			if s<0 and t<0:continue
			var r := Basis(Y,t*PI/2.)
			bloc(aile+r.x*2.61*t*-1+Y*3.235+X*t*1.105,Vector3(.29,6.47,.24),CRAIE,FACE,PIERRE)
			for y in [1.47,4.69]:
				fenetre(aile+r.z*1.19+Y*y,r,true,false)
		for y in [1.47,4.69]:
			var b:Vector3 = Vector3(s*3.81,y,4.5)
			fenetre(b,FACE,false,false)
			jardiniere(b-Y*.851,FACE,false)
		lanterne(Vector3(s*1.21,2.06,-.85),FACE)
		fenetre(Vector3(s*1.279,4.69,-.85),FACE,false,true)
		jardiniere(Vector3(s*1.279,3.848,-.85),FACE,false)
	# Cour carrelée et frise bleue au ras du sol.
	bloc(Vector3(0,.014,1.85),Vector3(5.24,.028,5.27),LIN,FACE,PIERRE)
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		var p := Z*1.94+r.z*2.29
		bloc(p+Y*.033,Vector3(4.62,.008,.055),INDIGO,r,METAL)
		for k in range(-5,6):
			bloc(p+Y*.034-r.z*.196+r.x*k*.383,Vector3(.135,.011,.135),COBALT,r*Basis(Y,PI/4.),METAL)
	var base := Z*1.94
	for j in 3:
		rond(base+Y*j*.172,base+Y*(j+1)*.172,.777 if j!=1 else .691,CRAIE if j!=1 else SABLE,8,PIERRE)
	rond(base+Y*.513,base+Y*.533,.664,BRUN)
	rond(base+Y*.52,base+Y*1.85,.114,CHENE,8,BOIS)
	for i in (15 if fin else 8):
		var dir := Z.rotated(Y,2.4*i)
		var q := base+Y*(1.89+.299*sin(i*1.81))+dir*.534
		if fin: poutre(base+Y*1.26,q,.068,TECK)
		feuillage(q,.492,.546,Color("47913c") if i%2 else Color("84aa32"))
		var fruit := q+dir*.481
		rond(fruit-Y*.088,fruit+Y*.09,.109,Color("ff850e"),6)
	feuillage(base+Y*2.313,.62,.476,Color("79ae35"))

func feuillage(p:Vector3,l:float,h:float,col:Color):
	var n := 8 if fin else 5
	for i in n:
		var a := p+Z.rotated(Y,TAU*i/n)*l
		var b := p+Z.rotated(Y,TAU*(i+1)/n)*l
		bouchon(a,b,p+Y*h,col.lightened(.039*(i%3)),METAL)
		bouchon(b,a,p-Y*h,col.darkened(.16),METAL)

func villa():
	# La chambre d’eau occupe la partie droite du rez-de-chaussée.
	bloc(Vector3(0,6.46,0),Vector3(10,6.44,9),IVOIRE,FACE,ENDUIT)
	bloc(Vector3(0,1.62,-3.15),Vector3(10,3.24,2.7),IVOIRE,FACE,ENDUIT)
	bloc(Vector3(-2.21,1.62,1.35),Vector3(5.58,3.24,6.3),IVOIRE,FACE,ENDUIT)
	bloc(Vector3(4.71,1.62,1.35),Vector3(.58,3.24,6.3),IVOIRE,FACE,ENDUIT)
	bloc(Vector3(2.5,1.275,-1.78),Vector3(3.88,3.91,.121),BRUN)
	rebord(Y*3.294,10,9)
	rebord(Y*9.59,10,9)
	toit(Y*9.68,10.66,9.64,1.96)
	for i in [1,2,3]:
		var r := Basis(Y,i*PI*.5)
		for j in [-1,0,1]:
			for y in [1.57,4.76,7.99]:
				# Le côté positif X local fait face au chemin de la caserne.
				if i==1 and y<2.:
					var rue:Vector3=r.z*5.+r.x*j*2.589
					if j==0:
						porte(rue,r)
					else:
						fenetre(rue+Y*y,r,false,false)
						jardiniere(rue+Y*(y-.88),r,true)
					continue
				var q:Vector3 = r.z*(4.5 if i==2 else 5.)+r.x*j*2.589+Y*y
				placage(q+r.z*.056,Vector3(1.19,1.734,.167),SABLE,r,PIERRE)
				placage(q+r.z*.169,Vector3(.976,1.513,.074),VITRE,r,METAL)
				placage(q+r.z*.227,Vector3(.079,1.52,.055),TECK,r)
				placage(q+r.z*.228+Y*.212,Vector3(.967,.079,.053),TECK,r)
				placage(q+r.z*.112-Y*.846,Vector3(1.34,.138,.26),CRAIE,r,PIERRE)
	porte(Vector3(-3.39,0,4.5),FACE)
	for x in [-4.554,-2.253]:
		lanterne(Vector3(x,2.167,4.5),FACE)
	for y in [1.453,4.748,7.931]:
		for x in [-3.397,-.952]:
			if y<2 and x< -2: continue
			fenetre(Vector3(x,y,4.5),FACE,false,false)
			jardiniere(Vector3(x,y-.855,4.5),FACE,true)
	for x in [-4.88,.358,4.81]:
		bloc(Vector3(x,4.824,4.512),Vector3(.236,9.648,.234),CRAIE,FACE,PIERRE)
	for x in [1.14,2.56,3.98]:
		var q := Vector3(x,6.34,4.532)
		bloc(q,Vector3(1.192,3.536,.186),VITRE)
		bloc(q+Z*.12,Vector3(.074,3.553,.092),MIEL)
		for s in [-1,1]:
			bloc(q+X*s*.62,Vector3(.16,3.62,.321),CRAIE,FACE,PIERRE)
			poutre(q+Y*1.711+Z*.13+X*s*.564,q+Y*1.236+Z*.13,.081,CRAIE,0.,PIERRE)
		cintre(q+Y*1.73+Z*.096,FACE,.621,.784,true)
		if fin: anneau(q+Y*1.66+Z*.158,Z,.225,.061,CRAIE,10)
	for y in [3.574,6.458,9.239]:
		var l := 5. if y<8 else 9.56
		var p := Vector3(-4.737+l*.5,y,4.642)
		bloc(p,Vector3(l,.371,.097),INDIGO)
		for i in int(l/.459):
			placage(p+X*((i+.5)*.459-l*.5)+Z*.072,Vector3(.177,.177,.045),OR,Basis(Z,.785),METAL)
	bloc(Vector3(2.56,3.528,4.926),Vector3(4.568,.24,1.055),CRAIE,FACE,PIERRE)
	balustrade(Vector3(2.56,3.625,5.344),FACE,4.342)
	for s in [-1,1]:
		balustrade(Vector3(2.56+s*2.171,3.625,4.948),Basis(Y,PI/2.),.792)
		jardiniere(Vector3(2.56+s*1.484,4.559,5.181),FACE,true)
	cintre(Vector3(2.5,2.011,4.5),FACE,1.92,1.163,false,true)
	gondole()

func gondole():
	var coque := Color("162136")
	var n := 18 if fin else 10
	var centre := Vector3(2.51,-.749,3.152)
	for s in [-1,1]:
		var dernier := Vector3.ZERO
		for i in n+1:
			var t := i*2./n-1.
			var p:Vector3 = centre+Z*t*3.236+X*s*.698*(1.-t*t)+Y*pow(absf(t),4)*.577
			if i:
				var a:Vector3 = dernier-Y*.669-X*s*.109
				var b:Vector3 = p-Y*.669-X*s*.109
				face(a,b,p,dernier,coque)
				face(dernier,p,b,a,coque)
				poutre(dernier,p,.067,OR)
			dernier=p
	for j in 5:
		bloc(centre+Z*(j-2)*.852-Y*.095,Vector3(1.274-.081*(j-2)*(j-2),.092,.271),TECK)
	var proue := centre+Z*3.218
	poutre(proue,proue+Y*1.019+Z*.148,.115,OR)
	for i in 4:
		poutre(proue+Y*(.62+i*.102)+Z*.088,proue+Y*(.62+i*.102)+Z*.323,.067,OR)

func jardin():
	flancs(ROSE,4.576,9.,0.,1)
	rebord(Y*4.544,10.,9.)
	porte(Vector3(-3.477,0,4.508),FACE)
	lanterne(Vector3(-4.652,2.064,4.51),FACE)
	for x in [-1.25,1.084,3.418]:
		var p := Vector3(x,1.756,4.516)
		bloc(p,Vector3(1.974,2.907,.153),VITRE)
		for s in [-1,1]:
			bloc(p+X*s*1.006,Vector3(.164,3.044,.327),LIN,FACE,PIERRE)
			bloc(p+Z*.121+X*s*.324,Vector3(.062,2.937,.078),MIEL)
			bloc(p+Z*.123+Y*s*.706,Vector3(1.946,.069,.081),MIEL)
		cintre(p+Y*1.451+Z*.064,FACE,.999,.888,false)
		jardiniere(Vector3(x,.398,4.53),FACE,true)
	mitoyen(Vector3(.16,6.239,-1.254),Vector3(9.68,3.325,6.491),ROSE,1)
	face(Vector3(5,6.454,1.991),Vector3(5,6.454,-4.5),Vector3(5,7.901,-4.5),Vector3(5,7.901,1.991),ROSE,ENDUIT)
	rebord(Vector3(.16,7.89,-1.254),9.68,6.491)
	for x in [-3.301,-.25,2.801]:
		fenetre(Vector3(x,6.126,1.994),FACE,false,false)
	for s in [-1]:
		var r := Basis(Y,s*PI/2.)
		for z in [-2.895,.09]:
			fenetre(Vector3(-.25+s*4.43,6.108,z),r,true,false)
		balustrade(Vector3(4.831*s,4.621,0),r,8.666)
		var pot := Vector3(s*4.097,4.625,3.42)
		rond(pot,pot+Y*.659,.449,TERRE_CUITE)
		rond(pot+Y*.539,pot+Y*.69,.503,SABLE)
		rond(pot+Y*.66,pot+Y*1.306,.082,CHENE)
		feuillage(pot+Y*2.063,.485,1.324,Color("236439"))
		feuillage(pot+Y*2.948,.394,1.556,Color("347a39"))
	balustrade(Vector3(0,4.622,4.333),FACE,9.662)
	for x in [-2.839,-.48,2.226]: jardiniere(Vector3(x,5.539,4.171),FACE,true)
	# Belvédère et pergola accessibles visuellement depuis le quai.
	bloc(Vector3(-2.591,8.963,-1.619),Vector3(3.717,2.166,4.262),IVOIRE,FACE,ENDUIT)
	toit(Vector3(-2.591,10.067,-1.619),4.328,4.866,1.283)
	for x in [-3.406,-1.774]:
		bloc(Vector3(x,8.736,.54),Vector3(1.089,1.439,.122),VITRE)
		cintre(Vector3(x,9.451,.601),FACE,.553,.501,false)
	balustrade(Vector3(-.247,7.971,1.906),FACE,8.641)
	for x in [-.246,3.901]:
		for z in [-1.28,1.681]:
			bloc(Vector3(x,9.147,z),Vector3(.149,2.443,.149),TECK)
	for z in [-1.28,1.681]: bloc(Vector3(1.841,10.321,z),Vector3(4.867,.165,.194),CHENE)
	for i in 9:
		bloc(Vector3(-.354+i*.556,10.46,.18),Vector3(.139,.177,3.799),TECK)
	for i in range(0,41,1 if fin else 2):
		var p := Vector3(minf(4.282,.156+i*.21),10.581-maxf(0.,i-19)*.213,1.974+.13*sin(i))
		var q := p+X*.161*cos(i*4.23)
		feuillage(q,.246,.254,Color("498139"))
		rond(q+Z*.037,q+Z*.246,.169,Color("ee207b") if i%2 else Color("ef518f"),6)

const TERRE_CUITE = Color("c5663b")
