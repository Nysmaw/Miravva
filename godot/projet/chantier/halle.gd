@tool
extends "res://chantier/atelier.gd"
const FERMES=[-7.5,-3.75,0.,3.75,7.5]

func construire():
	for s in [-1,1]:
		var angle:float=s*atan2(3.,5.5)
		var rot:=Basis(X,angle)
		bloc(Vector3(0,7.35,2.75*s),Vector3(16,.24,6.13),BLEU,rot,TUILE)
		bloc(Vector3(0,5.77,5.32*s),Vector3(16,.32,.27),CHENE)
		bloc(Vector3(0,5.64,5.45*s),Vector3(16,.085,.085),BRONZE)
		if fin:
			for i in 25:
				var p:=Vector3(-7.8+.65*i,7.15,2.77*s)
				bloc(p,Vector3(.135,.19,6.08),TECK,rot)
			for i in 10:
				bloc(Vector3(0,8.9-.298*i,s*(.1+.548*i)),Vector3(16.,.095,.105),Color("2670dc"),rot)
		for x in [-7.85,7.85]:
			bloc(Vector3(x,7.24,2.75*s),Vector3(.26,.39,6.05),TECK,rot)
			bloc(Vector3(x,7.45,2.75*s),Vector3(.29,.08,6.05),BRONZE,rot)
	rond(Vector3(-8,8.83,0),Vector3(8,8.83,0),.17,BLEU,12)
	for x in FERMES:
		ferme(x)
	# Bardage abrité à claire-voie sur les deux faces fermées.
	for s in [0,1]:
		var rot:=Basis(Y,PI*.5*s)
		var centre:=Vector3(0,0,-5.02) if s==0 else Vector3(-7.54,0,0)
		var l:=15. if s==0 else 10.
		bloc(centre+Y*.42,Vector3(l,.84,.42),CRAIE,rot,PIERRE)
		var n:=15 if fin else 4
		for i in n:
			bloc(centre+Y*(.84+(i+.5)*4.7/n),Vector3(l,4.7/n-.018,.13),TECK.lerp(CHENE,(i%3)*.22),rot)
		for i in int(l/2.5):
			var p:=centre+rot.x*(-l*.5+1.25+2.5*i)+Y*3.13
			bloc(p,Vector3(.14,5.1,.3),BRUN,rot)
			if fin:
				poutre(p-rot.x*1.14-Y*2.03,p+rot.x*1.14+Y*2.03,.19,CHENE)
	coque()
	berceau(-.4,-1.95,false)
	berceau(-1.5,2.63,true)
	etabli()

func ferme(x:float):
	bloc(Vector3(x,5.59,0),Vector3(.33,.37,10.55),CHENE)
	bloc(Vector3(x,7.07,0),Vector3(.32,3.12,.32),TECK)
	for s in [-1,1]:
		var p:=Vector3(x,0,5*s)
		bloc(p+Y*.47,Vector3(.69,.94,.69),CRAIE,Basis.IDENTITY,PIERRE)
		bloc(p+Y*.97,Vector3(.82,.17,.82),Color("ecc087"),Basis.IDENTITY,PIERRE)
		bloc(p+Y*3.38,Vector3(.42,4.83,.42),TECK)
		poutre(p+Y*3.99,p+Y*5.58-Z*1.62*s,.29,CHENE)
		poutre(p+Y*5.7,Vector3(x,8.48,0),.32,CHENE)
		poutre(Vector3(x,5.64,0),Vector3(x,7.08,2.52*s),.22,TECK)
		if not fin: continue
		bloc(p+Y*.13,Vector3(.81,.26,.81),Color("d89c65"),Basis.IDENTITY,PIERRE)
		for h in [1.18,1.41,4.84,5.33]:
			bloc(p+Y*h,Vector3(.47,.115,.47),FER,Basis.IDENTITY,METAL)
			rond(p+Y*h+Z*.22,p+Y*h+Z*.27,.045,BRONZE)
		for sens in [-1,1]:
			if absf(x+sens*1.24)<7.6:
				poutre(p+Y*4.11,p+Y*5.56+X*sens*1.24,.23,CHENE)
	if fin and x>7.:
		anneau(Vector3(7.84,6.54,0),X,.69,.095,BRONZE,24)
		rond(Vector3(x,6.54,0),Vector3(7.92,6.54,0),.19,BRONZE)

# Couples transversaux. Les virures suivent le même galbe, interrompu à mi-hauteur.
func carene(t:float,u:float,s:int)->Vector3:
	var largeur:float=1.57*(1.-.84*pow(abs(t),2.25))*(1.-.115*t)
	return Vector3(-.4+4.5*t, .74+1.83*u+(.52+.28*t)*t*t,-1.95+s*largeur*sin(u*1.43))

func coque():
	var nb:=18 if fin else 9
	var rangs:=10 if fin else 4
	for i in nb+1:
		var t:=2.*i/nb-1.
		for s in [-1,1]:
			for k in rangs/2:
				var u:=float(2*k)/rangs
				poutre(carene(t,u,s),carene(t,u+2./rangs,s),.112 if fin else .15,MIEL)
			if i==nb:continue
			var suivant:=t+2./nb
			for k in rangs/2:
				var u:=(k+.5)/rangs
				var a:Vector3=carene(t,u,s)+Z*s*.08
				var b:Vector3=carene(suivant,u,s)+Z*s*.08
				var h:=carene(t,u+.5/rangs,s)-carene(t,u-.5/rangs,s)
				var j:=carene(suivant,u+.5/rangs,s)-carene(suivant,u-.5/rangs,s)
				var col:=TECK.lerp(MIEL,.19*(k%3))
				face(a-h*.48,b-j*.48,b+j*.48,a+h*.48,col)
				face(b-j*.48,a-h*.48,a+h*.48,b+j*.48,col)
			for u in [.5,1.]:
				var a:Vector3=carene(t,u,s)
				var b:Vector3=carene(suivant,u,s)
				poutre(a,b,.145,BRUN)
				if fin and u==1.:
					poutre(a+Y*.075,b+Y*.075,.064,BRONZE)
		if i<nb:
			poutre(carene(t,0,1),carene(t+2./nb,0,1),.2,BRUN)
		if i%4==1:
			poutre(carene(t,.72,-1),carene(t,.72,1),.1,CHENE)
	for s in [-1,1]:
		var a:Vector3=carene(s,0,1)
		poutre(a,a+Y*2.19,.22,BRUN)
		for k in range(1,6):
			poutre(carene(s,k*.16,1),carene(s,k*.16,-1),.28,TECK)

func berceau(x:float,z:float,vide:bool):
	var col:=Color("856348") if vide else CHENE
	var p:=Vector3(x,0,z)
	for s in [-1,1]:
		bloc(p+Y*.14+Z*.88*s,Vector3(8.22,.28,.24),col)
	for i in [-3,-1,1,3]:
		var a:Vector3=p+X*i
		bloc(a+Y*.36,Vector3(.28,.2,2.45),col)
		bloc(a+Y*.54,Vector3(.27,.2,.39),BRUN)
		for s in [-1,1]:
			poutre(a+Z*s*1.1+Y*.4,a+Z*s*.76+Y*1.12,.18,col)
			if fin: bloc(a+Z*.76*s+Y*1.13,Vector3(.31,.14,.31),FER,Basis.IDENTITY,METAL)
	if vide and fin:
		# Dépôts de sciure au pied des traverses.
		for i in 56:
			var a:=p+Vector3(sin(8.8*i)*3.47,.012,.67*cos(3.21*i))
			bloc(a,Vector3(.028+.014*(i%6),.007,.032),Color("b29a7e"),Basis(Y,i*1.72),POUSSIERE)
		for i in 4:
			anneau(p+Vector3(.9,.48+.055*i,.27),Y,.38-.012*i,.069,Color("947552"))
		poutre(p+Vector3(1,.53,.58),p+Vector3(1.7,.05,1.44),.05,CABLE)
		lanterne(p+Vector3(3,.47,.03))

func lanterne(p:Vector3):
	rond(p,p+Y*.07,.18,FER)
	rond(p+Y*.07,p+Y*.39,.13,Color("ffcc55"),8,VERRE)
	for x in [-.11,.11]:
		for z in [-.11,.11]:
			bloc(p+Vector3(x,.23,z),Vector3(.027,.37,.027),BRUN)
	rond(p+Y*.38,p+Y*.45,.18,FER)
	rond(p+Y*.45,p+Y*.51,.11,BRONZE)
	anneau(p+Y*.56,Z,.078,.024,FER,10)

func etabli():
	var p:=Vector3(-6.53,0,-1.1)
	bloc(p+Y,Vector3(1.19,.17,3.4),MIEL)
	for s in [-1,1]:
		for t in [-1,1]:
			bloc(p+Vector3(s*.43,.5,t*1.48),Vector3(.15,1,.15),CHENE)
	if fin:
		for i in 3:
			bloc(p+Vector3(.12,1.13+i*.08,-.85),Vector3(.45,.08,1.3),TECK,Basis(Y,.12*i))
		poutre(p+Vector3(.39,1.14,.32),p+Vector3(-.14,1.14,.74),.075,CHENE)
		bloc(p+Vector3(-.14,1.17,.74),Vector3(.29,.16,.17),FER)
