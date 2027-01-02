@tool
extends "res://chantier/atelier.gd"

const ENDUIT = 4
const TOILE = 5
const TUILE_Z = 6
const LIN = Color("fff3d6")
const JADE = Color("126d7c")
const VITRE = Color("294361")
const MARBRE = Color("edc188")
const COBALT = Color("18499e")
const FACADES = [Color("f7ad65"), Color("f88478"), Color("abddc9")]
const VERRES = [Color("29bfc5"), Color("fdb732"), Color("64e2e8")]

func construire(m:int):
	var col:Color = FACADES[m]
	# Creux de la boutique, de la porte et de la galerie.
	var signe := -1 if m==0 else 1
	bloc(Vector3(0,1.67,-.34),Vector3(7,3.34,5.32),col,Basis.IDENTITY,ENDUIT)
	for x in [-3.23,3.23,1.33]:
		bloc(Vector3(x*-signe,1.67,2.65),Vector3(.54,3.34,.7),col,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(0,3.15,2.66),Vector3(7,.42,.68),col,Basis.IDENTITY,ENDUIT)
	var retrait := 1.28 if m==2 else 0.
	bloc(Vector3(0,5,-retrait*.5),Vector3(7,3.34,6-retrait),col,Basis.IDENTITY,ENDUIT)
	if m==2:
		for s in [-1,1]:
			bloc(Vector3(3.28*s,5,2.35),Vector3(.44,3.32,1.3),col,Basis.IDENTITY,ENDUIT)
	for y in [.18,3.31,6.6]:
		bloc(Y*y,Vector3(7.21,.22,6.22),MARBRE,Basis.IDENTITY,PIERRE)
		bloc(Y*(y+.126),Vector3(7.34,.085,6.34),LIN,Basis.IDENTITY,PIERRE)
	for x in [-3.36,3.36]:
		for z in [-2.86,2.86]:
			var n := 15 if fin else 1
			for i in n:
				bloc(Vector3(x,(i+.5)*6.6/n,z),Vector3(.44,6.6/n-.012,.44),CRAIE if i%2 else MARBRE,Basis.IDENTITY,PIERRE)
	for i in range(1,4):
		var r := Basis(Y,i*PI*.5)
		for s in [-1,1]:
			for y in [1.71,4.93]:
				var p:Vector3 = r.z*(3.5 if i%2 else 3.)+r.x*1.35*s+Y*y
				baie(p,r,.48,.53,false)
	porte(Vector3(-2.33*signe,0,3.),col)
	var vitrine := Vector3(.94*signe,0,2.94)
	comptoir(vitrine,m)
	toit(m)
	match m:
		0: epicier(vitrine)
		1: drapier(vitrine)
		2: verrier(vitrine)

func arc(p:Vector3,r:Basis,rayon:float,h:float,e:float,col:Color,profondeur:=.19):
	var n := 15 if fin else 8
	for i in n:
		var t := PI*(i+.5)/n
		var point := p+r.x*rayon*cos(t)+Y*h*sin(t)
		var tangente := Vector2(-rayon*sin(t),h*cos(t))
		bloc(point,Vector3(tangente.length()*PI/n+e*.08,e,profondeur),col,r*Basis(Z,tangente.angle()),PIERRE)

func baie(p:Vector3,r:Basis,w:float,h:float,volets:bool):
	if not fin:
		bloc(p+r.z*.04,Vector3(2*w,2*h,.105),VITRE,r,METAL)
		rond(p+Y*h,p+Y*h+r.z*.09,w,VITRE,8,METAL)
		bloc(p-Y*h+r.z*.13,Vector3(2*w+.29,.144,.29),LIN,r,PIERRE)
		bloc(p+r.z*.133+Y*w*.5,Vector3(.061,h*2+w,.05),MIEL,r)
		if volets:
			for s in [-1,1]:
				bloc(p+r.x*(w+.29)*s+r.z*.1,Vector3(.46,2*h+.28,.097),JADE,r)
		return
	var haut := p+Y*h
	bloc(p+r.z*.04,Vector3(2*w,2*h,.105),VITRE,r,METAL)
	rond(haut,haut+r.z*.09,w,VITRE,14,METAL)
	arc(haut+r.z*.1,r,w,w,.116,CRAIE)
	for s in [-1,1]:
		var q:Vector3 = p+r.x*w*s+r.z*.1
		bloc(q,Vector3(.127,2*h,.18),CRAIE,r,PIERRE)
		if volets:
			var v:Vector3 = q+r.x*.29*s
			bloc(v,Vector3(.46,2*h+.28,.097),JADE,r)
			if fin:
				for i in 9:
					bloc(v+Y*(i-4)*.16+r.z*.05,Vector3(.4,.055,.036),Color("34888b"),r)
	bloc(p-Y*h+r.z*.13,Vector3(2*w+.29,.144,.29),LIN,r,PIERRE)
	bloc(p+r.z*.133+Y*w*.5,Vector3(.061,h*2+w,.05),MIEL,r)
	bloc(haut+r.z*.13,Vector3(2*w,.065,.06),TECK,r)

# Compléter la façade entre les claveaux et le bandeau de l’étage.
func ecoincons(p:Vector3,w:float,h:float,plafond:float,col:Color):
	var n := 12 if fin else 6
	var a := p-X*w
	for i in range(1,n+1):
		var angle := PI*i/n
		var b := p-X*w*cos(angle)+Y*h*sin(angle)
		face(a,b,Vector3(b.x,plafond,b.z),Vector3(a.x,plafond,a.z),col,ENDUIT)
		a=b

func porte(p:Vector3,col:Color):
	ecoincons(p+Y*1.93,.755,.73,3.23,col)
	bloc(p+Y*1.52-Z*.38,Vector3(1.6,3,.68),BRUN)
	for i in 9:
		var x := (i-4)*.14
		var h := 1.93+sqrt(.41-x*x)
		bloc(p+Vector3(x,h*.5,.014),Vector3(.135,h,.12),TECK if i%2 else CHENE)
	arc(p+Y*1.93,Basis.IDENTITY,.71,.72,.21,CRAIE,.31)
	for s in [-1,1]:
		bloc(p+X*.71*s+Y*.98,Vector3(.2,1.96,.28),CRAIE,Basis.IDENTITY,PIERRE)
		bloc(p+X*.71*s+Y*1.94,Vector3(.32,.14,.37),LIN,Basis.IDENTITY,PIERRE)
	bloc(p+Y*.2+Z*.13,Vector3(1.53,.39,.35),MARBRE,Basis.IDENTITY,PIERRE)
	bloc(p+Y*1.91+Z*.094,Vector3(1.23,.1,.07),BRUN)
	if fin:
		anneau(p+Vector3(.31,1.13,.14),Z,.107,.033,BRONZE,12)
		for h in [.66,1.7]:
			bloc(p+Vector3(-.44,h,.1),Vector3(.32,.074,.053),FER)

func comptoir(p:Vector3,m:int):
	bloc(p+Vector3(0,1.68,-.58),Vector3(4.28,2.88,.12),VITRE if m==2 else BRUN)
	bloc(p+Y*.59,Vector3(4.14,.65,.36),CHENE)
	for i in 6:
		bloc(p+Vector3((i-2.5)*.665,.61,.189),Vector3(.58,.42,.06),TECK)
	bloc(p+Y*.94,Vector3(4.28,.135,.58),MIEL)
	for s in [-1,1]:
		bloc(p+X*2.045*s+Y*1.65,Vector3(.18,2.76,.29),CHENE)
	if m:
		ecoincons(p+Vector3(0,1.94,.06),2.095,1.04,3.24,FACADES[m])
		arc(p+Y*1.94,Basis.IDENTITY,2.09,1.04,.23,CRAIE,.42)
		for s in [-1,1]:
			bloc(p+X*2.09*s+Y*1.05,Vector3(.24,1.88,.42),CRAIE,Basis.IDENTITY,PIERRE)
			bloc(p+X*2.09*s+Y*1.94,Vector3(.4,.14,.47),LIN,Basis.IDENTITY,PIERRE)
	if m!=1:
		bloc(p+Y*1.71,Vector3(4.1,.09,.46),MIEL)
		for s in [-1,1]:
			bloc(p+X*.68*s+Y*1.76,Vector3(.09,1.64,.26),CHENE)

func toit(m:int):
	var r := Basis(Y,-PI*.5 if m==1 else 0.)
	var l := 6.84 if m==1 else 7.84
	var d := 3.92 if m==1 else 3.42
	var h:float = [1.65,2.34,1.98][m]
	var sommet := Y*(6.73+h)
	var base := Y*6.73
	for s in [-1,1]:
		var q:Vector3 = r.x*s
		if m==2:
			# Quatre pans. La ligne de faîtage ne mesure qu'un mètre.
			var a:Vector3 = base+q*3.92+Z*d
			var b:Vector3 = base+q*3.92-Z*d
			var c := sommet+q*.5
			if s==1: bouchon(a,b,c,COBALT,TUILE_Z)
			else: bouchon(b,a,c,COBALT,TUILE_Z)
			for bout in [a,b]: rond(c,bout,.105,COBALT,8)
			var u:Vector3 = X*s
			var v:Vector3 = base+Z*d*s
			face(v-u*3.92,v+u*3.92,sommet+u*.5,sommet-u*.5,COBALT,TUILE)
			bloc(base+Z*s*d,Vector3(7.88,.21,.17),TECK)
			bloc(base+q*3.92,Vector3(.17,.21,6.9),TECK)
		else:
			var rot := r*Basis(X,s*atan2(h,d))
			var milieu:Vector3 = base+Y*h*.5+r.z*s*d*.5
			bloc(milieu,Vector3(l,.17,Vector2(d,h).length()),COBALT,rot,TUILE_Z if m==1 else TUILE)
			bloc(base+r.z*s*d,Vector3(l,.205,.17),TECK,r)
			var pied := base+q*(l*.5-.47)-Y*.14
			var gauche := pied-r.z*(d-.18)
			var droite := pied+r.z*(d-.18)
			bouchon(gauche,pied+Y*h,droite,FACADES[m],ENDUIT)
			bouchon(droite,pied+Y*h,gauche,FACADES[m],ENDUIT)
			for t in [-1,1]:
				var bout := q*l*.5
				# Le rampant mitoyen de l’Épicier rejoint les tuiles du Drapier.
				if m!=0 or s!=1:
					poutre(sommet+bout,base+bout+r.z*d*t,.19,CRAIE)
		if fin:
			for i in 11:
				bloc(base+X*(i-5)*.672+Z*3.21*s-Y*.24,Vector3(.14,.25,.51),CHENE)
	var demi := .5 if m==2 else l*.5
	rond(sommet-r.x*demi,sommet+r.x*demi,.135,COBALT,10)

func bouquet(p:Vector3,i:int,rose:bool):
	var vert := Color("43762b") if i%2 else Color("70a532")
	rond(p-Y*.105,p+Y*.1,.205,vert,6)
	if fin or i%2==0:
		var q := p+Vector3(.06*sin(i),.113,.105)
		rond(q-Z*.056,q+Z*.09,.114,Color("f13073") if rose else Color("f44624"),6)
		if fin: rond(q+Z*.09,q+Z*.103,.035,Color("ffcd48"),5)

func epicier(p:Vector3):
	for s in [-1,1]:
		baie(Vector3(1.62*s,4.76,3),Basis.IDENTITY,.69,.74,true)
		var bac := Vector3(1.62*s,3.98,3.32)
		bloc(bac,Vector3(2.46,.37,.53),TECK)
		bloc(bac+Y*.19,Vector3(2.54,.074,.59),MIEL)
		for j in range(0,9,1 if fin else 2):
			bouquet(bac+Vector3((j-4)*.26,.28+.06*sin(j),.13),j,false)
			if fin: bloc(bac+Vector3((j-4)*.26,0,.27),Vector3(.12,.12,.038),BRUN,Basis(Z,.785))
	for i in 13:
		var col := LIN if i%2 else BLEU
		var point := p+X*((i-6)*.344)
		bloc(point+Vector3(0,2.786,.588),Vector3(.345,.061,1.35),col,Basis(X,.38),TOILE)
		bloc(point+Vector3(0,2.44,1.21),Vector3(.344,.21,.066),col,Basis.IDENTITY,TOILE)
		rond(point+Vector3(0,2.35,1.18),point+Vector3(0,2.35,1.25),.168,col,10,TOILE)
	for i in range(0,9,1 if fin else 2):
		for j in 2:
			var q := p+Vector3((i-4)*.435,1.01+.75*j,-.051)
			if i<3 and not j:
				for k in 3:
					var f := q+Vector3((k-1)*.142,.125+.183*(k%2),.098)
					rond(f-Z*.08,f+Z*.09,.133,Color("ff9015"),8)
			else:
				var col:Color = [BRONZE,Color("cb4624"),Color("e9b738"),Color("9fa448")][(i+j)%4]
				rond(q,q+Y*.429,.15,col,8)
				if fin:
					rond(q+Y*.429,q+Y*.494,.125,MIEL)
					bloc(q+Vector3(0,.23,.15),Vector3(.173,.121,.02),CRAIE)

func drapier(p:Vector3):
	# Fronton découpé en courbes, souligné de pierre.
	var profil := [Vector2(0,9.45),Vector2(.44,8.85),Vector2(.88,8.5),Vector2(1.52,8.26),Vector2(1.91,8.19),Vector2(2.22,7.63),Vector2(2.79,7.24),Vector2(3.49,7.)]
	for s in [-1,1]:
		var a := Vector3(0,9.45,3.51)
		for i in range(1,profil.size()):
			var b := Vector3(s*profil[i].x,profil[i].y,3.51)
			var u := Vector3(a.x,6.65,a.z)
			var v := Vector3(b.x,6.65,b.z)
			if s==1: face(u,v,b,a,FACADES[1],ENDUIT)
			else: face(v,u,a,b,FACADES[1],ENDUIT)
			poutre(a,b,.22,LIN,0,PIERRE)
			poutre(a-Y*.19,b-Y*.19,.093,MARBRE,0,PIERRE)
			if i==4 or i==7: fleuron(b)
			a=b
		baie(Vector3(.79*s,5.17,3),Basis.IDENTITY,.693,.86,false)
		poutre(Vector3(.12*s,6.15,3.23),Vector3(.79*s,6.98,3.43),.12,LIN)
		poutre(Vector3(1.47*s,6.15,3.23),Vector3(.79*s,6.98,3.43),.12,LIN)
		bloc(Vector3(s*1.56,3.78,3.3),Vector3(.25,.55,.53),MARBRE)
	bloc(Vector3(0,6.69,3.26),Vector3(7,.22,.59),CRAIE,Basis.IDENTITY,PIERRE)
	fleuron(Vector3(0,9.45,3.51))
	var oeil := Vector3(0,7.76,3.56)
	rond(oeil,oeil+Z*.065,.335,VITRE,16)
	anneau(oeil+Z*.074,Z,.334,.095,LIN)
	bloc(Vector3(0,4.03,3.39),Vector3(3.86,.18,.96),CRAIE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(0,4.98,3.81),Vector3(3.79,.084,.085),FER)
	for i in 11:
		var q := Vector3((i-5)*.37,4.53,3.81)
		bloc(q,Vector3(.05,.91,.05),FER)
		if fin and i<10:
			anneau(q+X*.185,Z,.175,.038,FER,10)
			bloc(q+X*.185+Y*.302,Vector3(.129,.129,.054),BRONZE,Basis(Z,.785))
	for s in [-1,1]:
		bloc(Vector3(1.85*s,4.98,3.41),Vector3(.07,.08,.84),FER)
	for s in [-1,1]:
		bloc(Vector3(1.85*s,4.52,3.04),Vector3(.052,.95,.053),FER)
	for i in 8:
		var q := p+Vector3((i-3.5)*.45,1.01,-.14)
		var t := Vector3((i-3.5)*.056,1.62-.043*pow(i-3.5,2),0)
		var col:Color = [Color("354795"),Color("3982ba"),Color("692f78"),BRONZE,Color("ffb821"),Color("ab2735"),Color("e34b40"),Color("8b213d")][i]
		rond(q,q+t,.215,col,10,TOILE)
		if fin:
			for u in [.13,.79,.84]:
				rond(q+t*u,q+t*(u+.025),.224,CRAIE,10)

func fleuron(p:Vector3):
	bloc(p+Y*.125,Vector3(.33,.25,.33),CRAIE,Basis.IDENTITY,PIERRE)
	rond(p+Y*.25,p+Y*.46,.11,MARBRE,8)
	bloc(p+Y*.5,Vector3(.175,.175,.175),LIN,Basis(Z,.785),PIERRE)

func verrier(p:Vector3):
	for i in 4:
		var a := Vector3((i-1.5)*2.045,3.42,2.99)
		rond(a,a+Y*2.13,.14,CRAIE,10)
		for h in [.14,2.06]:
			bloc(a+Y*h,Vector3(.434,.25,.443),LIN,Basis.IDENTITY,PIERRE)
		if i<3:
			var milieu := a+X*1.0225
			ecoincons(milieu+Y*2.1,1.026,.95,6.61,FACADES[2])
			arc(milieu+Y*2.1,Basis.IDENTITY,1.014,.95,.196,CRAIE,.331)
			baie(milieu+Y*1.38-Z*1.27,Basis.IDENTITY,.57,.72,false)
			for k in 5:
				var b := milieu+X*((k-2)*.38)
				rond(b,b+Y*.73,.084,LIN,7)
				if fin: rond(b+Y*.23,b+Y*.45,.129,MARBRE,7)
	bloc(Vector3(0,4.19,3),Vector3(6.32,.142,.4),CRAIE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(0,6.46,3),Vector3(6.5,.28,.36),CRAIE,Basis.IDENTITY,PIERRE)
	for i in range(0,9,1 if fin else 2):
		for j in 2:
			var q := p+Vector3((i-4)*.43,1.01+.75*j,-.07)
			var h := .37+.11*cos(i*4+j)
			var col:Color = VERRES[(i+j*2)%3]
			rond(q,q+Y*h,.132,col,9)
			rond(q+Y*h,q+Y*(h+.17),.057,col,8)
			if fin:
				rond(q+Y*(h+.14),q+Y*(h+.18),.079,LIN,8)
				bloc(q+Vector3(-.052,h*.56,.129),Vector3(.024,h*.55,.017),LIN)
	var lampe := Vector3(-3.17,2.56,3.53)
	poutre(lampe+Y*.47-Z*.55,lampe+Y*.47,.065,FER)
	poutre(lampe+Y*.47,lampe,.052,FER)
	rond(lampe-Y*.19,lampe+Y*.19,.141,Color("45b9d1"),6)
	for s in [-1,1]:
		var a:Vector3 = lampe+Y*.21*s
		rond(a,a+Y*.06,.186,FER,6)
	for i in (31 if fin else 15):
		var t := i/(30. if fin else 14.)
		var q := Vector3(3.18-1.37*t*t+.22*sin(t*34),1.68+3.51*t,3.35+.16*sin(t*21))
		bouquet(q,i,true)
		if fin or i%2==0: bouquet(q+Vector3(.24,.08,.11),i,true)
