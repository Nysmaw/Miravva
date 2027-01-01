extends RefCounted
const M=preload("res://ville/palais/modele.gd")
const MAT=preload("res://ville/palais/chaux.tres")
const H=[7.72,6.18,8.42,7.88,6.5,8.15,6.48]
const MURS=["fac08f","a3d6c6","ffdd9e","efa28a","fce4b5","8abebf","f7ba77"]
const VOLETS=["397581","276881","56805b","386a83","843e31","306384","58784e"]
# Pour chaque arête, -1 côté extérieur, -2 contre une maison conservée,
# sinon indice du voisin. Deux sommets de rappel pour les mitoyennetés partielles.
const PLANS=[
	[[-29.57,26.98],[-28.3,23.95],[-28.155,23.6875],[-27.975,23.5],[-27.755,23.3875],[-27.5,23.35],[-25.2,23.35],[-25.2,27.35],[-25.427,28.736]],
	[[-25.2,23.35],[-20.2,23.35],[-20.2,27.35],[-25.2,27.35]],
	[[-20.2,23.35],[-14.8,23.35],[-14.8,27.35],[-20.2,27.35]],
	[[-14.8,23.35],[-9.4,23.35],[-9.4,27.35],[-14.8,27.35]],
	[[-9.4,23.35],[-4.2,23.35],[-4.2,27.35],[-8.2,27.35],[-9.4,27.35]],
	[[-8.2,27.35],[-4.2,27.35],[-4.34,32.2],[-8.2,32.2]],
	[[-8.2,32.2],[-4.34,32.2],[-4.6,37.6],[-8.2,36.084]]]
const VOISINS=[[-1,-1,-1,-1,-1,-1,1,-1,-2],[-1,2,-1,0],[-1,3,-1,1],[-1,4,-1,2],[-1,-1,5,-1,3],[4,-1,6,-1],[5,-1,-2,-1]]
const Y=Vector3.UP
const Z=Vector3.BACK
const X=Vector3.RIGHT

static func point(p):
	return Vector3(p[0],0,p[1])

static func mur(i:int,k:int,l:float,hauteur:=0.,etage:=false,canal:=false,porte:=false,loin:=false)->ArrayMesh:
	# Les trois subdivisions supplémentaires du coin ne décalent pas les jardinières.
	if i==0 and k>=5:k-=3
	var m=M.new(false)
	var h:float=hauteur if hauteur>0 else H[i]
	var c=Color(MURS[i])
	var v=Color(VOLETS[i])
	var r=Basis.IDENTITY
	var a=X*l*.5
	m.face(-a,a,a+Y*h,-a+Y*h,c,4)

	for g in [.19,h-.15]:
		m.bloc(Y*g,Vector3(l,.25,.14),M.CRAIE,r,M.PIERRE)
	m.bloc(Y*(h-.035),Vector3(l,.10,.245),M.BRUN)
	for s in [-1,1]:
		m.bloc(X*s*(l*.5-.09)+Y*h*.5,Vector3(.145,h,.09),M.SABLE,r,M.PIERRE)
	if porte and l<1.8:
		m.bloc(Y*1.03,Vector3(.89,2.06,.17),M.BRUN)
		for d in 5:m.bloc(Y+X*(d-2)*.15+Z*.104,Vector3(.144,1.94,.075),v)
		m.bloc(Y*2.08,Vector3(1.,.14,.28),M.CRAIE,r,M.PIERRE)
		m.rond(X*.25+Y+Z*.13,X*.25+Y+Z*.22,.056,M.BRONZE)
	if l>1.8:
		var lignes=3 if h>7.5 else 2
		var cols=2 if l>3.78 else 1
		for j in lignes:
			for t in cols:
				var p=Y*(1.46+j*(h-2.94)/(lignes-1))+X*l*((t+.5)/cols-.5)
				if porte and not canal and not etage and j==0 and t==i%cols:
					p.y=1.11
					m.bloc(p,Vector3(1.34,2.22,.19),M.BRUN)
					for d in 7:
						m.bloc(p+X*(d-3)*.153+Z*.119,Vector3(.147,2.06,.08),M.TECK if i%2 else v)
					m.bloc(p+Y*1.14,Vector3(1.58,.15,.32),M.CRAIE,r,M.PIERRE)
					m.rond(p+X*.36,p+X*.36+Z*.25,.068,M.BRONZE)
				else:
					m.fenetre(p,r,.378 if cols==2 else .43,j!=0 and (j!=2 or i%2==0),v)
					if loin:continue
					if canal and j==1 and t==i%cols:
						m.bloc(p+Y*(-.68)+Z*.33,Vector3(1.47,.14,.77),M.CRAIE,r,M.PIERRE)
						m.bloc(p+Y*.03+Z*.67,Vector3(1.46,.07,.07),M.BRUN)
						for n in 7:m.bloc(p+X*(n-3)*.22-Y*.33+Z*.67,Vector3(.048,.69,.048),M.FER)
						for s in [-1,1]:m.bloc(p+X*s*.68+Y*.03+Z*.33,Vector3(.07,.07,.69),M.BRUN)
					elif j==1 and t==(i+k)%cols:
						var pot=p+Z*.28-Y*.8
						m.bloc(pot,Vector3(1.14,.21,.34),M.TECK)
						for d in 5:m.bouquet(pot+X*(d-2)*.201+Y*.23,d+i,i%2==0)
	return m.finir()
