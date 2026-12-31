extends RefCounted
# Outils de fabrication, sans traitement par image. L'hôte fournit les lots,
# le relief pos(x,sud), les primitives et l'axe du chemin en mètres.
var h
var hasard=RandomNumberGenerator.new()
func _init(hote):
	h=hote
	hasard.seed=604133
func r(a,b):
	return hasard.randf_range(a,b)

enum Port { ANCIEN, FOURCHU, JEUNE, ETAGE }
func chene(p,t,detail,port):
	var haut=[7.2,8.45,6.1,7.85][port]*t
	var largeur=[1.17,1.02,.58,1.1][port]*t
	var bois=[1.,.89,.51,.82][port]*t
	var angle=r(0.,TAU)
	var sens=h.radial(angle)
	if port==Port.ANCIEN:sens=Vector3(-.94,0,.33)
	var biais=sens*[1.96,.68,.26,.56][port]*t
	var y=Vector3.UP
	var noeud=p+y*maxf(2.42,2.7*t)+biais*.13
	var sommet=p+y*haut+biais
	h.rameau([p-y*.37,p+y*.41,p+y*1.5+biais*.036,noeud,noeud.lerp(sommet,.48)+sens*.34,sommet],
		[bois*.91,bois*.7,bois*.49,bois*.37,bois*.23,bois*.046],12 if detail else 5)
	for i in (8 if detail else 3):
		var d=h.radial(angle+i*2.4+r(-.18,.18))
		var courbe=d.cross(y)*r(-.6,.6)
		var long=r(1.95,3.15)*bois
		var ps=[]
		for u in [.12,.29,.51,.73,1.]:
			var q=p+d*long*u+courbe*sin(u*PI)
			ps.append(h.pos(q.x,-q.z)+y*bois*(.92*pow(1.-u,4.)-.17*u*u))
		h.rameau(ps,[.34*bois,.29*bois,.19*bois,.12*bois,.016*bois],5 if detail else 3)
	var nombre=[9,8,6,9][port] if detail else 5
	for i in nombre:
		var az=angle+i*2.4+r(-.32,.32)
		var d=h.radial(az)
		var cote=d.cross(y)
		var u=float(i)/nombre
		var depart=noeud.lerp(sommet,u*.71)
		var etage=[.49,.62,.58,.41][port]+u*.53+r(-.105,.085)
		var amplitude=largeur*r(2.6,4.35)*(1.-u*.51)
		var but=p+y*haut*etage+biais*(.46+.6*u)+d*amplitude
		if port==Port.FOURCHU:
			but+=sens*(1.55 if i%2 else -1.55)*t
		if port==Port.ETAGE and i%3==0:but+=d*1.25
		if port==Port.FOURCHU and i==0:
			but=p+Vector3(6.6,4.15,.74)
			d=Vector3.RIGHT
			cote=Vector3.BACK
		var retombe=(i%3==0 and port!=Port.JEUNE)
		var m=depart.lerp(but,.62)+cote*r(-.64,.64)+y*(1.06 if retombe else -.28)
		m.y=maxf(m.y,h.hauteur(m.x,-m.z)+2.64)
		var epaisseur=bois*(.265-.129*u)
		h.courbe(depart,depart+y*.73+d*.27,m-d*.64-y*.23,m,epaisseur,.11*bois,4 if detail else 3,5 if detail else 3)
		for j in (2 if detail else 1):
			var bout=but+cote*r(.42,1.45)*(1 if j else -1)+y*r(-.48,.65)
			bout.y=maxf(bout.y,h.hauteur(bout.x,-bout.z)+2.68)
			h.courbe(m,m+cote*.33+d*.34,bout-d*.42+y*(.69 if retombe else -.52),bout,.122*bois,.019*bois,3 if detail else 2,4 if detail else 3)
			feuillage(bout,az,4 if detail else 3,retombe,port==Port.JEUNE)
	feuillage(sommet,angle,6,false,port==Port.JEUNE)

func feuillage(p,angle,n,retombe,jeune):
	for k in n:
		var q=p+h.radial(angle+k*2.41)*r(.04,.87)
		q.y+=r(-1.32 if retombe else -.79,.32)
		var taille=r(2.46,3.52)*(.8 if jeune else 1.)
		var col=Color(.99,1.,.91)*r(.73,1.03)
		h.touffe(h.couronne,q,taille,taille*.5,angle+k*1.91,col,r(-.23,.23))

func touffe(lot,p,taille,sec,brins=6):
	var ton=Color(.18,.29,.085).lerp(Color(.38,.31,.095),sec)
	for b in brins:
		var d=h.radial(r(0.,TAU))
		var bas=p+d*r(0.,.17)-Vector3.UP*.027
		var cote=d.cross(Vector3.UP)*r(.012,.026)
		var pointe=bas+d*r(.055,.185)+Vector3.UP*taille*r(.56,1.18)
		var i=lot.pts.size()
		lot.point(bas-cote,Vector2.ZERO,ton*.74)
		lot.point(bas+cote,Vector2.ZERO,ton*1.25)
		lot.point(pointe,Vector2.ZERO,Color(.78,.83,.26).lerp(Color(.92,.74,.34),sec)*r(.72,1.02))
		lot.indices.append_array(PackedInt32Array([i,i+1,i+2]))

func chemin(lot,s0,s1):
	for i in 74:
		var s=r(s0,s1)
		var bord=1.63+.23*sin(s*1.6)+.14*sin(s*.7)
		var dep=(bord+pow(r(0.,1.),1.8)*7.)*(1 if i%2 else -1)
		var sec=smoothstep(.15,.88,sin(s*.62+dep*.69))
		for k in hasard.randi_range(2,7):
			var b=s+r(-.46,.46)
			var x=h.axe(b)+dep+r(-.34,.34)
			if absf(x-h.axe(b))<1.27 or (b>82.4 and b<99.):continue
			touffe(lot,h.pos(x,b),r(.14,.37),sec*.67,5)
	for i in 7:
		var s=r(s0,s1)
		if s<3. or (s>81. and s<99.):continue
		touffe(lot,h.pos(h.axe(s)+r(-.31,.31),s),r(.061,.131),.54,4)
	for arbre in h.arbres:
		if arbre.y<s0 or arbre.y>=s1 or absf(arbre.x)>16:continue
		for i in 40:
			var u=h.radial(i*2.4)*r(.87,2.65)*arbre.z
			var x=arbre.x+u.x
			var s=arbre.y+u.z
			if absf(x-h.axe(s))>1.55:touffe(lot,h.pos(x,s),r(.23,.52),.13)

func rive(lot,x0,x1,sens):
	for j in 17:
		var x=r(x0,x1)
		if absf(x)<3.45:continue
		for i in 6:
			var a=x+r(-.83,.83)
			var p=h.pos(a,h.eau(a)+sens*r(4.44,5.63))
			if i%2==0:
				var t=r(.06,.26)
				h.galet(p,t,t*.75,t*.65,Color(.71,.63,.52)*r(.61,1.),5)
			if j%3!=0:continue
			touffe(lot,p,r(.48,.97),.12,8)
			var tige=Vector3(r(-.09,.09),r(.62,.95),.02)
			var d=Vector3(.012,0,.006)
			lot.quad(p-d,p+d,p+tige+d,p+tige-d,Color(.32,.43,.09))
			d*=2.6
			lot.quad(p+tige-d,p+tige+d,p+tige*1.19+d,p+tige*1.19-d,Color(.41,.21,.066))
