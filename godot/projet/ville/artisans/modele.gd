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

func porte(x:float):
	var p := Vector3(x,0,3.6)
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

# Au-delà de 23 m, conserver seulement la face extérieure de chaque détail de fenêtre.
func placage(p:Vector3,t:Vector3,col:Color,r:Basis,style:=BOIS):
	if fin:
		bloc(p,t,col,r,style)
		return
	var u := r.x*t.x*.5
	var v := Y*t.y*.5
	var a := p+r.z*t.z*.5
	face(a-u-v,a+u-v,a+u+v,a-u+v,col,style)

const LIN = Color("fff1cb")
const INDIGO = Color("174287")
const TERRE = Color("c25b31")
const VOILIER = 0
const TONNELIER = 1
const CERAMISTE = 2

func construire(metier:int):
	var chaux:Color = [LIN,Color("ef925a"),Color("b8dfc7")][metier]
	var sens := -1. if metier==TONNELIER else 1.
	# La devanture est en retrait de 1,53 m, derrière les jambages.
	bloc(Vector3(0,1.56,-.765),Vector3(6,3.12,5.47),chaux,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(0,4.71,0),Vector3(6,3.18,7),chaux,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(1.95*sens,1.56,2.735),Vector3(2.1,3.12,1.53),chaux,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(-2.78*sens,1.56,2.735),Vector3(.44,3.12,1.53),chaux,Basis.IDENTITY,ENDUIT)
	bloc(Vector3(-.83*sens,1.49,2),Vector3(3.47,2.98,.12),Color("54352c"))
	bloc(Vector3(-.83*sens,.052,2.75),Vector3(3.47,.104,1.5),SABLE,Basis.IDENTITY,PIERRE)
	bloc(Vector3(-.83*sens,2.985,2.735),Vector3(3.47,.27,1.53),CHENE)
	porte(1.92*sens)
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		var l := 6. if i%2==0 else 7.
		var p := r.z*(6.5-l*.5)
		for s in [-1,1]:
			var q:Vector3 = p+r.x*(l*.5-.125)*s
			if metier==TONNELIER:
				bloc(q+Y*3.15,Vector3(.29,6.3,.24),CHENE,r)
			else:
				var count := 14 if fin else 1
				for k in count:
					bloc(q+Y*(k+.5)*6.3/count,Vector3(.34,6.3/count-.009,.167),SABLE if k%4==0 else CRAIE,r,PIERRE)
			if i:
				for h in [1.58,4.69]:
					fenetre(p+Y*h+r.x*s*1.41,r,.42,false,INDIGO)
		if i: bloc(p+Y*.29,Vector3(l,.58,.14),SABLE,r,PIERRE)
		for y in [3.13,6.29]:
			bloc(p+Y*y,Vector3(l+.22,.187,.246),CHENE if metier==TONNELIER else CRAIE,r,PIERRE)
			if fin: bloc(p+Y*(y-.128),Vector3(l+.18,.073,.185),SABLE,r,PIERRE)
	match metier:
		VOILIER:
			toit(true,chaux)
			voilier()
		TONNELIER:
			toit(false,chaux)
			tonnelier()
		CERAMISTE:
			ceramiste()

func toit(pignon:bool,col:Color):
	var r := Basis(Y,-PI/2 if pignon else 0.)
	var l := 7.72 if pignon else 6.78
	var d := 3.38 if pignon else 3.86
	var h := 2.37 if pignon else 1.94
	var sommet := Y*(6.31+h)
	for s in [-1,1]:
		var pente := r*Basis(X,s*atan2(h,d))
		bloc(sommet+pente.z*s*Vector2(d,h).length()*.5,Vector3(l,.14,Vector2(d,h).length()),COBALT,pente,6 if pignon else TUILE)
		bloc(r.z*(s*(d-.09))+Y*6.26,Vector3(l,.19,.175),CHENE,r)
		var q:Vector3 = r.x*(l*.5-.36)*s
		var b := q+Y*6.31
		var v:Vector3 = r.z*(d-.355)*s
		bouchon(b-v,q+sommet,b+v,col,ENDUIT)
		for t in [-1,1]:
			var bout:Vector3 = r.x*(l*.5-.03)*s
			poutre(bout+sommet,bout+Y*6.31+r.z*t*d,.17,TECK)
		for k in range(-2,3):
			var pied:Vector3 = b+r.x*s*.056+r.z*k*1.08
			poutre(pied,pied+Y*h*(1.-absf(k*1.08/d)),.14,CHENE)
	rond(sommet-r.x*l*.51,sommet+r.x*l*.51,.135,BLEU,8)

func fleurs(x:float,y:float,largeur:float):
	bloc(Vector3(x,y,3.81),Vector3(largeur,.218,.36),TECK)
	var n := ceili(largeur/.238)
	for i in n:
		bouquet(Vector3(x+(i-(n-1)*.5)*.24,y+.182+.04*sin(i),3.93),i,true)

func voilier():
	fenetre(Vector3(0,4.79,3.5),Basis.IDENTITY,.76,true,Color("208c89"))
	fleurs(0,4.,1.61)
	var p := Vector3(0,7.54,3.95)
	poutre(p,p+Y*.78,.093,BRUN)
	rond(p-Z*.152,p+Z*.09,.253,CHENE,12)
	rond(p+Z*.09,p+Z*.139,.157,MIEL)
	rond(p+Z*.139,p+Z*.19,.052,FER)
	var a := Vector3(-1.47,6.18,3.89)
	var b := Vector3(-2.92,2.39,4.15)
	var c := Vector3(-1.32,3.56,3.88)
	var ventre := (a+b+c)/3.+Z*.211
	for paire in [[a,b],[b,c],[c,a]]:
		bouchon(paire[0],paire[1],ventre,LIN,TOILE)
		bouchon(paire[1],paire[0],ventre,LIN,TOILE)
		poutre(paire[0],paire[1],.062,CHENE)
		var u:Vector3 = paire[0].lerp(ventre,.128)
		var v:Vector3 = paire[1].lerp(ventre,.128)
		poutre(u+Z*.012,v+Z*.012,.054,Color("177f92"))
	poutre(p-Z*.09,a,.037,CABLE)
	for i in 3:
		var q := Vector3(-1.51,.49+.736*i,2.87)
		bloc(q-Y*.316,Vector3(2.,.11,1.21),TECK)
		rond(q-X*.861,q+X*.841,.289,LIN if i%2==0 else SABLE,12 if fin else 7,TOILE)
		if fin:
			for s in [-1,1]:
				anneau(q+X*s*.597,X,.293,.038,CABLE)
	for i in (4 if fin else 1):
		anneau(Vector3(.203,1.965,2.883+.055*i),Z,.444,.066,CABLE,14 if fin else 8)
	poutre(Vector3(.2,2.37,2.89),Vector3(.2,2.9,2.89),.079,TECK)
	for k in (6 if fin else 2):
		rond(Y*(.12+k*.082)+Vector3(.18,0,2.95),Y*(.205+k*.082)+Vector3(.18,0,2.95),.445,CABLE,10)

func arcade(x:float,largeur:float,h:float,rayon:float):
	var centre := Vector3(x,h,3.43)
	var n := 14 if fin else 7
	for i in n:
		var a := PI*i/n
		var b := PI*(i+1)/n
		var u := centre+Vector3(largeur*cos(a),rayon*sin(a),0)
		var v := centre+Vector3(largeur*cos(b),rayon*sin(b),0)
		face(v,u,Vector3(u.x,3.09,3.43),Vector3(v.x,3.09,3.43),CRAIE,ENDUIT)
		poutre(u+Z*.077,v+Z*.077,.191,CRAIE,0.,PIERRE)
		face(v-Z*.29,u-Z*.29,u,v,SABLE,PIERRE)
	for s in [-1,1]:
		if x>0 and largeur<1. and s==-1: continue # Pilier partagé des deux vitrines.
		var q:Vector3 = centre+X*s*largeur
		bloc(q-Y*h*.5,Vector3(.188,h,.32),CRAIE,Basis.IDENTITY,PIERRE)
		bloc(q,Vector3(.304,.148,.421),SABLE,Basis.IDENTITY,PIERRE)

# Surface de révolution, profil (rayon, hauteur), utilisée pour les douelles et la poterie.
func profil(p:Vector3,points:Array,teintes:Array,n:int,ouvert:=false):
	for i in n:
		var u := Z.rotated(Y,TAU*i/n)
		var v := Z.rotated(Y,TAU*(i+(.91 if ouvert else 1.))/n)
		for j in range(points.size()-1):
			var a:Vector2 = points[j]
			var b:Vector2 = points[j+1]
			var col:Color = teintes[j%teintes.size()]
			if ouvert: col = col.lightened(.053*(i%3))
			var q := p+Y*a.y
			var t := p+Y*b.y
			face(q+u*a.x,q+v*a.x,t+v*b.x,t+u*b.x,col,METAL)
			if ouvert: face(q+v*a.x,q+u*a.x,t+u*b.x,t+v*b.x,BRUN,BOIS)

func tonneau(p:Vector3,ouvert:bool):
	profil(p,[Vector2(.375,0),Vector2(.447,.555),Vector2(.368,1.14)],[TECK],14 if fin else 9,ouvert)
	if not ouvert: rond(p+Y*1.126,p+Y*1.149,.365,MIEL,12,BOIS)
	for y in [.141,.415,.95]:
		if ouvert and y>.3: continue
		var rayon := .463-absf(y-.555)*.131
		rond(p+Y*y,p+Y*(y+.075),rayon,FER,14 if fin else 9)

func tonnelier():
	arcade(.83,1.73,2.04,.799)
	for s in [-1,1]:
		fenetre(Vector3(s*.758,4.783,3.5),Basis.IDENTITY,.565,false,CHENE)
		poutre(Vector3(2.84*s,5.99,3.56),Vector3(1.63*s,4.02,3.56),.17,CHENE)
		poutre(Vector3(s*1.43,3.04,3.58),Vector3(s*1.43,3.327,4.21),.154,CHENE)
		fleurs(s*1.55,4.19,.635)
	for y in [3.38,4.31]:
		bloc(Vector3(0,y,4.237),Vector3(3.41,.112,.128),TECK)
	for i in 15:
		bloc(Vector3((i-7)*.23,3.84,4.226),Vector3(.068,.92,.07),CHENE)
	bloc(Vector3(0,3.345,3.91),Vector3(3.47,.138,.86),CHENE)
	for x in [-.34,.66]:
		tonneau(Vector3(x,.104,2.523),false)
	tonneau(Vector3(.32,.107,3.34),true)
	bloc(Vector3(1.895,1.016,2.89),Vector3(1.188,.141,.87),MIEL)
	for x in [1.459,2.32]:
		for z in [2.598,3.227]: bloc(Vector3(x,.54,z),Vector3(.103,.945,.108),CHENE)
	poutre(Vector3(1.55,1.13,3.08),Vector3(2.,1.13,2.826),.068,TECK)
	bloc(Vector3(2.,1.174,2.826),Vector3(.145,.168,.34),FER)

func vase(p:Vector3,t:float,bleu:bool):
	var col := LIN if bleu else TERRE
	var list := []
	for q in [Vector2(.124,0),Vector2(.218,.24),Vector2(.213,.395),Vector2(.115,.494),Vector2(.135,.562)]:
		list.append(q*t)
	profil(p,list,[col],10 if fin else 7)
	rond(p+Y*.551*t,p+Y*.579*t,.159*t,INDIGO if bleu else MIEL,9)
	if bleu:
		rond(p+Y*.232*t,p+Y*.286*t,.224*t,INDIGO,10)
		if fin:
			for i in 4:
				var r := Basis(Y,(i-1.5)*.705)
				bloc(p+(r.z*.218+Y*.359)*t,Vector3(.073,.073,.018)*t,INDIGO,r*Basis(Z,.785),METAL)

func ceramiste():
	var sommet := Y*7.955
	for i in 4:
		var r := Basis(Y,i*PI*.5)
		var l := 3.36 if i%2==0 else 3.86
		var p := r.z*(7.22-l)+Y*6.38
		var a := p-r.x*l
		var b := p+r.x*l
		var c := sommet+Z*.5*(1 if i==0 or i==3 else -1)
		var d := sommet+Z*.5*(1 if i<2 else -1)
		if i%2: face(a,b,c,d,COBALT,6)
		else: bouchon(a,b,c,COBALT,TUILE)
		poutre(a,b,.136,CHENE)
		poutre(b,c,.103,BLEU)
	poutre(sommet-Z*.5,sommet+Z*.5,.135,BLEU)
	var cheminee := Vector3(1.96,7.53,-1.92)
	bloc(cheminee,Vector3(.628,2.061,.675),TERRE,Basis.IDENTITY,PIERRE)
	for y in [.82,1.032]:
		bloc(cheminee+Y*y,Vector3(.814,.139,.85),CRAIE,Basis.IDENTITY,PIERRE)
	for x in [-1.368,1.368]:
		fenetre(Vector3(x,4.706,3.5),Basis.IDENTITY,.56,true,INDIGO)
		var haut := Vector3(x,5.377,3.675)
		for k in (10 if fin else 5):
			var pas := PI/(10 if fin else 5)
			var u := haut+Vector3(cos(pas*k),sin(pas*k),0)*.567
			var v := haut+Vector3(cos(pas*(k+1)),sin(pas*(k+1)),0)*.567
			bouchon(haut,u,v,VITRE,METAL)
			poutre(u,v,.131,CRAIE,0.,PIERRE)
		poutre(haut+Z*.038,haut+Y*.53+Z*.038,.06,MIEL)
		fleurs(x,3.855,1.234)
	bloc(Vector3(0,3.31,3.611),Vector3(6.14,.381,.137),LIN,Basis.IDENTITY,PIERRE)
	for i in 23:
		var p := Vector3((i-11)*.253,3.31,3.692)
		placage(p,Vector3(.148,.148,.024),INDIGO,Basis(Z,.785),METAL)
	for x in [-1.695,.035]:
		arcade(x,.865,2.047,.821)
		for y in [.58,1.542]:
			bloc(Vector3(x,y,2.89),Vector3(1.63,.127,1.139),TECK)
			for i in 3:
				vase(Vector3(x+(i-1)*.477,y+.066,3.103),.818+.319*((i+int(y))%2),x>0 or i==2)
