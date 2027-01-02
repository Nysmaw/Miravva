extends "res://ville/palais/modele.gd"
# Repère de travée : x le long du mur, +z vers la rue. Un seul lot
# avec les autres façades du même secteur, sans verre transparent.
const I=Basis.IDENTITY
const GRES=Color("cba271")
const VERT=Color("64862b")
const TUILE_ROUGE=Color("bb5232")

func plaque(x,y,l,h,c,z=0.,nature=4):
	if l<=.0001 or h<=.0001:return
	var p=Vector3(x,y,z)
	face(p,p+X*l,p+X*l+Y*h,p+Y*h,c,nature)

func pierre(p,l,h,d,c=CRAIE):
	bloc(p,Vector3(l,h,d),c,I,PIERRE)

func lanterne(p):
	var q=p+Z*.38
	bloc(p+Z*.18,Vector3(.055,.058,.52),FER)
	poutre(p-Y*.27,q,.046,FER)
	anneau(q-Y*.09,X,.078,.024,FER,8)
	q-=Y*.35
	verre.bloc(q,Vector3(.18,.31,.18),Color("ffcd68"),I,METAL)
	for s in [-1,1]:
		bloc(q+Y*.174*s,Vector3(.26,.06,.26),FER)
		for t in [-1,1]:bloc(q+Z*s*.1+X*t*.1,Vector3(.024,.31,.024),FER)
	rond(q-Y*.21,q-Y*.27,.038,BRONZE)

func store(p,l,c):
	var nb=maxi(5,int(l/.28)|1)
	for i in nb:
		var col=c if i%2==0 else Color("fff1cb")
		var q=p+X*((i+.5)*l/nb-l*.5)
		bloc(q+Vector3(0,-.139,.45),Vector3(l/nb,.05,.95),col,Basis(X,.30),TOILE)
		bloc(q+Vector3(0,-.337,.9),Vector3(l/nb,.14,.045),col,I,TOILE)
		bouchon(q+Vector3(-l/nb*.5,-.4,.925),q+Vector3(0,-.48,.925),q+Vector3(l/nb*.5,-.4,.925),col,TOILE)
	for s in [-1,1]:
		var a=p+X*s*(l*.5-.09)
		poutre(a-Y*.78,a+Z*.87-Y*.34,.068,BRUN)

func entree(x,w):
	var c=CHENE
	var h=2.24
	var p=X*x
	pierre(p+Vector3(0,.067,.175),w*2+.34,.134,.47)
	plaque(x-w,0,w*2,h,BRUN,.014,0)
	for j in 8:
		bloc(p+Vector3(w*((j+.5)*.25-1),1.18,.047),Vector3(w*.25-.009,2.07,.052),c.lightened(.045*(j%3)))
	for s in [-1,1]:
		pierre(p+X*s*(w+.068)+Y*h*.5, .15,h,.24)
		pierre(p+X*s*(w+.068)+Y*.31,.205,.57,.292,GRES)
		bloc(p+Vector3(0,1.18+.79*s,.094),Vector3(w*1.95,.107,.06),c.darkened(.22))
	pierre(p+Y*(h+.034),w*2+.37,.137,.3)
	var poignee=p+Vector3(w*.61,1.12,.117)
	bloc(poignee,Vector3(.105,.27,.078),FER)
	rond(poignee,poignee+Z*.106,.056,BRONZE)
	anneau(poignee+Z*.102-Y*.075,Z,.073,.018,BRONZE,10)
	store(p+Y*2.76,1.84,TUILE_ROUGE)

func fleurs(p,l):
	bloc(p,Vector3(l,.19,.28),TUILE_ROUGE)
	bloc(p+Y*.081,Vector3(l+.07,.056,.321),Color("e58752"))
	if not fin:
		bloc(p+Y*.165,Vector3(l,.19,.3),VERT)
		for j in 5:bloc(p+Vector3((j-2)*l*.18,.22,.15),Vector3(.108,.11,.08),TUILE_ROUGE)
		return
	for i in int(l*32):
		var a=i*2.4
		var b=p+Vector3((i*.618-floor(i*.618)-.5)*l,.105,.129*sin(a))
		var q=b+Vector3(.117*cos(a),.11+.18*sin(a*7),.217*sin(a))
		var r=Vector3(.069*sin(a),.03,.061*cos(a))
		face(b,q-r,q+Y*.07,q+r,VERT.lightened(.11*sin(a)),METAL)
		face(b,q+r,q+Y*.07,q-r,VERT,METAL)
		if i%2==0:
			var c=Color("ff6542") if i%4==0 else Color("ffc44c")
			for j in 5:
				var u=X.rotated(Z,TAU*j/5.)
				face(q,q+u*.049-u.rotated(Z,1.57)*.032,q+u*.076+Z*.038,q+u*.049+u.rotated(Z,1.57)*.032,c,METAL)
			rond(q,q+Z*.025,.021,CREME,5)

const CREME=Color("fce4b5")
const NOYER=Color("542e21")
const BRIQUE=Color("bc5d39")
const VOLET=Color("267078")
const SOLIVE=3.48
const RIVE=7.9
const SOMMET=10.56
const SAILLIE=.52
var verre=preload("res://chantier/atelier.gd").new(true)

func repere(a,b):
	var u=(b-a).normalized()
	return Transform3D(Basis(u,Y,u.cross(Y)),(a+b)*.5)

func volume(corps,t,p,taille):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=taille
	col.transform=t*Transform3D(I,p)
	corps.add_child(col)

# Les deux rives ne sont pas parallèles. Chaque rang suit la pente réelle.
# Ambre au centre, plus sombre dans les embrasures. Aucune lumière dynamique.
func halo(a,b,c):
	for p in [a,c,b]:
		verre.st.set_color(Color("ffdc86") if p==a else Color("ba5c29"))
		verre.st.set_normal(Z)
		verre.st.set_uv(Vector2.ZERO)
		verre.st.set_uv2(Vector2.ZERO)
		verre.st.add_vertex(p)

func lueur(a,b,c,d):
	var o=(a+c)*.5
	for paire in [[a,b],[b,c],[c,d],[d,a]]:halo(o,paire[0],paire[1])

func fenil(p,w,h,chaud,teinte=VOLET):
	var q=p-Z*.19
	if chaud:
		lueur(q-X*w-Y*h,q+X*w-Y*h,q+X*w+Y*h,q-X*w+Y*h)
	else:plaque(q.x-w,q.y-h,w*2,h*2,VITRE,q.z,3)
	for s in [-1,1]:
		pierre(p+X*s*(w+.049)-Z*.064,.11,h*2,.327)
		pierre(p+Y*s*(h+.053)-Z*.017,w*2+.32,.118,.415)
		var a=p+X*s*(w+.15)+Z*.13
		var r=Basis(Y,-s*(.28 if p.x>0 else .09))
		if chaud:
			bloc(a+r.x*s*.166,Vector3(.34,h*2,.065),teinte,r)
			for k in (8 if fin else 0):
				bloc(a+r.x*s*.166+r.z*.04+Y*(k-3.5)*h*.224,Vector3(.275,.09,.04),teinte.lightened(.12),r*Basis(X,-.2))
		bloc(q+X*s*(w-.065)+Z*.03,Vector3(.12,h*2,.04),CREME,I,TOILE)
		bloc(q+Y*s*h*.45+Z*.064,Vector3(w*2,.042,.053),NOYER)
	bloc(q+Z*.068,Vector3(.063,h*2,.067),NOYER)

func blocs(a,b,base,haut,n,c):
	for j in n:
		var x=a
		var h=(haut-base)/n
		while x<b-.01:
			var l=minf(.55+.16*sin(j*4.+x*3.),b-x)
			if b-x-l<.23:l=b-x
			pierre(Vector3(x+l*.5,base+(j+.5)*h,.018+.012*cos(x*8.)),l-.009,h-.009,.09,c.lerp(CRAIE,.41+.32*sin(j+x*5)))
			x+=l
