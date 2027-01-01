extends Node3D
## Le port emploie les mêmes fenêtres, enduits et bois que les îlots.
const F=preload("res://ville/jardin/facades.gd")
const M=F.M
const Y=Vector3.UP
const OUEST=1<<13
var ilot

func construire(q):
	ilot=q
	var simple=preload("res://ville/corrections_v53.json").data.maison_simple_taverne
	maison("MaisonSimple",simple.contour,simple.hauteur_y-1.48,3,0,[2])
	# Sommets dans le sens horaire. Les limites mitoyennes suivent les
	# murs d'Arcades et le léger biais de la rangée Volets / Terrasse.
	maison("Nord",[[-41.1,-3.3],[-37.6,-1.2],[-36.4,-.3],[-35.3,1.58],[-41.1,1.58]],7.9,0,4,[0,2])
	maison("Sud",[[-40.6,21.85],[-34.7,21.33],[-35.9,24.],[-38.7,27.6],[-39.2,27.2],[-40.8,24.4]],6.8,5,5,[1,2])
	maison("Passage",[[-40.65,7.68],[-35.69,7.68],[-35.69,11.95],[-40.65,12.39]],9.52,3,-1,[],4.5)

func maison(nom,points,h,c,porte,canal,base=0.):
	var corps=StaticBody3D.new()
	corps.name=nom
	corps.collision_layer=3
	add_child(corps)
	var pol=ilot.trace(points)
	ilot.solide(corps,pol,base,h)
	var m=M.new(false)
	var lot=SurfaceTool.new()
	var centre=Vector3.ZERO
	for p in points:centre+=F.point(p)/points.size()
	var sommet=centre+Y*(h+1.48)
	for k in points.size():
		var a=F.point(points[k])
		var b=F.point(points[(k+1)%points.size()])
		var u=(a-b).normalized()
		var t=Transform3D(Basis(u,Y,u.cross(Y)),(a+b)*.5+Y*base)
		var l=a.distance_to(b)
		m.bouchon(b+Y*h,a+Y*h,sommet,M.COBALT,1 if absf(u.x)>.7 else 6)
		m.poutre(a+Y*h,sommet,.1,M.BLEU)
		if nom=="MaisonSimple" and k==3:
			# Un seul pignon sur le raccord avec Volets11.
			m.face(b,a,a+Y*h,b+Y*h,Color(F.MURS[c]),4)
		elif (nom=="Nord" and k==3) or (nom=="Sud" and k==0) or (base>0 and k%2==0) or l<1.8:
			m.face(b+Y*base,a+Y*base,a+Y*h,b+Y*h,Color(F.MURS[c]),4)
		else:
			lot.append_from(F.mur(c,k,l,h-base,base>0,k in canal,k==porte),0,t)
		if base>0:
			m.bouchon(a+Y*base,b+Y*base,centre+Y*base,M.TECK,1)
			m.bouchon(b+Y*base,a+Y*base,centre+Y*base,M.TECK,1)
	if base>0:
		for i in 6:
			var x=-40.55+.95*i
			m.bloc(Vector3(x,4.41,9.98),Vector3(.17,.18,4.68),M.BRUN)
	lot.append_from(m.finir(),0,Transform3D.IDENTITY)
	ilot.lot(corps,lot.commit(),F.MAT).layers=OUEST
