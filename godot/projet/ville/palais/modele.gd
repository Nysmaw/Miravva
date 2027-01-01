@tool
extends "res://chantier/atelier.gd"

const ENDUIT = 4
const TOILE = 5
const SABLE = Color("e6bb86")
const VITRE = Color("274265")
const COBALT = Color("194d9f")

func fenetre(p:Vector3,r:Basis,w:float,volets:bool,col:Color):
	var h := .68 if volets else .54
	placage(p+r.z*.048,Vector3(2*w+.13,2*h+.12,.14),BRUN,r)
	placage(p+r.z*.125,Vector3(2*w,2*h,.04),VITRE,r,METAL)
	for s in [-1,1]:
		placage(p+Y*(h+.092)*s+r.z*.114,Vector3(2*w+.37,.137,.26),CRAIE,r,PIERRE)
		if fin:
			placage(p+r.x*(w+.072)*s+r.z*.08,Vector3(.114,2*h,.151),SABLE,r,PIERRE)
			placage(p+r.x*w*.78*s+r.z*.15,Vector3(.13,2*h,.025),Color("e8c99e"),r,TOILE)
		if volets:
			var q:Vector3 = p+r.x*(w+.298)*s+r.z*.18
			placage(q,Vector3(.416,h*2+.12,.098),col,r)
			if fin:
				for i in 11:
					placage(q+Y*(i-5)*.118+r.z*.062,Vector3(.32,.058,.046),col.lightened(.14),r)
				for y in [-.54,.54]:
					placage(q+Y*y+r.z*.084,Vector3(.4,.046,.039),FER,r,METAL)
	placage(p+r.z*.171,Vector3(.066,2*h,.053),TECK,r)
	placage(p+r.z*.171+Y*.153,Vector3(2*w,.06,.053),MIEL,r)

func porte():
	var p := Vector3(0,0,3.6)
	bloc(p+Y*1.064,Vector3(1.34,2.13,.205),BRUN)
	var n := 8 if fin else 1
	for i in n:
		bloc(p+Vector3(((i+.5)/n-.5)*1.17,1.06,.118),Vector3(1.17/n-.009,2.02,.08),CHENE if i%2 else TECK)
	for s in [-1,1]:
		bloc(p+X*.715*s+Y*1.065,Vector3(.176,2.13,.235),CRAIE,Basis.IDENTITY,PIERRE)
	bloc(p+Y*2.16,Vector3(1.62,.16,.29),BRUN,Basis.IDENTITY,PIERRE)
	bloc(p+Y*.06,Vector3(1.6,.12,.49),SABLE,Basis.IDENTITY,PIERRE)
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

func bouquet(p:Vector3,i:int,rose:bool):
	var col := Color("ea2573") if rose else Color("ea3321")
	if not fin:
		for r in [Basis.IDENTITY,Basis(Y,.93),Basis(Y,-.93)]:
			face(p-r.x*.22,p-Y*.21,p+r.x*.22,p+Y*.23,Color("487326"),METAL)
			var centre:Vector3 = p+r.z*.09+Y*.066
			face(centre-r.x*.17,centre-Y*.164,centre+r.x*.17,centre+Y*.158,col,METAL)
		return
	rond(p-Y*.132,p+Y*.124,.16,Color("46823a") if i%2 else Color("708f2b"),6)
	var fleur := p+Vector3(.055*cos(i),.068,.097)
	rond(fleur-Z*.043,fleur+Z*.112,.105,col,6)
	if fin:
		rond(fleur+Z*.112,fleur+Z*.14,.028,BRONZE,5)
		rond(fleur+X*.09-Y*.15,fleur+X*.09-Y*.047,.067,col.lightened(.17),5)

func construire(tour:bool,passage:=false):
	var teinte := Color("ffe9bd") if tour else Color("f1b266")
	var volet := Color("617540") if tour else Color("256584")
	# La loggia est creusée dans l'étage intermédiaire.
	if tour:
		bloc(Y*4.65,Vector3(8,9.3,7),teinte,Basis.IDENTITY,ENDUIT)
	else:
		if passage: voute(teinte)
		else: bloc(Y*1.6,Vector3(8,3.2,7),teinte,Basis.IDENTITY,ENDUIT)
		bloc(Y*4.86-Z*.882,Vector3(8,3.32,5.236),teinte,Basis.IDENTITY,ENDUIT)
		bloc(Y*7.91,Vector3(8,2.78,7),teinte,Basis.IDENTITY,ENDUIT)
		for s in [-1,1]:
			bloc(Vector3(s*3.67,4.86,2.61),Vector3(.66,3.32,1.78),teinte,Basis.IDENTITY,ENDUIT)
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		if i%2: continue # les parties hautes restent enduites
		var l := 8. if i%2==0 else 7.
		var p := r.z*(7.5-l*.5)
		var n := int(l/.67) if fin else 1
		if passage:
			n=0
			bloc(p+X*1.3+Y*.282,Vector3(5.4,.56,.17),CRAIE,r,PIERRE)
		for k in n:
			bloc(p+r.x*((k+.5)*l/n-l*.5)+Y*.282,Vector3(l/n-.008,.56,.17),CRAIE if k%3 else SABLE,r,PIERRE)
		for y in [3.2,6.52,9.27]:
			bloc(p+Y*y,Vector3(l+.25,.153,.29),CRAIE,r,PIERRE)
			if fin: bloc(p+Y*(y-.103),Vector3(l+.18,.061,.192),SABLE,r,PIERRE)
		for s in [-1,1]:
			var q:Vector3 = p+r.x*(l*.5-.135)*s
			var nb := 20 if fin else 1
			if passage and q.x<0: nb=0
			for k in nb:
				bloc(q+Y*(k+.5)*9.26/nb,Vector3(.401,9.26/nb-.009,.129),CRAIE if k%4 else SABLE,r,PIERRE)
			if i==0:
				if passage and s<0: continue
				if not tour or s<0: fenetre(p+r.x*2.39*s+Y*1.63,r,.47,false,volet)
			else:
				for y in [1.65,4.86,7.96]:
					if passage and y<2 and s>0: continue
					fenetre(p+r.x*1.61*s+Y*y,r,.456,false,volet)
	porte()
	for x in ([-1.88,.8] if tour else [-2.46,0.,2.46]):
		fenetre(Vector3(x,7.93,3.5),Basis.IDENTITY,.55,true,volet)
		if tour: fenetre(Vector3(x,4.89,3.5),Basis.IDENTITY,.55,true,volet)
	# Toit à quatre pans. La tuile suit la pente sur chaque versant.
	var sommet := Y*10.86
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		var l := 4.36 if i%2==0 else 3.86
		var p := r.z*(8.22-l)+Y*9.39
		var a := p-r.x*l
		var b := p+r.x*l
		var c := sommet+X*.5*(1 if i<2 else -1)
		var d := sommet+X*.5*(-1 if i==0 or i==3 else 1)
		if i%2: bouchon(a,b,c,COBALT,6)
		else: face(a,b,c,d,COBALT,TUILE)
		poutre(a,b,.147,CHENE)
		poutre(b,c,.109,BLEU)
	poutre(sommet-X*.5,sommet+X*.5,.135,BLEU)
	if tour: tourelle()
	else: loggia()

func loggia():
	bloc(Vector3(0,3.25,2.57),Vector3(6.7,.1,1.82),SABLE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(0,6.51,2.56),Vector3(6.7,.08,1.89),BRUN)
	for j in 4:
		var p := Vector3((j-1.5)*2.16,3.29,3.34)
		rond(p,p+Y*1.99,.125,CRAIE,10 if fin else 6,PIERRE)
		for h in [.11,1.92]:
			bloc(p+Y*h,Vector3(.406,.21,.407),CRAIE,Basis.IDENTITY,PIERRE)
		if j==3: break
		var a := p+X*1.08+Y*2.02
		fenetre(a-Z*1.61-Y*.69,Basis.IDENTITY,.47,true,Color("34607a"))
		var n := 12 if fin else 6
		for k in n:
			var u := a+Vector3(cos(PI*k/n),sin(PI*k/n),0)*.966
			var v := a+Vector3(cos(PI*(k+1)/n),sin(PI*(k+1)/n),0)*.966
			face(v+Z*.13,u+Z*.13,Vector3(u.x,6.53,3.47),Vector3(v.x,6.53,3.47),Color("ebb069"),ENDUIT)
			poutre(u+Z*.16,v+Z*.16,.162,CRAIE,0.,PIERRE)
		for s in [-1,1]:
			bloc(a+X*1.034*s+Y*.598,Vector3(.102,1.201,.28),CRAIE,Basis.IDENTITY,PIERRE)
		bloc(p+X*1.08+Y*.79,Vector3(2.16,.116,.22),CRAIE,Basis.IDENTITY,PIERRE)
		for k in 6:
			var pilier := p+X*(.306+k*.31)
			rond(pilier,pilier+Y*.75,.052,CRAIE,5,PIERRE)
			if fin: rond(pilier+Y*.17,pilier+Y*.338,.092,CRAIE,6,PIERRE)
		var pot := p+X*1.08-Z*.43
		rond(pot,pot+Y*.594,.266,CHENE)
		rond(pot+Y*.505,pot+Y*.633,.308,TECK)
		for k in (6 if fin else 3):
			bouquet(pot+Vector3(.27*cos(k),.82+.151*sin(k*2),.23*sin(k)),k,j!=1)

func tourelle():
	var p := Vector3(3.2,0,3.04)
	# Consoles et bagues de l'oriel octogonal.
	for k in 5:
		rond(p+Y*(3.25+k*.196),p+Y*(3.46+k*.196),.64+k*.15,CRAIE if k%2 else SABLE,8,PIERRE)
	rond(p+Y*4.21,p+Y*11.57,1.176,Color("ffe7bf"),8,ENDUIT)
	for h in [4.23,6.52,9.28,11.57]:
		rond(p+Y*(h-.083),p+Y*(h+.083),1.268,CRAIE,8,PIERRE)
	var pointe := p+Y*13.39
	for i in 8:
		var r := Basis(Y,(i+.5)*PI*.25)
		var a := p+Y*11.66+r.z*1.287
		var b := a-r.x*.533
		var c := a+r.x*.533
		bouchon(b,c,pointe,COBALT,TUILE if i in [0,3,4,7] else 6)
		poutre(b,pointe,.077,BLEU)
		poutre(b,c,.096,TECK)
		if i in [0,1,7,2,6]:
			for h in [5.36,7.94,10.43]:
				if h<9 and i in [2,6]: continue
				var q:Vector3 = p+r.z*1.102+Y*h
				placage(q,Vector3(.472,1.15,.087),BRUN,r)
				placage(q+r.z*.058,Vector3(.375,1.04,.051),VITRE,r,METAL)
				placage(q+r.z*.093,Vector3(.048,1.08,.04),MIEL,r)
				placage(q+r.z*.093+Y*.133,Vector3(.41,.049,.044),MIEL,r)
				placage(q-Y*.61,Vector3(.681,.116,.27),CRAIE,r,PIERRE)
				if fin:
					for k in 6:
						var u := q+Y*.55+r.x*.244*cos(k*PI/6)+Y*.244*sin(k*PI/6)
						var v := q+Y*.55+r.x*.244*cos((k+1)*PI/6)+Y*.244*sin((k+1)*PI/6)
						poutre(u,v,.107,SABLE,0.,PIERRE)
						bouchon(q+Y*.54,u,v,VITRE,METAL)
	rond(pointe-Y*.06,pointe+Y*.231,.095,BRONZE)
	var pied := Vector3(-3.48,0,3.73)
	var dernier := pied
	for i in range(0,53,1 if fin else 2):
		var q := pied+Vector3(.126*sin(i*.46)+maxf(0,i-39)*.242,minf(9.08,i*.237)+.07*sin(i),.064*cos(i))
		if i>0: poutre(dernier,q,.082,BRUN)
		dernier=q
		if i>5:
			bouquet(q,i,true)
			if fin and i>15: bouquet(q+Vector3(.254*sin(i*2),.076,.125),i+2,true)

# Au-delà de 26 m, conserver seulement la face extérieure de chaque détail de fenêtre.
func placage(p:Vector3,t:Vector3,col:Color,r:Basis,style:=BOIS):
	if fin:
		bloc(p,t,col,r,style)
		return
	var u := r.x*t.x*.5
	var v := Y*t.y*.5
	var a := p+r.z*t.z*.5
	face(a-u-v,a+u-v,a+u+v,a-u+v,col,style)

func voute(teinte:Color):
	bloc(Vector3(-3.9,1.6,0),Vector3(.2,3.2,7),teinte,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(1.3,1.6,0),Vector3(5.4,3.2,7),teinte,Basis.IDENTITY,ENDUIT)
	var o:=Vector3(-2.6,1.84,0)
	var n:=16 if fin else 8
	for i in n:
		var a:=o+Vector3(1.2*cos(PI*i/n),.96*sin(PI*i/n),0)
		var b:=o+Vector3(1.2*cos(PI*(i+1)/n),.96*sin(PI*(i+1)/n),0)
		var z:=Z*3.5
		face(a+z,b+z,b-z,a-z,SABLE,PIERRE)
		for s in [-1,1]:
			var u:Vector3=(b if s>0 else a)+z*s
			var v:Vector3=(a if s>0 else b)+z*s
			face(u,v,Vector3(v.x,3.2,v.z),Vector3(u.x,3.2,u.z),teinte,ENDUIT)
			poutre(u,v,.17,CRAIE if i%3 else SABLE,0.,PIERRE)
	for x in [-3.8,-1.4]:
		for z in [-3.5,3.5]:
			bloc(Vector3(x,.92,z),Vector3(.17,1.84,.26),CRAIE,Basis.IDENTITY,PIERRE)
	var p:=o+Y*.56
	rond(p+Y*.1,p+Y*.41,.023,FER,6)
	rond(p-Y*.14,p+Y*.14,.12,Color("ffdc73"),8)
	for s in [-1,1]:
		rond(p+Y*.14*s,p+Y*.19*s,.157,FER,8)
