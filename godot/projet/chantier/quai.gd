@tool
extends "res://chantier/atelier.gd"

func construire():
	# Râtelier surélevé sur le quai puis plongée au-delà de la lèvre de pierre.
	for i in 16:
		var x:=12.24+i*.48
		var h:=.12+(19.5-x)*.12
		bloc(Vector3(x,h*.5,0),Vector3(.32,h,4.96),CHENE if i%2 else TECK)
	for s in [-1,1]:
		var a:Vector3=Vector3(12.04,1.14,1.28*s)
		var b:Vector3=Vector3(19.72,.21,1.28*s)
		var c:=Vector3(22.7,-1.62,1.28*s)
		poutre(a,b,.28,MIEL)
		poutre(b,c,.28,TECK)
		if fin:
			poutre(a+Y*.15,b+Y*.15,.105,FER)
			poutre(b+Y*.15,c+Y*.15,.105,FER)
			for i in 14:
				var p:=a.lerp(b,(i+.5)/14.)
				bloc(p-Y*.22,Vector3(.22,.15,.57),FER)
			for x in [12.4,19.36]:
				var p:=Vector3(x,0,2.25*s)
				rond(p,p+Y*1.35,.17,CHENE,10)
				rond(p+Y*1.18,p+Y*1.28,.19,FER,10)
	for i in 5:
		var p:=Vector3(19.84+.55*i,-.012-.34*i,0)
		bloc(p,Vector3(.29,.2,3.8),BRUN,Basis(Z,-.55))
	grue()
	for i in 2:
		var p:=Vector3(15.85,0,5.08+i*1.01)
		for j in (6-i*2 if fin else 2):
			bloc(p+Y*(.12+.19*j)+X*(.093*cos(j*4.)),Vector3(4.93,.155,.86),MIEL if j%2 else TECK)
		for dx in [-1.6,1.6]:
			bloc(p+X*dx+Y*.5,Vector3(.105,1.05,.89),BRUN)
	for i in 2:
		tonneau(Vector3(12.48+.86*i,0,4.78))
	if fin:
		for i in 2:
			var p:=Vector3(16.81+.85*i,.06,-4.18)
			for j in 5:
				anneau(p+Y*.085*j,Y,.36,.096,CABLE)
		ancre(Vector3(13.45,0,6.96))

func tonneau(p:Vector3):
	rond(p,p+Y*1.02,.37,CHENE,12,BOIS)
	if not fin:return
	rond(p+Y*.12,p+Y*.9,.4,TECK,12,BOIS)
	for h in [.06,.26,.76,.98]:
		rond(p+Y*(h-.045),p+Y*(h+.045),.421 if h>.1 and h<.9 else .4,FER,12)
	rond(p+Y*1.02,p+Y*1.034,.318,Color("221a25"),12)
	for i in 3:
		bloc(p+Vector3(.09*i,1.-.03*i,.37-i*.025),Vector3(.083,.12+i*.07,.04),Color("241925"))

func ancre(p:Vector3):
	var a:Vector3=p+Y*.12
	anneau(a+Z*.92,Y,.185,.07,FER)
	poutre(a+Z*.76,a-Z*.91,.15,FER)
	bloc(a+Z*.51,Vector3(1.43,.2,.17),CHENE)
	for s in [-1,1]:
		var b:Vector3=a+Vector3(.67*s,0,-.58)
		poutre(a-Z*.87,b,.15,FER)
		poutre(b,b+Vector3(.14*s,0,.39),.16,FER)
		bloc(b+Z*.36+X*.12*s,Vector3(.31,.17,.29),FER,Basis(Y,.66*s))

func grue():
	var p:=Vector3(14.24,0,-5.35)
	var haut:=p+Y*6.92
	var bec:=p+Vector3(3.31,5.97,4.03)
	bloc(p+Y*.24,Vector3(2.42,.48,2.42),CRAIE,Basis.IDENTITY,PIERRE)
	rond(p+Y*.48,p+Y*.72,1.14,FER,12)
	rond(p+Y*.72,haut,.355,TECK,10,BOIS)
	for s in [-1,1]:
		for t in [-1,1]:
			poutre(p+Vector3(.82*s,.71,.82*t),p+Y*3.35,.24,CHENE)
	for h in [.81,3.24,5.75,6.69]:
		rond(p+Y*h,p+Y*(h+.17),.409,FER,10)
	poutre(p+Y*5.87,bec,.36,MIEL)
	poutre(p+Y*2.9,bec.lerp(p+Y*5.87,.17),.286,TECK)
	poutre(haut,bec,.086,FER)
	rond(haut,haut+Y*.16,.41,BRONZE,10)
	var axe:=Vector3(.75,0,-.66)
	for q in [bec,p+Y*6.05]:
		rond(q-axe*.25,q+axe*.25,.325,BRUN,12)
		rond(q-axe*.27,q+axe*.27,.17,BRONZE,12)
	var crochet:=bec-Y*3.15
	poutre(bec,crochet,.068,CABLE)
	bloc(crochet,Vector3(.29,.36,.3),TECK)
	poutre(crochet,crochet-Y*.48,.075,FER)
	poutre(crochet-Y*.48,crochet-Y*.55+X*.22,.08,FER)
	poutre(crochet-Y*.55+X*.22,crochet-Y*.34+X*.26,.08,FER)
	var treuil:=p+Vector3(-1.38,1.23,0)
	poutre(haut,treuil,.075,CABLE)
	rond(treuil-Z*.78,treuil+Z*.78,.31,CHENE,12)
	for s in [-1,1]:
		var a:Vector3=treuil+Z*.7*s
		bloc(a-Y*.615,Vector3(.3,1.23,.25),TECK)
		if fin:
			anneau(a,Z,.64,.105,BRUN)
			for i in 8:poutre(a,a+X.rotated(Z,i*TAU/8)*.62,.06,MIEL)
	if fin:
		for i in 12:
			var a:Vector3=treuil+Z*(i*.082-.49)
			rond(a,a+Z*.075,.36,CABLE,10)
