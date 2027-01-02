extends RefCounted
const M=preload("res://ville/palais/modele.gd")
const MAT=preload("res://ville/palais/chaux.tres")
const H=[7.72,6.18,8.42,7.88,6.5,8.15,6.48]
const MURS=["fac08f","a3d6c6","ffdd9e","efa28a","fce4b5","8abebf","f7ba77"]
const VOLETS=["397581","276881","56805b","386a83","843e31","306384","58784e"]
const Y=Vector3.UP
const Z=Vector3.BACK
const X=Vector3.RIGHT

static func point(p):
	return Vector3(p[0],0,p[1])

static func mur(i:int,k:int,l:float,hauteur:=0.,etage:=false,canal:=false,porte:=false,loin:=false,colonnes:=0)->ArrayMesh:
	# Les trois subdivisions supplémentaires du coin ne décalent pas les jardinières.
	if i==0 and k>=5:k-=3
	var m=M.new(colonnes>0)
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
	if canal and colonnes>0 and l>3. and not etage:
		var crochet=X*l*.31+Y*.24+Z*.19
		m.rond(crochet, crochet-Z*.21,.055,M.FER)
		for j in 10:
			m.rond(crochet-Y*.12+Vector3(cos(j*TAU/10),sin(j*TAU/10),0)*.144,crochet-Y*.12+Vector3(cos((j+1)*TAU/10),sin((j+1)*TAU/10),0)*.144,.023,M.FER,5)
	if l>1.8:
		var lignes=1 if etage and h<4.8 else (3 if h>7.5 else 2)
		var cols=2 if l>3.78 else 1
		if colonnes>0:cols=colonnes
		for j in lignes:
			for t in cols:
				var p=Y*(h*.5 if lignes==1 else 1.46+j*(h-2.94)/(lignes-1))+X*l*((t+.5)/cols-.5)
				if porte and not canal and not etage and j==0 and t==i%cols:
					p.y=1.11
					m.bloc(p,Vector3(1.34,2.22,.19),M.BRUN)
					for d in 7:
						m.bloc(p+X*(d-3)*.153+Z*.119,Vector3(.147,2.06,.08),M.TECK if i%2 else v)
					m.bloc(p+Y*1.14,Vector3(1.58,.15,.32),M.CRAIE,r,M.PIERRE)
					m.rond(p+X*.36,p+X*.36+Z*.25,.068,M.BRONZE)
				else:
					if porte and colonnes>1 and j==0 and i in [0,3,5]:
						# Devanture close, lames alternées et petit auvent rayé.
						m.bloc(p,Vector3(1.61,1.58,.2),M.BRUN)
						for n in 9:
							m.bloc(p+X*(n-4)*.16+Z*.138,Vector3(.151,1.41,.09),v if n%2 else v.lightened(.08))
							m.bloc(p+X*(n-4)*.185+Y*.84+Z*.38,Vector3(.185,.06,.75),M.CRAIE if n%2 else v,Basis(X,.29),5)
						m.bloc(p-Y*.82+Z*.14,Vector3(1.72,.14,.44),M.CRAIE,r,2)
						continue
					m.fenetre(p,r,.378 if cols==2 else .43,j!=0 and (j!=2 or i%2==0),v)
					if loin:continue
					if canal and j==1 and t==i%cols:
						m.bloc(p+Y*(-.68)+Z*.33,Vector3(1.47,.14,.77),M.CRAIE,r,M.PIERRE)
						m.bloc(p+Y*.03+Z*.67,Vector3(1.46,.07,.07),M.BRUN)
						for n in 7:m.bloc(p+X*(n-3)*.22-Y*.33+Z*.67,Vector3(.048,.69,.048),M.FER)
						for s in [-1,1]:m.bloc(p+X*s*.68+Y*.03+Z*.33,Vector3(.07,.07,.69),M.BRUN)
						if colonnes>0:
							m.bloc(p+Z*.71-Y*.06,Vector3(1.12,.21,.23),M.TECK)
							for n in 5:m.bouquet(p+Z*.71+Y*.1+X*(n-2)*.2,n+i,i%2==0)
					elif j==1 and t==(i+k)%cols:
						var pot=p+Z*.28-Y*.8
						m.bloc(pot,Vector3(1.14,.21,.34),M.TECK)
						for d in 5:m.bouquet(pot+X*(d-2)*.201+Y*.23,d+i,i%2==0)
	return m.finir()
