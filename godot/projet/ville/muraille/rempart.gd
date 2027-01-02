@tool
extends Node3D
## Même ouvrage dans les deux scènes. Coordonnées XZ de plan.gd.
const U=Vector3.UP
const H=7.6
const CREME=Color("ffe6bb")
const MIEL=Color("dfb582")
const OR=Color("f6ae45")
const BLEU=Color("1273c7")
const DONNEES=preload("res://ville/muraille/muraille.json")
var plan= DONNEES.data
var mat=ShaderMaterial.new()
var surf=SurfaceTool.new()
var corps:StaticBody3D
var gardes:StaticBody3D
var compte=0
var triangles=0
var traces=[]
var montees=[]
var paysage=0
var decor=false
var pays=false

static func point(p):
	return Vector3(p[0],0,p[1])

# Seules les portions de berge en regard de la muraille perdent leur parapet.
static func emprise():
	var bandes=[]
	for liste in DONNEES.data.troncons.values():
		var ligne=PackedVector2Array()
		for q in liste:ligne.append(Vector2(q[0],q[1]))
		bandes.append_array(Geometry2D.offset_polyline(ligne,2.38,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND))
	for p in DONNEES.data.tours_portes.values():
		var c=Vector2(p.centre[0],p.centre[1])
		bandes.append_array(Geometry2D.offset_polyline(PackedVector2Array([c,c+Vector2.RIGHT*.01]),3.,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND))
	return bandes

func _ready():
	mat.shader=preload("res://route3d/rempart.gdshader")
	mat.set_shader_parameter("pierre",preload("res://assets/roche.jpg"))
	corps=StaticBody3D.new()
	corps.collision_layer=4 if pays else 5 # sonde caméra, et personnage en ville
	add_child(corps)
	# Les garde-corps arrêtent le héros, pas la caméra : elle passe au-dessus.
	gardes=StaticBody3D.new()
	gardes.collision_layer=0 if pays else 1
	add_child(gardes)
	for nom in plan.troncons:
		var pts=[]
		for q in plan.troncons[nom]:pts.append(point(q))
		traces.append(pts)
		debut()
		troncon(pts)
		finir(nom)
	for nom in plan.tours_eau:
		debut()
		var t=plan.tours_eau[nom]
		var dehors=point(t.sens_barque).normalized()
		tour_eau(point(t.centre),dehors)
		if nom=="taverne_chez_toi":belvedere(point(t.centre)+U*H,dehors)
		finir(nom)
	for nom in plan.portes:
		debut()
		var sud=nom=="sud"
		var a=point(plan.tours_portes[nom+("_ouest" if sud else "_sud")].centre)
		var b=point(plan.tours_portes[nom+("_est" if sud else "_nord")].centre)
		var d=Vector3.FORWARD if sud else (Vector3.LEFT if nom=="est" else Vector3.RIGHT)
		porte(a,b,d,nom)
		for p in [a,b]:
			var t=plan.tours_portes[nom+(("_ouest" if p==a else "_est") if sud else ("_sud" if p==a else "_nord"))]
			tour(p,d,(p-b if p==a else p-a).normalized(),t.escalier)
		finir("porte_"+nom)
	for nom in plan.escaliers_droits:
		debut()
		escalier_droit(plan.escaliers_droits[nom])
		finir("escalier_"+nom)
	assert(triangles<=20000)
	if not pays:
		var coteaux=preload("res://ville/muraille/coteaux.gd").new()
		paysage=coteaux.installer(self)
		assert(paysage<=2000)

func debut():
	surf=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	compte=0

func finir(n):
	var obj=MeshInstance3D.new()
	obj.name=n
	surf.index()
	obj.mesh=surf.commit()
	obj.material_override=mat
	obj.visibility_range_end=175.
	add_child(obj)
	triangles+=compte

func tri(a,b,c,col,face):
	var normal=(b-a).cross(c-a).normalized()
	if normal.dot(face)<0:
		normal=-normal
		var tmp=b
		b=c
		c=tmp
	var ton=col*(.83+.18*normal.dot(Vector3(-.6,.72,-.34)))
	ton.a=.5 if decor else 1.
	surf.set_color(ton)
	surf.set_normal(normal)
	surf.add_vertex(a)
	surf.add_vertex(c)
	surf.add_vertex(b)
	compte+=1

func quad(a,b,c,d,col,face):
	tri(a,b,c,col,face)
	tri(a,c,d,col,face)

func bloc(p,x,y,z,col,bas=false):
	var a=p-(x+z+y)*.5
	var b=a+x
	var c=b+z
	var d=a+z
	quad(a,b,b+y,a+y,col,-z)
	quad(b,c,c+y,b+y,col,x)
	quad(c,d,d+y,c+y,col,z)
	quad(d,a,a+y,d+y,col,-x)
	quad(a+y,b+y,c+y,d+y,col,U)
	if bas:quad(a,b,c,d,col,-U)

func boite(p,x,y,z,cible=corps):
	if pays and (p.y>8. or p.y<1.):return
	var forme=CollisionShape3D.new()
	forme.shape=BoxShape3D.new()
	forme.shape.size=Vector3(x.length(),y.length(),z.length())
	forme.transform=Transform3D(Basis(x.normalized(),y.normalized(),x.cross(y).normalized()),p)
	cible.add_child(forme)

func garde(a,b,largeur=.34,hauteur=1.55):
	var x=b-a
	boite((a+b)*.5+U*hauteur*.5,x.normalized()*(x.length()+.045),U*hauteur,x.normalized().cross(U)*largeur,gardes)

func parapet(a,b,merlons=true):
	var x=b-a
	var z=x.normalized().cross(U)
	var p=(a+b)*.5
	garde(a,b,.4)
	bloc(p+U*.35,x,U*.7,z*.4,MIEL)
	bloc(p+U*.735,x,U*.09,z*.42,CREME)
	if merlons:
		var n=maxi(1,roundi(x.length()/1.55))
		for i in n:
			bloc(a+x*((i+.5)/n)+U*1.09,x*.51/n,U*.62,z*.4,CREME)

func bande(a,b,na,nb,h,k,r,col):
	for s in [-1,1]:
		var p=a+na*s*r
		var q=b+nb*s*r
		quad(p+U*h,q+U*h,q+U*k,p+U*k,col,na*s)
	quad(a-na*r+U*k,b-nb*r+U*k,b+nb*r+U*k,a+na*r+U*k,col,U)

func troncon(ligne):
	var pts=ligne.duplicate()
	var sortie=[]
	for i in [0,-1]:
		var j=1 if i==0 else -2
		var eau=false
		var travers=Vector3.ZERO
		for t in plan.tours_eau.values():
			if point(t.centre)==pts[i]:
				eau=true
				travers=point(t.sens_barque).normalized().cross(U)
		var distance=2.82 if eau else 2.26
		var centre=pts[i]
		while pts[j].distance_to(centre)<distance+.18:pts.remove_at(j)
		if eau:
			var axe=centre.direction_to(pts[j])
			if axe.dot(travers)<0:travers=-travers
			pts[i]=centre+travers*2.82
			while (pts[j]-centre).dot(travers)<3.05:pts.remove_at(j)
		else:
			var axe=Vector3.BACK if centre.z<30. else Vector3.RIGHT*signf(centre.x)
			while pts[j].distance_to(centre)<4.2:pts.remove_at(j)
			pts[i]=centre+axe*distance
			var fin=centre+axe*3.35
			for q in plan.tours_portes.values():
				if point(q.centre)==centre and q.escalier:
					sortie.append(pts[i])
			pts.insert(1 if i==0 else pts.size()-1,fin)
	ligne.assign([ligne.front()]+pts+[ligne.back()])
	var normales=[]
	for i in pts.size():
		var a=pts[maxi(i-1,0)]
		var b=pts[i]
		var c=pts[mini(i+1,pts.size()-1)]
		var n=(b-a).normalized().cross(U)
		var m=(c-b).normalized().cross(U)
		normales.append((n+m)/(1.+n.dot(m)))
	for i in range(1,pts.size()):
		var a=pts[i-1]
		var b=pts[i]
		var n=normales[i-1]
		var m=normales[i]
		var axe=(b-a).normalized()
		var ext=axe.cross(U)
		bande(a,b,n,m,-2.,H,1.3,CREME)
		bande(a,b,n,m,-1.7,.34,1.44,MIEL)
		bande(a,b,n,m,6.99,7.23,1.44,MIEL)
		bande(a,b,n,m,7.23,7.34,1.42,BLEU)
		bande(a,b,n,m,7.34,7.56,1.49,CREME)
		boite((a+b)*.5+U*3.1,axe*(a.distance_to(b)+.38),U*9.,ext*2.6)
		for s in [-1,1]:
			if s==-1 and (a in sortie or b in sortie):continue
			# Créneaux côté pays seulement : muret bas côté ville, pour la vue.
			percer(a+n*(s*1.1)+U*H,b+m*(s*1.1)+U*H,s==1)

# Voûte et claveaux. Le rectangle sous la naissance de l'arc est libre.
func voute(p,t,d,r,y,haut,epaisseur):
	var z=d*epaisseur*.5
	for i in 10:
		var a=PI*i/10
		var b=PI*(i+1)/10
		var n=t*cos(a)+U*sin(a)
		var m=t*cos(b)+U*sin(b)
		var u=p+U*y+n*r
		var v=p+U*y+m*r
		quad(u-z,u+z,v+z,v-z,MIEL,-n)
		for s in [-1,1]:
			var f=z*s
			quad(u+f,v+f,v+f+U*(haut-v.y),u+f+U*(haut-u.y),CREME,d*s)
			f+=d*.035*s
			quad(u+f,v+f,v+f+m*.24,u+f+n*.24,MIEL if i%2 else CREME*.94,d*s)
	boite(p+U*(haut+y+r)*.5,t*2*r,U*(haut-y-r),d*epaisseur)

# Même seuil dans les deux scènes. La normale pointe vers le pays.
static func seuil(nom):
	var sud=nom=="sud"
	var tours=DONNEES.data.tours_portes
	var a=point(tours[nom+("_ouest" if sud else "_sud")].centre)
	var b=point(tours[nom+("_est" if sud else "_nord")].centre)
	var x=(b-a).normalized()
	var dehors=x.cross(U)
	if nom=="ouest":dehors=-dehors
	return Transform3D(Basis(U.cross(dehors),U,dehors),(a+b)*.5)

var chene=ShaderMaterial.new()
func battants(nom):
	var pose=seuil(nom)
	var bois=SurfaceTool.new()
	bois.begin(Mesh.PRIMITIVE_TRIANGLES)
	chene.shader=preload("res://ville/muraille/battants.gdshader")
	# Deux faces par battant, jointives sur l'axe. Les arcs reprennent
	# exactement les dix cordes de la voûte, avec une feuillure de 3 cm.
	for cote in [-1,1]:
		for i in 10:
			var a=PI*i/10.
			var b=PI*(i+1)/10.
			var p=Vector3(2.56*cos(a),3.55+2.56*sin(a),.12*cote)
			var q=Vector3(2.56*cos(b),3.55+2.56*sin(b),.12*cote)
			var bas=Vector3(p.x,-.32,p.z)
			var fin=Vector3(q.x,-.32,q.z)
			for v in [bas,p,q,bas,q,fin]:
				bois.set_normal(Vector3.BACK*cote)
				bois.set_uv(Vector2(v.x,v.y))
				bois.add_vertex(v)
		for signe in [-1,1]:
			var centre=Vector3(.39*signe,2.24,.19*cote)
			for i in 12:
				var a=Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/12.)
				var b=Vector3.RIGHT.rotated(Vector3.BACK,TAU*(i+1)/12.)
				for v in [a*.12,a*.17,b*.17,a*.12,b*.17,b*.12]:
					bois.set_normal(Vector3.BACK*cote)
					bois.set_uv(Vector2(10.+v.length(),v.y))
					bois.add_vertex(centre+v)
	bois.index()
	var vantaux=MeshInstance3D.new()
	vantaux.name="Battants_"+nom
	vantaux.mesh=bois.commit()
	vantaux.material_override=chene
	vantaux.transform=pose
	add_child(vantaux)
	triangles+=vantaux.mesh.get_faces().size()/3
	boite(pose.origin+U*2.9,pose.basis.x*5.06,U*6.2,pose.basis.z*.26)

func porte(a,b,d,nom):
	battants(nom)
	var x=(b-a).normalized()
	var z=x.cross(U)
	var p=(a+b)*.5
	var l=a.distance_to(b)
	voute(p,x,z,2.53,3.55,7.52,2.6)
	for s in [-1,1]:
		var pied=p+x*s*3.03
		bloc(pied+U*3.18,x*1.,U*8.74,z*2.6,CREME)
		boite(pied+U*3.3,x*1.,U*8.6,z*2.6)
		for h in [1.32,3.48]:
			bloc(pied+U*h,x*1.13,U*.24,z*2.98,MIEL)
			bloc(pied+U*(h+.14),x*1.14,U*.075,z*3.,BLEU)
		bloc(p+z*1.35*s+U*6.65,x*.78,U*.77,z*.13,BLEU)
		bloc(p+z*1.43*s+U*6.65,(x+U)*.22,(U-x)*.22,z*.09,OR,true)
		var centre=p+z*1.1*s+U*H
		parapet(centre-x*(l*.5-2.36),centre+x*(l*.5-2.36))
	for h in [7.03,7.36]:
		bloc(p+U*h,x*(l-4.6),U*.18,z*2.86,MIEL if h<7.2 else BLEU)
	bloc(p+U*7.54,x*(l-4.4),U*.12,z*2.6,CREME)

# Profil octogonal, avec une travée centrale libre dans les tours de canal.
func prisme(p,t,d,profil,h,k,col):
	var centre=Vector3.ZERO
	var pts=[]
	for v in profil:
		var q=p+t*v[0]+d*v[1]
		pts.append(q)
		centre+=q
	centre/=pts.size()
	for i in pts.size():
		var a=pts[i-1]
		var b=pts[i]
		var n=(a-b).cross(U)
		quad(a+U*h,b+U*h,b+U*k,a+U*k,col,n*n.dot(a-centre))
		if is_equal_approx(k,H):tri(centre+U*(k+.012),a+U*(k+.012),b+U*(k+.012),col,U)
		else:tri(centre+U*k,a+U*k,b+U*k,col,U)

func octogone(p,t,d,r,h,k,col,limite=10.):
	var a=r*.414214
	var b=minf(limite,r)
	var c=r+a-b
	prisme(p,t,d,[[-r,-a],[-a,-r],[a,-r],[r,-a],[r,a],[c,b],[-c,b],[-r,a]],h,k,col)

func tour_eau(p,d):
	var t=d.cross(U)
	for s in [-1,1]:
		var profil=[[1.3,-3.23],[1.34,-3.23],[3.23,-1.34],[3.23,1.34],[1.34,3.23],[1.3,3.23]]
		prisme(p,t*s,d,profil,-2.,H,CREME)
		boite(p+t*s*2.25+U*3.,t*1.9,U*9.2,d*2.75)
		boite(p+t*s*1.77+U*3.,t*.94,U*9.2,d*4.68)
	voute(p,t,d,1.3,2.2,7.36,6.46)
	octogone(p,t,d,3.23,3.82,H,CREME)
	boite(p+U*5.7,t*6.32,U*3.8,d*2.77)
	boite(p+U*5.7,t*2.77,U*3.8,d*6.32)
	boite(p+U*5.7,t*4.52,U*3.8,d*4.52)
	couronne(p,t,d,3.23,false,true)

func tour(p,d,axe,escalier):
	var t=d.cross(U)
	if t.dot(axe)<0:t=-t
	var limite=1.31 if escalier else 3.
	octogone(p,t,d,2.77,-2.,H,CREME,limite)
	boite(p+d*(limite-2.77)*.5+U*3.,t*2.34,U*9.2,d*(limite+2.77))
	boite(p+U*3.,t*5.54,U*9.2,d*2.32)
	boite(p-d*.53+U*3.,t*4.6,U*9.2,d*3.66)
	if escalier:escalier_tour(p,t,d)
	couronne(p,t,d,2.77,escalier,false)

func couronne(p,t,d,r,escalier,eau):
	equipement(p,t,d if eau else -d,r)
	var limite=1.31 if escalier else 4.
	octogone(p,t,d,r+.13,6.94,7.16,MIEL,limite)
	octogone(p,t,d,r+.15,7.16,7.32,BLEU,limite)
	octogone(p,t,d,r+.2,7.32,7.56,CREME,limite)
	for s in [-1,1]:
		if s==1 and escalier:continue
		var rayon=r*.414214
		var m=p+d*r*s
		for i in [-1,1]:
			var pilier=m+t*i*(rayon-.13)-d*s*.14
			bloc(pilier+U*9.24,t*.38,U*3.38,d*.43,CREME)
			bloc(pilier+U*9.45,t*.49,U*.16,d*.55,OR)
			boite(pilier+U*9.2,t*.38,U*3.2,d*.4)
		voute(m-d*s*.14,t,d,rayon-.29,9.52,10.97,.41)
		# Écusson en faïence suspendu sous l'arcade.
		bloc(m+U*6.12+d*.034*s,t*.96,U*1.52,d*.085,BLEU)
		bloc(m+U*6.9+d*.084*s,t*1.16,U*.105,d*.14,OR)
		bloc(m+U*6.13+d*.1*s,(t+U)*.32,(U-t)*.32,d*.06,OR,true)
		for j in [-1,1]:
			var q=p+(d*s+t*j)*(r*.7071)
			bloc(q+U*4.85,(t*j-d*s)*.164,U*1.24,(d*s+t*j)*.055,Color("584331"))
	# Arc de la cage d'escalier côté ville.
	if escalier:
		for j in [-1,1]:
			var u=p+t*j*1.66+d*1.03
			bloc(u+U*9.21,t*.32,U*3.28,d*.35,CREME)
			boite(u+U*9.21,t*.32,U*3.28,d*.35)
		voute(p+d*1.03,t,d,1.5,9.16,10.98,.32)
		for j in [-1,1]:
			bloc(p+t*j*1.62+d*1.72+U*10.79,t*.38,U*.32,d*1.8,MIEL,true)
	# Couronnement ajouré. La lumière entre par le haut.
	for i in 8:
		var n=d*cos(i*PI/4)+t*sin(i*PI/4)
		var x=n.cross(U)
		var c=p+n*(r-.13)
		boite(c+U*11.44,x*r*.84,U*1.14,n*.54)
		bloc(c+U*11.04,x*r*.84,U*.36,n*.5,MIEL,true)
		bloc(c+U*11.23,x*r*.85,U*.13,n*.57,BLEU)
		bloc(c+U*11.65,x*.79,U*.7,n*.46,CREME)
		bloc(c+U*11.94,x*.85,U*.12,n*.53,OR)
	# Relier les deux joues de chaque tronçon aux protections périphériques.
	var bouts=[]
	for ligne in traces:
		for i in [0,-1]:
			if ligne[i]!=p:continue
			var j=1 if i==0 else -2
			while ligne[j].distance_to(p)<2.99:j+=1 if i==0 else -1
			if escalier:bouts.append(t)
			elif eau:
				var depart=p+t*signf(t.dot(ligne[j]-p))*2.82
				bouts.append(depart.direction_to(ligne[j]))
			else:bouts.append(p.direction_to(ligne[j]))
	if not eau:bouts.append(-t)
	if bouts.size()==1:
		bouts.append(t)
		parapet(p+t*2.51+U*H-d*1.15,p+t*2.51+U*H+d*1.15)
	for s in [-1,1]:
		if escalier and s==1:
			parapet(p-t*2.38+d*1.09+U*H,p+t*1.79+d*1.09+U*H,false)
			continue
		var m=p+d*s*(r-.23)+U*H
		for x in bouts:
			var n=x.cross(U)
			if n.dot(d)*s<0:n=-n
			var fin=p+x*(2.82 if eau else 2.26)+n*1.1+U*H
			if eau:fin=p+t*signf(t.dot(x))*2.82+n*1.1+U*H
			var coin=m+t*signf(x.dot(t))*(r*.39)
			parapet(m,coin,false)
			parapet(coin,fin,false)

# Trois volées parallèles. La surface physique est une rampe sans ressaut.
func escalier_tour(p,t,d):
	var w=1.15 if p.x< -70. else 1.36
	# Dégager le retour entre la pointe de la caserne et la tour sud-ouest.
	if p.z>80. and p.x<0.:w=1.10
	var h=H/3.
	var l=3.76
	var trajet=[]
	for i in 3:
		var x=t*(1 if i!=1 else -1)
		var a=p+d*(1.31+w*(2.5-i))-x*l*.5+U*h*i
		var b=a+x*l+U*h
		var pente=(b-a).normalized()
		var haut=(U*l-x*h).normalized()
		var palier=a-x*w*.5
		if i==0:
			trajet.append(palier+d*.63)
			trajet.append(palier)
		trajet.append(a)
		trajet.append(b)
		var fin=b+x*w*.5
		trajet.append(fin)
		if i<2:trajet.append(fin-d*w)
		boite((a+b)*.5-haut*.13,pente*a.distance_to(b),haut*.26,d*w)
		for j in 14:
			var q=a.lerp(b,(j+.5)/14.)
			var taille=q.y+h/28.+1.6
			bloc(q-U*(taille*.5-h/28.),x*(l/14.),U*taille,d*w,CREME if j%2 else CREME*.93)
		for j in [-1,1]:
			var bord=d*j*w*.5
			if j==1 or i==2:
				var bas=a+bord
				var sommet=b+bord
				quad(bas-U*bas.y,sommet-U*sommet.y,sommet+U*.72,bas+U*.72,MIEL,d*j)
				quad(bas,sommet,sommet+U*.72,bas+U*.72,CREME,-d*j)
				bloc((a+b)*.5+bord+U*.76,b-a,U*.12,d*.17,OR,true)
				boite((a+b)*.5+bord+U*.45,pente*a.distance_to(b),haut*.81,d*.11)
		var taille=b.y+1.6
		var large=w if i==2 else w*2
		var sol=fin-d*(large-w)*.5
		bloc(sol-U*taille*.5,x*w,U*taille,d*large,CREME)
		boite(sol-U*taille*.5,x*w,U*taille,d*large)
		parapet(fin+(x+d)*w*.5,fin+(x+d)*w*.5-d*large,false)
		parapet(fin+(x+d)*w*.5,fin+(d-x)*w*.5,false)
		if i<2:parapet(fin+(x-d*3)*w*.5,fin+(-x-d*3)*w*.5,false)
	# Ouverture vers la coursive.
	trajet.append(p+t*(1.88+w*.5)+U*H)
	trajet.append(p+U*H)
	montees.append(trajet)

# Ouvre le parapet au droit de chaque palier haut.
func percer(a,b,merlons):
	for e in plan.escaliers_droits.values():
		var bas=point(e.bas)
		var d=bas.direction_to(point(e.haut))
		var u=point(e.haut)+U*H+d*.1
		var v=point(e.haut)+U*H+d*(e.palier-.1)
		var x=(b-a).normalized()
		var s=(u-a).dot(x)
		var t=(v-a).dot(x)
		if s>t:
			var w=s;s=t;t=w
		var l=a.distance_to(b)
		if absf((u-a).dot(x.cross(U)))>e.largeur or t<=0. or s>=l:continue
		if s>.25:parapet(a,a+x*s,merlons)
		if t<l-.25:parapet(a+x*t,b,merlons)
		return
	parapet(a,b,merlons)

func escalier_droit(e):
	var a=point(e.bas)
	var b=point(e.haut)+U*H
	var plat=point(e.haut)-a
	var x=plat.normalized()
	var l=plat.length()
	var z=point(e.vers_ville).normalized()
	var w=e.largeur
	var pente=(b-a).normalized()
	var haut=(U*l-x*H).normalized()
	# Les marches entrent de 90 cm dans le mur : aucune fente où le héros se coince.
	var fond=z*(w*.5+.9)
	boite((a+b)*.5-haut*.13-z*.45,pente*a.distance_to(b),haut*.26,z*(w+.9))
	# Plein sous la rampe : on ne traverse pas le flanc de l'escalier.
	var plein=CollisionShape3D.new()
	var solide=ConvexPolygonShape3D.new()
	var pts=PackedVector3Array()
	for cote in [-fond,z*w*.5]:
		for q in [a,b,b-U*H]:pts.append(q+cote)
	solide.points=pts
	plein.shape=solide
	corps.add_child(plein)
	# Un seul appui parallèle à la pente le long des tronçons du rempart sud.
	if e.bas[0]>0 and e.bas[0]<70:
		boite((a+b)*.5-x*1.45-z*1.17-U*.12,x*(l+2.9),U*7.7,z*.22)
	# Raccord tangent au premier tronçon courbe du mur est.
	if e.bas[0]>70:
		boite(a+x*2.35-z*1.49+U*2.5,x*5.2,U*5.1,z*.52)
	var n=42
	# Une joue triangulaire et les dents des marches de chaque côté.
	# Pas de parois internes entre deux marches.
	var demi=z*w*.5
	var pas=x*l/n
	var levee=U*H/n
	for s in [-1,1]:
		var cote=demi*s
		tri(a+cote,a+plat+cote,b+cote,CREME,z*s)
	for j in n:
		var q=a.lerp(b,float(j)/n)
		quad(q-fond,q+demi,q+demi+levee,q-fond+levee,CREME,-x)
		q+=levee
		quad(q-fond,q+demi,q+demi+pas,q-fond+pas,CREME,U)
		for s in [-1,1]:
			var coin=q+demi*s
			tri(coin-levee,coin,coin+pas,CREME,z*s)
	# Le flanc plein empêche de passer sous la rampe depuis le jardin.
	for j in 12:
		var h=H*j/12.
		if j>0:boite(a+plat*(j+.5)/12.+U*h*.5,x*l/12.,U*h,z*(w-.02))
	reserve(a+demi+x*8.6,-x,z)
	var bord=z*(w*.5-.12)
	for j in 6:
		var u=a.lerp(b,j/6.)+bord
		var v=a.lerp(b,(j+1)/6.)+bord
		for c in [-1,1]:
			quad(u-U*.1+z*.12*c,v-U*.1+z*.12*c,v+U*.8+z*.12*c,u+U*.8+z*.12*c,CREME,z*c)
		bloc((u+v)*.5+U*.84,v-u,U*.1,z*.34,OR,true)
	boite((a+b)*.5+bord+haut*.45,pente*a.distance_to(b),haut*1.,z*.24,gardes)
	var c=b+x*e.palier*.5
	bloc(c-U*H*.5-z*.3,x*e.palier,U*H,z*(w+.6),CREME)
	boite(c-U*H*.5-z*.3,x*e.palier,U*H,z*(w+.6))
	parapet(b+bord,b+x*e.palier+bord,false)
	parapet(b+x*(e.palier-.12)+bord,b+x*(e.palier-.12)-z*w*.5,false)
	montees.append([a-x*1.2,a,a.lerp(b,.25),a.lerp(b,.5),a.lerp(b,.75),b,c,c-z*2.6])

# Décors opaques intégrés à la surface du tronçon. La couleur d'alpha
# distingue le bois et le métal de la pierre dans la matière existante.
const CHENE=Color("a85827")
const FER=Color("323042")
const LAITON=Color("efab41")

func tube(a,b,r,s,col,n=6,ferme=false):
	var axe=a.direction_to(b)
	var x=axe.cross(Vector3.RIGHT if absf(axe.x)<.8 else U).normalized()
	for i in n:
		var y=x.rotated(axe,TAU/n)
		quad(a+x*r,a+y*r,b+y*s,b+x*s,col,x+y)
		if ferme:tri(b,b+y*s,b+x*s,col,axe)
		x=y

func equipement(p,t,d,r):
	decor=true
	var pied=p+d*(r-.13)+U*12.
	var haut=pied+U*2.16
	tube(pied,haut,.061,.041,CHENE,4)
	tube(haut-U*.07,haut+U*.09,.093,.05,LAITON,4,true)
	var fil=haut-U*.17
	var pli=fil+t*.73+d*.15-U*.1
	quad(fil,pli,pli-U*.56,fil-U*.91,BLEU,d)
	tri(pli,pli-U*.56,fil+t*1.72-U*.39,Color("155cc5"),d)
	quad(fil+t*.08+d*.031,fil+t*.16+d*.047,fil+t*.16+d*.047-U*.84,fil+t*.08+d*.031-U*.86,OR,d)
	# Lanterne sur la face intérieure du pilier, en dehors du passage.
	var q=p+d*(r-.61)+t*(r*.414214-.13)+U*9.03
	bloc(q+U*.36+d*.16,t*.07,U*.07,d*.49,FER)
	tube(q-U*.22,q+U*.22,.189,.189,Color("ffdc6b")*1.35,6)
	tube(q+U*.22,q+U*.36,.24,.067,FER,6)
	tube(q-U*.22,q-U*.31,.22,.115,FER,6,true)
	for j in 3:
		var v=q+d.rotated(U,TAU*j/3.)*.184
		tube(v-U*.22,v+U*.22,.02,.02,FER,3)
	decor=false

func belvedere(p,d):
	decor=true
	var t=d.cross(U)
	var banc=p+d*2.19-t*.68
	for i in 3:bloc(banc+U*.47+d*(i-1)*.164,t*1.49,U*.1,d*.15,CHENE)
	for s in [-1,1]:
		var pied=banc+t*.55*s
		bloc(pied+U*.21,t*.126,U*.43,d*.44,FER)
		bloc(pied+U*.69-d*.19,t*.08,U*.64,d*.068,FER)
	for h in [.73,.94]:bloc(banc+U*h-d*.19,t*1.49,U*.16,d*.08,CHENE)
	boite(banc+U*.47,t*1.47,U*.94,d*.47,gardes)
	var base=p+d*2.22+t*.78
	var centre=base+U*1.39
	for j in 3:
		tube(base+d.rotated(U,TAU*j/3.)*.34,centre,.049,.063,CHENE,4)
	var axe=(d+U*.16-t*.08).normalized()
	tube(centre-axe*.51,centre+axe*.5,.087,.164,LAITON,10)
	tube(centre-axe*.45,centre-axe*.61,.099,.098,FER,8,true)
	tube(centre+axe*.44,centre+axe*.54,.185,.185,FER,10,true)
	tube(centre+axe*.54,centre+axe*.55,.148,.148,Color("53acbf"),8,true)
	boite(base+U*.69,t*.46,U*1.38,d*.51,gardes)
	decor=false

func reserve(p,t,d):
	decor=true
	bloc(p+U*1.24+d*.022,t*1.78,U*2.48,d*.11,FER)
	for j in 8:
		var q=p+t*(j-3.5)*.181+d*.093
		quad(q-t*.088,q+t*.088,q+t*.088+U*2.24,q-t*.088+U*2.24,CHENE if j%2 else Color("bb6931"),d)
	for s in [-1,1]:
		bloc(p+U*1.2+t*s*.825+d*.09,t*.16,U*2.4,d*.16,LAITON)
		bloc(p+U*(1.15+s*.74)+d*.117,t*1.44,U*.139,d*.065,FER)
	bloc(p+U*2.37+d*.11,t*1.98,U*.2,d*.23,CHENE)
	bloc(p+U*1.12+t*.51+d*.19,t*.09,U*.34,d*.14,LAITON)
	for v in [Vector2(1.59,.53),Vector2(2.58,.62),Vector2(3.58,.51)]:
		var q=p+t*v.x+d*v.y
		var h=1.12 if v.y<.6 else .93
		tube(q,q+U*h*.51,.37,.45,CHENE,9)
		tube(q+U*h*.51,q+U*h,.45,.37,Color("bf7437"),9,true)
		for y in [.18,.82]:
			tube(q+U*(y*h-.04),q+U*(y*h+.04),.419,.419,FER,9)
		boite(q+U*h*.5,t*.76,U*h,d*.76,gardes)
	decor=false
