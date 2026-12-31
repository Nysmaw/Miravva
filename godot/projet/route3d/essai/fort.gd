extends "../hameau.gd"
const BLEU=Color(.04,.25,.68)
const NUIT=Color(.016,.07,.19)
const OR=Color(.99,.52,.085)
const CRAIE=Color(.97,.72,.42)
const CHENE=Color(.287,.159,.09)
const NOYER=Color(.184,.093,.053)
const MARRON=Color(.407,.25,.13)
var flammes
func ici(x,s):
	return point(h.CENTRE+x,h.NORD+s)

func fermer(p,w,d,haut):
	h.volume(p+Y*haut*.5,Vector3(w,haut,d))
	for k in [-1,1]:
		for i in ceili(w/.45)+1:obstacle(p+Z*k*d*.5+X*(w*i/ceili(w/.45)-w*.5),.09)
		for i in ceili(d/.45)+1:obstacle(p+X*k*w*.5+Z*(d*i/ceili(d/.45)-d*.5),.09)

func finir(distance):
	bois.installer(h,matiere)
	h.zones.append([h.get_child(-1),h.NORD+20.,distance])
	bois=h.Lot.new()

func installer(_puits_xy=PUITS):
	bois=h.Lot.new()
	flammes=h.Lot.new()
	matiere=h.mat("patine",{"grain":"peint_bois.jpg"})
	for k in [-1,1]:
		palissade(ici(26*k,20),Z,40.)
		for s in [0.,40.]:palissade(ici(14.5*k,s),X,23.)
	porte(ici(0,0),true)
	porte(ici(0,40),false)
	finir(130.)
	for x in [-26.,26.]:
		for s in [0.,40.]:
			var grande=x>0. and s>0.
			tour(ici(x,s),grande)
			finir(170. if grande else 119.)
	logis(ici(15.5,9),13.,8.5,4.7,false)
	logis(ici(-16,12),16.,8.,3.7,true)
	logis(ici(-14.5,29),8.,5.6,3.2,false)
	finir(84.)
	drapeau(ici(8.83,9.),7.)
	obstacle(ici(8.83,9.),.15)
	puits(ici(6.,26.4))
	h.volume(ici(6.,26.4)+Y*1.7,Vector3(2.8,3.8,2.7))
	for x in [11.,15.6,20.2]:cible(ici(x,20.9))
	for x in [-12.,-10.7,-9.4]:
		var p=ici(x,34.3+r(-.37,.37))
		bloc(p+Y*.53,Vector3(1.05,1.1,1.05),MARRON)
		for y in [.11,.97]:bloc(p+Y*y,Vector3(1.15,.12,1.15),NOYER)
		for k in [-1,1]:barre(p+Z*.56+X*.47*k+Y*.13,p+Z*.56-X*.47*k+Y*.95,.09,NOYER)
		fermer(p,1.1,1.1,1.1)
	var foyer=ici(-7,19.)
	for i in 12:
		var q=foyer+h.radial(i*TAU/12.)*1.07
		bloc(q+Y*.12,Vector3(.51,r(.27,.44),.53),PIERRE*r(.42,.91))
	for k in [-1,1]:
		banc(foyer+Z*k*3.1,X)
		barre(foyer+X*.81+Z*k*.37+Y*.24,foyer-X*.81-Z*k*.4+Y*.31,.31,NOYER)
	banc(foyer-X*3.,Z)
	obstacle(foyer,1.26)
	feu(foyer+Y*.25,1.)
	finir(64.)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	flammes.installer(h,mat)
	h.zones.append([h.get_child(-1),h.NORD+20.,159.])

func palissade(p,u,long):
	var n=ceili(long/.44)
	var v=Y.cross(u)
	for i in n:
		var q=p+u*long*((i+.5)/n-.5)
		var sommet=q+Y*r(3.92,4.32)
		var ton=CHENE*r(.69,1.25)
		for j in 7:
			var a=h.radial(TAU*(j+.5)/7.)*.244
			var b=h.radial(TAU*(j+1.5)/7.)*.244
			bois.quad(q+a-Y*.25,q+b-Y*.25,sommet+b,sommet+a,ton*(.91+.14*a.x))
			bois.quad(sommet+a,sommet+b,sommet+Y*.53,sommet+Y*.53,ton*1.36)
		obstacle(q,.22)
	for y in [.76,3.27]:
		for k in [-1,1]:barre(p-u*long*.5+Y*y+v*.23*k,p+u*long*.5+Y*y+v*.23*k,.16,NOYER)
	h.volume(p+Y*2.35,u.abs()*long+v.abs()*.59+Y*4.8)

func porte(p,ouverte):
	for k in [-1,1]:
		var q=p+X*k*3.04
		bloc(q+Y*2.74,Vector3(.74,5.51,.85),CHENE)
		for y in [.32,1.,4.82,5.47]:bloc(q+Y*y,Vector3(.83,.19,.94),FER)
		obstacle(q,.45)
		var u=-Z if ouverte else -X*k
		var m=q-X*.32*k+u*1.38
		for i in 11:
			var a=m+u*(i-5)*.25
			barre(a,a+Y*4.65,.255,MARRON*(.58+.14*(i%2)))
			obstacle(a,.145)
		for y in [.37,3.95]:barre(m-u*1.37+Y*y,m+u*1.37+Y*y,.34,NOYER)
		barre(m-u*1.27+Y*.45,m+u*1.27+Y*3.96,.32,NOYER)
		h.volume(m+Y*2.35,u.abs()*2.75+Y*4.7+u.cross(Y).abs()*.38)
	bloc(p+Y*5.22,Vector3(7.86,.8,1.1),NOYER)
	bloc(p+Y*5.7,Vector3(8.13,.19,1.23),MARRON)
	h.volume(p+Y*5.27,Vector3(8.,1.,1.24))
	if ouverte:drapeau(p+Y*5.71,3.9)

func drapeau(p,haut):
	barre(p,p+Y*haut,.14,NOYER)
	bloc(p+Y*haut,Vector3.ONE*.23,OR)
	var q=p+Y*(haut-.24)
	for i in 14:
		var u=q+X*.197*i+Z*.23*sin(i*.49)
		var v=q+X*.197*(i+1)+Z*.23*sin((i+1)*.49)
		bois.quad(u,v,v-Y*1.52,u-Y*1.52,BLEU*1.48)
		bois.quad(u,v,v-Y*.074,u-Y*.074,OR)

func tour(p,grande):
	var haut=15. if grande else 6.7
	var a=2.84 if grande else 1.86
	fermer(p,a*2.,a*2.,haut)
	bloc(p+Y*haut*.5,Vector3(a*2.,haut,a*2.),CHENE)
	for i in 4:
		var d=h.radial(i*PI*.5)
		var u=d.cross(Y)
		var q=p+d*a
		for j in 13:
			var z=q+u*(j/6.-1.)*a
			barre(z,z+Y*haut,.18,NOYER if j%3==0 else MARRON*.67)
		for k in [-1,1]:
			var m=q+u*k*a
			barre(m,m+Y*(haut+3.1),.34,NOYER)
			barre(m+Y*(haut-1.6),m+d*.73+Y*haut,.26,MARRON)
			barre(q-u*a*k+Y*.46,q+u*a*k+Y*(haut-.43),.24,NOYER)
		for y in [haut-.18,haut+1.09]:barre(q-u*(a+.61)+Y*y+d*.49,q+u*(a+.61)+Y*y+d*.49,.22,MARRON)
		var rive=q+d*.96+Y*(haut+3.)
		var pointe=p+Y*(haut+5.73)
		for j in 7:
			var bas=rive.lerp(pointe,j/7.)
			var fin=rive.lerp(pointe,(j+1)/7.)
			var v=u*(a+.96)/7.
			bois.quad(bas-v*(7-j),bas+v*(7-j),fin+v*(6-j),fin-v*(6-j),BLEU*(.86+.15*(j%2)))
			barre(bas-v*(7-j),bas+v*(7-j),.084,NUIT)
		barre(rive+u*(a+.96),pointe,.16,NUIT)
	bloc(p+Y*haut,Vector3(2*a+1.32,.37,2*a+1.32),NOYER)
	bloc(p+Y*(haut+.55),Vector3(2*a+1.08,.91,2*a+1.08),CHENE)
	if grande:
		feu(p+Y*(haut+.97),1.49)
		drapeau(p+Y*(haut+5.66),3.7)

func logis(p,w,d,haut,tourne):
	var u=Z if tourne else X
	var v=X if tourne else Z
	var a=w*.5
	var b=d*.5
	fermer(p,w if not tourne else d,d if not tourne else w,haut)
	bloc(p+Y*(haut*.5-.08),u*w+v*d+Y*(haut+.16),CRAIE)
	h.volume(p+Y*(haut+1.13),u*(w+1.4)+v*(d+1.4)+Y*2.94)
	for k in [-1,1]:
		var q=p+v*k*b
		var m=p+u*k*a
		bois.quad(m-v*b+Y*haut,m+v*b+Y*haut,m+Y*(haut+2.7),m+Y*(haut+2.7),CRAIE)
		for y in [.26,haut-.15]:
			barre(q-u*a+Y*y,q+u*a+Y*y,.27,NOYER)
			barre(m-v*b+Y*y,m+v*b+Y*y,.27,NOYER)
		for i in 5:
			var pied=q+u*(a-.055)*(i*.5-1.)-v*k*.035
			barre(pied,pied+Y*haut,.25,NOYER)
		barre(m,m+Y*(haut+2.68),.23,NOYER)
		for i in [-1,1]:
			var f=m+v*b*i
			barre(f+Y*haut,m+Y*(haut+2.72),.21,NOYER)
			barre(f+Y*.37,m+Y*2.3,.19,CHENE)
		for i in [-1,0,1]:
			var f=q+u*(a*.69*i)+v*k*.11
			if i==0:
				for j in 9:
					var z=f+u*(j-4)*.205
					barre(z,z+Y*2.62,.21,MARRON*(.75+.17*(j%2)))
				for y in [.36,2.26,2.64]:barre(f+Y*y-u,f+Y*y+u,.23,NOYER)
				bloc(f+Y*1.16+u*.58+v*k*.13,Vector3.ONE*.18,OR)
			else:
				bloc(f+Y*1.82,u*1.52+v*.14+Y*1.53,NUIT)
				for y in [1.06,1.84,2.61]:barre(f+Y*y-u*.89+v*k*.08,f+Y*y+u*.89+v*k*.08,.14,CHENE)
				for j in [-1,0,1]:
					var z=q+u*(a*.69*i+.74*j)+v*k*.045
					barre(z+Y,z+Y*2.64,.15,NOYER)
		var bord=q+v*k*.72+Y*(haut-.08)
		var sommet=p+Y*(haut+2.79)
		var l=u*(a+.73)
		for i in 11:
			var bas=bord.lerp(sommet,i/11.)
			var fin=bord.lerp(sommet,(i+1)/11.)
			bois.quad(bas-l,bas+l,fin+l,fin-l,BLEU*(.89+.12*(i%2)),Vector2(w,.52))
			barre(bas-l,bas+l,.075,NUIT)
		for j in [-1,1]:barre(bord+l*j,sommet+l*j,.18,NUIT)
	bloc(p+Y*(haut+3.05)+u*a*.6,Vector3(.8,2.36,.8),PIERRE)

func feu(p,t):
	for i in 14:
		var q=p+h.radial(i*2.4)*r(.07,.56)*t
		var bout=q+Y*t*r(.67,1.72)+X*.22
		for j in 5:
			var u=h.radial(j*TAU/5.)*.26*t
			var v=h.radial((j+1)*TAU/5.)*.26*t
			flammes.quad(q+u,q+v,bout,bout,Color(1.,.15+.7*(i%3)*.5,.018))

func banc(p,u):
	for k in [-1,1]:
		var q=p+u*k*1.17
		barre(q,q+Y*.54,.37,NOYER)
	barre(p-u*1.57+Y*.53,p+u*1.57+Y*.53,.53,MARRON,.19)
	fermer(p,3.1 if u==X else .5,.5 if u==X else 3.1,.64)

func cible(p):
	barre(p,p+Y*2.1,.21,NOYER)
	obstacle(p,.28)
	for i in 4:
		var q=p+Y*1.47-Z*.015*i
		var rayon=.84-.22*i
		for j in 24:
			var a=j*TAU/24.
			var b=(j+1)*TAU/24.
			bois.quad(q,q+(X*cos(a)+Y*sin(a))*rayon,q+(X*cos(b)+Y*sin(b))*rayon,q,Color(.71,.078,.018) if i%2 else CRAIE)
