extends RefCounted
# Une surface par lot, avec couleur peinte et poids de mouvement en UV.
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK
var st := SurfaceTool.new()
var poids := Vector2.ZERO

func _init():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func sommet(p:Vector3,c:Color,n:Vector3):
	st.set_color(c)
	st.set_normal(n)
	st.set_uv(poids)
	st.add_vertex(p)

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
	var n := (b-a).cross(d-a).normalized()
	for p in [a,c,b,a,d,c]:
		sommet(p,col,n)

func finir()->ArrayMesh:
	st.index()
	return st.commit()

func ovale(p:Vector3,r:Vector3,c:Color,n:=10,m:=6,rot:=Basis.IDENTITY):
	for i in m:
		for j in n:
			for k in ([0,2,3] if i==0 else ([0,1,2] if i==m-1 else [0,1,2,0,2,3])):
				var a := PI*((i+float(k>=2))/m-.5)
				var b := TAU*(j+float(k==1 or k==2))/n
				var v := Vector3(cos(b)*cos(a),sin(a),sin(b)*cos(a))
				sommet(p+rot*(v*r),c,rot*(v/r).normalized())

# Tubes effilés, raccord régulier entre sections successives.
func tube(points:Array,rayons:Array,col:Color,n:=6,queue:=false):
	var axe := Vector3.ZERO
	var avant := []
	for i in points.size():
		var dir:Vector3 = (points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		if i==0: axe = X if absf(dir.x)<.8 else Y
		var b := dir.cross(axe).normalized()
		axe = b.cross(dir)
		var cercle := []
		for j in n:
			var a := TAU*j/n
			cercle.append(points[i]+(axe*cos(a)+b*sin(a))*rayons[i])
		if i>0:
			var teinte := col
			if queue:
				if i in [3,5,7]: teinte=Color("af481e")
				if i>=9: teinte=Color("ffe1af")
			for j in n:
				face(avant[j-1],avant[j],cercle[j],cercle[j-1],teinte)
		avant=cercle

func tige(a:Vector3,b:Vector3,r:float,c:Color):
	tube([a,b],[r,r],c,5)

func chat():
	var roux := Color("ea8636")
	var creme := Color("ffedc8")
	var brun := Color("56241d")
	var tete := Vector3(-.122,.141,.064)
	# Ombre de contact, pelage du dos et joue appuyée sur les pattes.
	ovale(Vector3(.028,.006,0),Vector3(.284,.005,.203),Color("98684b"),24,4)
	poids=Vector2(1,0)
	ovale(Vector3(.026,.139,-.04),Vector3(.273,.144,.186),roux,32,18)
	ovale(Vector3(.167,.129,.026),Vector3(.143,.126,.159),roux,18,12)
	poids=Vector2.ZERO
	for s in [-1,1]:
		ovale(Vector3(-.117+s*.046,.053,.155),Vector3(.055,.042,.065),creme,14,8)
	ovale(tete,Vector3(.136,.117,.123),Color("fa9d45"),28,16)
	for s in [-1,1]:
		var oreille:Vector3=tete+X*.089*s+Y*.077
		var pointe:Vector3=oreille+X*.036*s+Y*.081-Z*.013
		tube([oreille-Y*.03,oreille+Y*.01,pointe,pointe+Y*.006],[.065,.054,.009,0.],roux,10)
		var a:Vector3=oreille+Z*.064
		face(a-X*.031,a+X*.031,pointe+Z*.018,pointe+Z*.018,Color("d36c58"))
		var oeil:Vector3=tete+Vector3(.058*s,.002,.112)
		tube([oeil+Vector3(-.026*s,.005,.009),oeil+Vector3(-.01*s,-.003,.005),oeil+Vector3(.007*s,-.004,0),oeil+Vector3(.025*s,.004,-.013),oeil+Vector3(.031*s,.011,-.019)],[.001,.004,.004,.003,0.],brun)
		ovale(tete+Vector3(.022*s,-.033,.112),Vector3(.036,.028,.023),creme,14,8)
		for j in 2:
			var racine:Vector3=tete+Vector3(.04*s,-.03-j*.009,.132)
			tube([racine,racine+Vector3(.049*s,.005,.007),racine+Vector3(.097*s,.015-j*.023,0)],[.0018,.0012,0.],Color("ffe2b6"),4)
	ovale(tete+Vector3(0,-.018,.136),Vector3(.014,.009,.009),Color("863930"),12,6)
	# La queue revient sous le menton. Sa pointe seule s'agite.
	poids=Vector2(2,0)
	tube([Vector3(.21,.105,-.095),Vector3(.273,.088,-.03),Vector3(.285,.072,.054),Vector3(.26,.061,.126),Vector3(.22,.058,.17),Vector3(.17,.057,.198),Vector3(.125,.057,.213),Vector3(.078,.059,.22),Vector3(.028,.062,.22),Vector3(-.039,.065,.212),Vector3(-.065,.067,.201),Vector3(-.074,.066,.199)],[.044,.05,.052,.054,.055,.054,.052,.05,.045,.036,.023,0.],roux,12,true)
	return finir()

func corde(a:Vector3,b:Vector3,t:float)->Vector3:
	return a.lerp(b,t)-Y*(1.46*t*(1.-t))

func lessive(a:Vector3,b:Vector3,variante:int):
	var couleurs=[Color("fff1cb"),Color("488ac1"),Color("d6754c"),Color("fff9dc")]
	var fil:=Color("946137")
	var u:=(b-a).normalized()
	var vent:=u.cross(Y).normalized()
	for i in 16:
		tige(corde(a,b,i/16.),corde(a,b,(i+1)/16.),.017,fil)
	for i in 5:
		var teinte:Color=couleurs[(i+variante)%4]
		var milieu:=.18+i*.16
		var largeur:float=[.65,.85,.53,.93,.62][(i+variante)%5]
		var hauteur:float=[.72,.92,.66,.97,.74][(i+variante)%5]
		for s in [-1,1]:
			var p:=corde(a,b,milieu+s*largeur*.43/a.distance_to(b))
			tige(p-Y*.08,p+Y*.065,.028,Color("d99b53"))
		for j in 8:
			for k in 6:
				var col:=teinte
				if k==4: col=Color("f7daac") if teinte.b>teinte.r else teinte.darkened(.19)
				for index in [0,2,1,0,3,2]:
					var x:float=(j+int(index==1 or index==2))/8.-.5
					var bas:float=[0.,.26,.52,.78,.85,.91,1.][k+int(index>=2)]
					var pli:=sin(15.*x+i)
					var v:=corde(a,b,milieu+x*largeur/a.distance_to(b))
					v += vent*(.044*pli+bas*bas*.085)-Y*(bas*(hauteur+.026*pli))
					poids=Vector2(bas,0)
					sommet(v,col*(.92+.08*cos(15.*x+i)),(vent+u*(.5*pli)).normalized())
		poids=Vector2.ZERO
	return finir()

func coque(t:float,h:float,s:int)->Vector3:
	return Vector3(s*(.55+.18*h)*(1.-pow(absf(t),2.3)),h*.68-.22+.19*t*t,t*(1.84+h*.26))

func barque():
	poids=Vector2(1,0)
	var bord:=Color("f3bb6c")
	for s in [-1,1]:
		for i in 12:
			var a:=i/6.-1.
			var b:=(i+1)/6.-1.
			for j in 4:
				var col:Color=[Color("864526"),Color("b76631"),Color("cc793e"),Color("256482")][j]
				face(coque(a,j*.25,s),coque(b,j*.25,s),coque(b,(j+1)*.25,s),coque(a,(j+1)*.25,s),col)
			tige(coque(a,1.,s),coque(b,1.,s),.047,bord)
			face(coque(a,.51,s),coque(b,.51,s),coque(b,.51,0),coque(a,.51,0),Color("914621"))
		for t in [-.58,0.,.58]:
			face(coque(t-.08,.85,s),coque(t+.08,.85,s),coque(t+.08,.85,0),coque(t-.08,.85,0),bord)
		tige(Vector3(.29*s,.39,-1.34),Vector3(-.25*s,.41,1.21),.029,Color("753418"))
	# Amarre souple, extrémité à terre immobile.
	tige(Vector3(0,.62,-2.05),Vector3(.66,.65,-1.87),.024,bord)
	for i in 5:
		for k in [0,1,2,0,2,3]:
			var f:float=(i+int(k==1 or k==2))/5.
			poids=Vector2(1.-f,0)
			sommet(Vector3(.66+f*.67,.65+.60*f-.55*f*(1.-f),-1.87+.05*float(k>=2)),bord,Y)
	return finir()

func mouette(vol:bool):
	poids=Vector2(0,1 if vol else 0)
	var blanc:=Color("fff9e9")
	var gris:=Color("adbccc")
	var noir:=Color("293750")
	var dore:=Color("ffa51b")
	var tete:=Vector3(0,.29,.118)
	ovale(Y*.18,Vector3(.102,.115,.214),blanc)
	ovale(tete,Vector3(.083,.084,.093),blanc)
	tube([tete+Z*.07,tete+Z*.155,tete+Z*.173-Y*.014],[.027,.014,.002],dore)
	for s in [-1,1]:
		ovale(tete+Vector3(s*.066,.017,.041),Vector3.ONE*.014,noir,6,4)
		face(Vector3(0,.19,-.12),Vector3(.06*s,.18,-.12),Vector3(.097*s,.205,-.316),Vector3(0,.205,-.28),blanc)
		if vol:
			var coude:=Vector3(s*.36,.36,.067)
			var bout:=Vector3(s*.73,.252,-.117)
			face(Y*.24+Z*.085,coude,coude-Z*.17,Y*.18-Z*.153,blanc)
			face(coude,bout,bout-Z*.074,coude-Z*.17,gris)
			face(bout,bout+Vector3(s*.152,-.048,-.082),bout+Vector3(s*.082,-.051,-.099),bout-Z*.074,noir)
		else:
			var pied:Vector3=X*s*.042
			tige(pied,pied+Y*.114,.012,dore)
			tige(pied,pied+Z*.055,.013,dore)
			ovale(Vector3(s*.076,.20,-.052),Vector3(.047,.075,.17),gris)
			ovale(Vector3(s*.071,.198,-.194),Vector3(.031,.041,.087),noir)
	return finir()

func fumee():
	for r in [X,Z]:
		for i in 12:
			for k in [0,2,1,0,3,2]:
				var u:=float(k==1 or k==2)
				var h:float=(i+int(k>=2))/12.
				poids=Vector2(u,h)
				sommet(r*(u-.5)*(.48+h*1.65)+Y*h*4.,Color.WHITE,r.cross(Y))
	return finir()
