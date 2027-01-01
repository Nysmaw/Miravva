@tool
extends "res://chantier/atelier.gd"
# Coordonnées locales : le canal est en +Z, le niveau de la mer à -1,05.
const LIN = Color("ffe6b4")
const CORAIL = Color("ef522e")
const FILET = Color("317576")

static func installer(q):
	for site in [["Place",3.55,-17.,-1.],["Chantier",-36.6,-12.,1.]]:
		var rive := Vector2(site[1],site[2])
		var axe := Vector2(0,site[3])
		rive += axe*q.coupe(rive,axe,q.rives[site[0]])
		q.ouverture_rive(rive-axe*.72,rive+axe*2.9,2.52)
		q.repere = Transform3D(Basis(Y,PI if axe.y<0 else 0.),q.point(rive))
		var modele = new(true)
		modele.descente(q)
		modele.ajouter(q,"Emmarchement"+site[0],76.)
	var amarrages = new(true)
	for x in [-7.5,0.,7.5]:
		var z:float=-17.+q.coupe(Vector2(x,-17),Vector2.DOWN,q.rives.Place)+.68
		amarrages.accastillage(Vector3(x,0,z))
	q.repere=Transform3D.IDENTITY
	amarrages.ajouter(q,"Amarrages",38.)
	var peche = new(true)
	var depart := Vector2(-57.8,-8.)
	depart.y += q.coupe(depart,Vector2.DOWN,q.rives.Chantier)
	q.repere=Transform3D(Basis(Y,.12),q.point(depart)-Z*1.04)
	peche.sechoir(q)
	peche.ajouter(q,"Pecherie",36.)
	q.repere=Transform3D.IDENTITY

func ajouter(q,nom:String,portee:float):
	var lot:=MeshInstance3D.new()
	lot.mesh=finir()
	lot.material_override=preload("res://ville/populaires/chaux.tres")
	lot.transform=q.repere
	lot.name=nom
	lot.visibility_range_end=portee
	q.sol.add_child(lot)

func descente(q):
	# Palier de départ, quatre marches, puis banquette au-dessus des vagues.
	for i in 6:
		var niveau := -.17*mini(i,4)
		var profondeur := 1.04 if i==5 else .36
		var z := 2.32 if i==5 else .18+i*.36
		for j in 3:
			var p := Vector3((j-1)*.84,niveau,z)
			bloc(p-Y*.115,Vector3(.833,.228,profondeur-.007),LIN.lerp(CRAIE,.24*((i+j)%3)),Basis.IDENTITY,PIERRE)
			bloc(p-Y*.77,Vector3(.835,1.1,profondeur-.018),Color("b49d7d"),Basis.IDENTITY,PIERRE)
	# Une rampe continue plutôt que six arêtes pour les pieds.
	var pente := atan2(.68,1.44)
	var rot := Basis(X,pente)
	q.obstacle(Vector3(0,-.34,.9)-rot.y*.1,Vector3(2.52,.2,Vector2(1.44,.68).length()),rot)
	q.obstacle(Vector3(0,-.1,-.16),Vector3(2.52,.2,.68))
	q.obstacle(Vector3(0,-.78,2.23),Vector3(2.52,.2,1.22))
	q.obstacle(Vector3(0,.45,2.82),Vector3(2.97,3.2,.15))
	for s:int in [-1,1]:
		var cote := X*s*1.26
		q.obstacle(cote+Vector3(0,.53,1.17),Vector3(.34,3.4,3.6))
		for i in 5:
			var h := .33-.17*mini(i,4)
			var p := cote+Z*(.18+i*.57)
			bloc(p+Y*(h-1.),Vector3(.31,1.9,.57),CRAIE,Basis.IDENTITY,PIERRE)
			bloc(p+Y*h,Vector3(.39,.12,.566),LIN,Basis.IDENTITY,PIERRE)
		var pied := cote+Z*2.62
		rond(pied-Y*1.44,pied+Y*.09,.125,CHENE,9,BOIS)
		for h in [-.09,-.03,.03]:
			rond(pied+h*Y,pied+(h+.05)*Y,.139,CABLE)
		# Anneau en bronze sur sa platine de fer.
		var a := cote*.986+Z*.22+Y*.19
		bloc(a-X*s*.15,Vector3(.055,.25,.25),FER)
		anneau(a-X*s*.215-Y*.05,X,.104,.033,BRONZE,10)
	poutre(Vector3(-1.26,-.1,2.62),Vector3(0,-.21,2.62),.041,CABLE)
	poutre(Vector3(0,-.21,2.62),Vector3(1.26,-.1,2.62),.041,CABLE)

func maille(i:int,j:int)->Vector3:
	var t:=i/18.
	var creux:=sin(t*PI)
	return Vector3(3.24*t-1.62,1.64-.37*creux-.154*j,.09*creux+.067*sin(i*.7+j*.39))

func sechoir(q):
	for s:int in [-1,1]:
		var p := X*s*1.63
		rond(p,p+Y*1.85,.075,CHENE,8,BOIS)
		for i in 3:
			rond(p+Y*(1.59+i*.043),p+Y*(1.627+i*.043),.09,CABLE)
		q.obstacle(p+Y*.88,Vector3(.22,1.76,.22))
	# Losanges ajourés, flotteurs de liège et plombs, une seule surface opaque.
	for i in 18:
		poutre(maille(i,0),maille(i+1,0),.035,CABLE)
		poutre(maille(i,6),maille(i+1,6),.022,FILET)
		if i%2==1:
			var f:=maille(i,0)
			rond(f-X*.067,f+X*.067,.065,CORAIL if i%4==1 else LIN,6)
			rond(maille(i,6),maille(i,6)-Y*.075,.03,FER,5)
		for j in 6:
			var k:=(i+j)%2
			poutre(maille(i,j+k),maille(i+1,j+1-k),.016,FILET)
	q.obstacle(Y*.86,Vector3(3.18,1.64,.15))
	for i in 3:
		var p := [Vector3(-2.26,0,0),Vector3(-2.23,.47,.03),Vector3(2.25,0,-.26)][i] as Vector3
		var r := Basis(Y,[.04,-.11,.26][i])
		bloc(p+Y*.04,Vector3(.93,.08,.65),BRUN,r)
		for s:int in [-1,1]:
			for j in 3:
				bloc(p+r.z*.31*s+Y*(.105+j*.147),Vector3(.94,.124,.047),MIEL if j==2 else TECK,r)
				bloc(p+r.x*.44*s+Y*(.105+j*.147),Vector3(.05,.124,.58),TECK,r)
			for d in [-1,1]:
				bloc(p+r.z*.25*s+r.x*.37*d+Y*.24,Vector3(.078,.46,.078),CHENE,r)
		q.obstacle(p+Y*.23,Vector3(.95,.46,.68),r)
		if i==0: continue
		for j in 4:
			var a := p+Y*.36+r.x*(j-1.5)*.18
			rond(a-r.z*.15,a+r.z*.15,.079,Color("79bdd2"),7)
			rond(a+r.z*.15,a+r.z*.22,.043,Color("326d90"),6)
			rond(a+Y*.072-r.z*.09,a+Y*.088-r.z*.09,.021,FER,5)
	for i in 4:
		anneau(Vector3(2.25,.04+i*.059,.54),Y,.288-i*.016,.058,CABLE,16)

func accastillage(origine:Vector3):
	# Laisser l'axe du ponton entièrement libre. Les anneaux sont côté eau.
	for s:int in [-1,1]:
		var pied := origine+X*1.51*s-Z*5.35
		var point := pied+X*.165*s+Y*.165
		bloc(point,Vector3(.046,.16,.13),FER)
		anneau(point+X*.065*s-Y*.11,X,.125,.032,BRONZE,10)
		rond(pied+Y*.592,pied+Y*.645,.175,FER,10)
	var poteau := origine+X*1.51-Z*(.25 if origine.x==0. else 2.8)
	for i in 3:
		anneau(poteau+Y*(.16+.047*i),Y,.184,.044,CABLE,12)
	# Cordage lové et suspendu par une petite attache.
	var centre := poteau+Z*.235+Y*.17
	for i in 3:
		anneau(centre+Z*.038*i,Z,.226-.016*i,.041,CABLE,14)
	poutre(poteau+Y*.32,centre+Y*.234+Z*.09,.065,BRUN)
