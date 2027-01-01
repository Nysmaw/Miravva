extends RefCounted
# Décor de la scène de ville uniquement. La brume de l'environnement
# adoucit les deux lignes de crête. Aucun volume de collision ou d'ombre.
const Y=Vector3.UP
const CENTRE=Vector3(0,0,9)
const PAS=64
var surface=SurfaceTool.new()

func sommet(p,c):
	c.a=.25
	surface.set_color(c)
	surface.add_vertex(p)

func relief(a,b,c,teinte):
	sommet(a,teinte[0])
	sommet(b,teinte[1])
	sommet(c,teinte[2])

func onde(a,loin):
	return 9.+4.*cos(11.*a)+2.*sin(18.*a) if not loin else 17.+6.*sin(8.*a)+3.*cos(19.*a)

func direction(a):
	return Vector3(sin(a),0,cos(a))

func colline(loin):
	var precedent=[]
	for i in PAS+1:
		var a=lerpf(-1.83,1.83,float(i)/PAS)
		var d=direction(a)
		var pied=132. if loin else 104.
		var h=onde(a,loin)*smoothstep(0.,.28,1.83-absf(a))
		var teinte=Color("719589") if loin else Color("94b953")
		var ligne=[]
		for j in 4:
			var r=pied+[0.,10.,19.,25.][j]+2.*cos(7.*a)
			var p=CENTRE+d*r+Y*(h*[0.,.46,.86,1.][j]-.45)
			var c=teinte.lerp(Color("dbe790") if not loin else Color("a6c1ac"),j*.155+.095*sin(a*13.))
			if i and j:
				var u=precedent[j-1]
				var v=precedent[j]
				var w=ligne[j-1]
				relief(u[0],v[0],p,[u[1],v[1],c])
				relief(u[0],p,w[0],[u[1],c,w[1]])
			ligne.append([p,c])
		precedent=ligne

func arbre(p,h,d,c):
	var t=d.cross(Y)
	var bois=Color("785238")
	var tronc=p+Y*h*.58
	relief(p-t*.32,p+t*.32,tronc,[bois,bois,bois])
	var ombre=c.darkened(.36)
	var clair=c.lerp(Color("d8e876"),.54)
	var haut=p+Y*h
	for i in 6:
		var x=direction(i*PI/3.)
		var y=direction((i+1)*PI/3.)
		var a=tronc+x*h*.29
		var b=tronc+y*h*.29
		var u=p+(Y*.84+x*.34)*h
		var v=p+(Y*.84+y*.34)*h
		var feuille=c.lerp(clair,.37-.33*x.x)
		relief(a,b,u,[ombre,ombre,feuille])
		relief(b,v,u,[ombre,feuille,feuille])
		relief(u,v,haut,[feuille,feuille,clair])
		relief(b,a,tronc-Y*.15*h,[ombre,ombre,ombre])

func installer(mur):
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	colline(false)
	colline(true)
	var rng=RandomNumberGenerator.new()
	rng.seed=562
	for i in 14:
		var a=-1.52+i*.23+rng.randf_range(-.035,.035)
		var d=direction(a)
		var p=CENTRE+d*rng.randf_range(94.,99.)
		for j in [-1,0,1]:
			var base=p+d.cross(Y)*j*3.1+d*rng.randf_range(-2.,2.)
			arbre(base-Y*.45,rng.randf_range(4.6,7.)+(1.6 if not j else 0.),d,Color("346a48") if j else Color("689444"))
	var lot=MeshInstance3D.new()
	lot.name="Coteaux"
	surface.index()
	lot.mesh=surface.commit()
	lot.material_override=mur.mat
	lot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mur.add_child(lot)
	return lot.mesh.get_faces().size()/3
