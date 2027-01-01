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

const SAFRAN = Color("ffc161")
const AMANDE = Color("bcdbbb")
const LAGON = Color("14766d")
const CIEL = Color("729ed8")
const LIN = Color("fffae7")
const CRETE = 9.54
const DIAG = 2.17

func construire(arcades:bool):
	var col := AMANDE if arcades else SAFRAN
	var coins := [Vector3(-3,0,3),Vector3(3,0,3),Vector3(3,0,-3),Vector3(-3,0,-3)]
	if arcades:
		bloc(Vector3(0,1.66,-1.5),Vector3(6,3.32,3),col,Basis.IDENTITY,ENDUIT)
		bloc(Vector3(-1.5,1.66,1.5),Vector3(3,3.32,3),col,Basis.IDENTITY,ENDUIT)
		bloc(Y*6.43,Vector3(6,6.22,6),col,Basis.IDENTITY,ENDUIT)
		porche()
	else:
		coins[1] = Vector3(1.34,0,3)
		coins.insert(2,Vector3(3,0,1.34))
		var r := Basis(Y,PI/4.)
		var p := Vector3(DIAG,0,DIAG)
		porte(p,r)
		for y in [4.76,7.88]:
			fenetre(p+Y*y,r,false,true)
			jardiniere(p+Y*(y-.86),r,false)
		lanterne(p+Y*2.965,r)
	var sommet := Y*11.38
	for i in coins.size():
		var a:Vector3 = coins[i]
		var b:Vector3 = coins[(i+1)%coins.size()]
		var u := (b-a).normalized()
		var r := Basis(u,Y,u.cross(Y))
		var l := a.distance_to(b)
		var p := (a+b)*.5
		var rue := i==0 or (i==(1 if arcades else 2))
		if not arcades:
			face(a,b,b+Y*CRETE,a+Y*CRETE,col,ENDUIT)
		var bas := 3.32 if arcades and rue else 0.
		var nb := roundi((CRETE-bas)/.46) if fin else 1
		for k in nb:
			var h := (CRETE-bas)/nb
			bloc(a+Y*(bas+h*(k+.5)),Vector3(.269,h-.009,.269),CRAIE if k%3 else SABLE,r,PIERRE)
		for y in [3.32,6.41,9.483]:
			bloc(p+Y*y,Vector3(l+.13,.142,.206),CRAIE,r,PIERRE)
			if fin: bloc(p+Y*(y-.095),Vector3(l+.091,.055,.147),SABLE,r,PIERRE)
		if arcades and rue: socle(p-r.x*1.5*signf(p.z-p.x),r,3.)
		elif arcades or i!=1: socle(p,r,l)
		if rue:
			decor(p,r,arcades)
		elif l>5. and (arcades or i!=4):
			for s in [-1,1]:
				for y in [1.58,4.76,7.88]:
					var q:Vector3 = p+Y*y+u*s*1.412
					placage(q+r.z*.065,Vector3(.92,1.45,.16),SABLE,r,PIERRE)
					placage(q+r.z*.165,Vector3(.717,1.24,.06),VITRE,r,METAL)
					placage(q+r.z*.211,Vector3(.051,1.25,.04),TECK,r)
					placage(q+r.z*.211+Y*.187,Vector3(.75,.053,.04),TECK,r)
					placage(q+r.z*.12-Y*.73,Vector3(1.08,.114,.341),CRAIE,r,PIERRE)
		var e := a*1.114+Y*CRETE
		var f := b*1.114+Y*CRETE
		bouchon(e,f,sommet,COBALT,TUILE if absf(u.x)>.6 else 6)
		bouchon(f,e,sommet,TECK,BOIS)
		poutre(e,f,.159,TECK)
		poutre(e,sommet,.122,BLEU)
		if fin:
			for j in int(l/.48):
				bloc(a+u*(j+.5)*l/int(l/.48)+Y*9.382+r.z*.174,Vector3(.093,.156,.31),TECK,r)
	if arcades:
		var cheminee := Vector3(-1.97,10.22,-1.48)
		bloc(cheminee,Vector3(.64,2.25,.71),Color("b65632"),Basis.IDENTITY,PIERRE)
		for j in (9 if fin else 1):
			bloc(cheminee+Y*(j*.16-.244),Vector3(.651,.025,.721),SABLE,Basis.IDENTITY,PIERRE)
		bloc(cheminee+Y*1.18,Vector3(.84,.186,.91),CRAIE,Basis.IDENTITY,PIERRE)

func socle(p:Vector3,r:Basis,l:float):
	var n := ceili(l/.742) if fin else 1
	for j in (2 if fin else 1):
		var h := .312 if fin else .624
		for i in n:
			bloc(p+r.x*((i+.5)/n-.5)*l+Y*h*(j+.5),Vector3(l/n-.01,h-.01,.174),SABLE if (i+j)%3==1 else CRAIE,r,PIERRE)

func decor(p:Vector3,r:Basis,arcades:bool):
	if arcades:
		fenetre(p-r.x*1.55*signf(p.z-p.x)+Y*1.55,r,true,false)
		for x in [-1.48,1.48]:
			for y in [4.76,7.88]:
				var q:Vector3 = p+r.x*x+Y*y
				fenetre(q,r,true,false)
				var pente := r*Basis(X,.53)
				bloc(q+Y*.395+r.z*.438,Vector3(1.365,.074,.845),CIEL,pente,TOILE)
				for k in (7 if fin else 1):
					var l := 1.365/(7 if fin else 1)
					bloc(q+r.x*((k+.5)*l-.6825)+Y*.132+r.z*.798,Vector3(l-.006,.134,.043),CIEL,r,TOILE)
				if y>6: jardiniere(q-Y*.86,r,true)
	else:
		for y in [1.58,4.76,7.88]:
			fenetre(p+Y*y,r,false,false)
			if y>3: jardiniere(p+Y*(y-.86),r,false)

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
			face(u,v,v+Y*(1.305-b.y),u+Y*(1.305-a.y),AMANDE,ENDUIT)
			face(v,u,u-r.z*.232,v-r.z*.232,SABLE,PIERRE)
		else:
			bouchon(p,v,u,VITRE,METAL)
		if fin: poutre(u,v,.193 if ouvert else .11,CRAIE,0.,PIERRE)
		else:
			face(u,v,v+Y*.115,u+Y*.115,CRAIE,PIERRE)
	if ogive and not ouvert:
		for s in [-1,1]:
			poutre(p+r.x*s*l*.618+r.z*.025,p+Y*h*.55+r.z*.025,.065,CRAIE,0.,PIERRE)

func porche():
	# Les deux baies se rejoignent près du pilier, en (2.81, 2.81).
	for i in 2:
		var r := Basis(Y,i*PI*.5)
		var p := r.z*3.+r.x*(1.412 if i==0 else -1.412)
		cintre(p+Y*2.04,r,1.352,1.166,true,true)
		var pied := r.z*3.
		bloc(pied+Y*1.016,Vector3(.228,2.033,.237),CRAIE,r,PIERRE)
		bloc(pied+Y*2.025,Vector3(.342,.136,.359),SABLE,r,PIERRE)
	var coin := Vector3(2.81,0,2.81)
	rond(coin,coin+Y*2.11,.181,CRAIE,12,PIERRE)
	for y in [.1,1.976]:
		bloc(coin+Y*y,Vector3(.579,.201,.579),SABLE,Basis.IDENTITY,PIERRE)
		rond(coin+Y*(y-.094 if y>1 else .09),coin+Y*(y+.017 if y>1 else .209),.292,CRAIE,10,PIERRE)
	bloc(coin+Y*2.66,Vector3(.403,1.27,.403),AMANDE,Basis.IDENTITY,ENDUIT)
	porte(Vector3(1.34,0,0),Basis.IDENTITY)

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
