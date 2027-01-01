extends "res://chantier/atelier.gd"
# Origine sur l'axe du faîtage. Les cotes sont partagées avec les collisions.
const AXES = [-8.,-2.7,2.7,8.]
const RIVE = 4.8
const TUILES = Color("1955b8")
const CALCAIRE = Color("ffedcb")

func construire() -> ArrayMesh:
	for x in AXES:
		for s in [-1,1]:
			var p := Vector3(x,0,s*RIVE)
			bloc(p+Y*.29,Vector3(.76,.58,.76),CALCAIRE,Basis.IDENTITY,PIERRE)
			bloc(p+Y*.61,Vector3(.82,.12,.82),CRAIE,Basis.IDENTITY,PIERRE)
			bloc(p+Y*2.52,Vector3(.44,3.8,.44),CHENE)
			for h in [.78,4.14]:
				bloc(p+Y*h,Vector3(.51,.13,.51),BRUN)
			bloc(p+Y*4.32,Vector3(.66,.18,.66),TECK)
			poutre(p+Y*3.23,p+Y*4.48-Z*s*1.35,.2,TECK)
			for d in [-1,1]:
				if absf(x+d)<8.:
					poutre(p+Y*3.31,p+X*d*1.28+Y*4.47,.19,TECK)
			poutre(p+Y*4.63,p+Y*6.38-Z*s*(RIVE-1.8),.23,CHENE)
			poutre(X*x+Y*6.98+Z*s*1.8,X*x+Y*8.15,.18,TECK)
		bloc(X*x+Y*4.54,Vector3(.26,.26,2.*RIVE+.95),CHENE)
		poutre(X*x+Y*4.6,X*x+Y*8.13,.19,TECK)
	for s in [-1,1]:
		bloc(Vector3(0,4.53,s*RIVE),Vector3(17.46,.32,.38),CHENE)
		versant(s,RIVE+1.05,4.78,1.77,6.75,18.42)
		versant(s,2.55,7.02,0.,8.42,18.)
		for h in [6.65,7.14]:
			bloc(Vector3(0,h,s*1.78),Vector3(17.15,.19,.24),CHENE)
		for i in 25:
			bloc(Vector3((i-12)*.7,6.9,s*1.78),Vector3(.118,.52,.16),TECK)
		for h in [6.65,7.14]:
			bloc(Vector3(8.42*s,h,0),Vector3(.21,.19,3.52),CHENE)
		for i in 5:
			bloc(Vector3(8.42*s,6.9,(i-2)*.7),Vector3(.14,.54,.12),TECK)
		for i in 5:
			poutre(Vector3(8.45*s,7.19,(i-2)*.69),Vector3(8.45*s,8.19-abs(i-2)*.38,(i-2)*.69),.15,TECK)
		rond(Vector3(s*8.85,8.42,0),Vector3(s*8.85,8.71,0),.09,BRONZE)
	rond(Vector3(-9.1,8.43,0),Vector3(9.1,8.43,0),.13,TUILES,10)
	bloc(Y*6.14,Vector3(16.34,.18,.17),CHENE)
	for x in [-5.35,0.,5.35]:
		var p:Vector3 = X*x+Y*4.23
		rond(p+Y*.4,p+Y*1.92,.025,FER)
		rond(p-Y*.3,p+Y*.3,.245,Color("ffdb79"),8)
		for s in [-1,1]:
			rond(p+Y*(s*.28),p+Y*(s*.36),.287,BRUN)
			rond(p+Y*(s*.36),p+Y*(s*.42),.16,BRONZE)
		for i in 8:
			var a:Vector3 = p+X.rotated(Y,PI*i/4.)*.24
			rond(a-Y*.3,a+Y*.3,.023,FER,4)
	return finir()

func versant(s:int,z:float,h:float,haut:float,sommet:float,l:float):
	var a := Vector3(0,h,s*z)
	var b := Vector3(0,sommet,s*haut)
	var pente := Basis(X,s*atan2(sommet-h,z-haut))
	var t := Vector3(l,.14,a.distance_to(b))
	bloc((a+b)*.5,t,TUILES,pente,TUILE)
	bloc((a+b)*.5-pente.y*.125,Vector3(l-.08,.12,t.z),MIEL,pente)
	bloc(a-Y*.16,Vector3(l+.06,.21,.17),CHENE)
	bloc(a-Y*.074,Vector3(l+.09,.045,.19),CRAIE)
	for i in 19:
		bloc((a+b)*.5-pente.y*.245+X*(i-9)*.972,Vector3(.112,.13,t.z+.06),TECK,pente)
	for d in [-1,1]:
		bloc((a+b)*.5+X*d*l*.5,Vector3(.14,.285,t.z+.12),CHENE,pente)
