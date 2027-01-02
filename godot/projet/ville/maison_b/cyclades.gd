extends Node3D
const M=preload("res://chantier/atelier.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const BLANC=Color("fff9ee")
const OMBRE=Color("dad7ce")
const BLEU=Color("164bb5")
const AZUR=Color("2461cd")
const NUIT=Color("122f62")
const OR=Color("d89b3c")
const TERRE=Color("b45637")
const H=3.12
var m
var corps=StaticBody3D.new()
var rng=RandomNumberGenerator.new()
func _ready():
	corps.collision_layer=3
	add_child(corps)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://ville/maison_b/chaux.gdshader")
	mat.set_shader_parameter("crepi",preload("res://assets/peint_mur.jpg"))
	mat.set_shader_parameter("bois",preload("res://assets/peint_bois.jpg"))
	for fin in [true,false]:
		m=M.new(fin)
		rng.seed=1608
		architecture()
		escalier()
		bougainvillier()
		var lot=MeshInstance3D.new()
		lot.name="Chaux" if fin else "Silhouette"
		lot.mesh=m.finir()
		lot.material_override=mat
		if fin:lot.visibility_range_end=30.
		else:lot.visibility_range_begin=30.
		add_child(lot)

func boite(p,t,r=I):
	if not m.fin:return
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=t
	c.transform=Transform3D(r,p)
	corps.add_child(c)

# Angles adoucis à la chaux, avec un arrondi qui se referme sur le dessus.
func volume(p,w,h,d,rayon=.12):
	var n=7 if m.fin else 2
	var coins=[]
	for j in 4:
		var centre=p+Vector3((w*.5-rayon)*[1,1,-1,-1][j],0,(d*.5-rayon)*[1,-1,-1,1][j])
		for i in n+1:
			var u=Z.rotated(Y,PI*.5*(j+float(i)/n))
			coins.append([centre,u])
	for i in coins.size():
		var a=coins[i-1]
		var b=coins[i]
		var f=a[0]+a[1]*rayon
		var g=b[0]+b[1]*rayon
		var e=rayon*.53
		m.face(f,g,g+Y*(h-e),f+Y*(h-e),BLANC,4)
		f+=Y*(h-e)
		g+=Y*(h-e)
		for k in 4:
			var t=(k+1)*PI/8.
			var l=a[0]+a[1]*(rayon-e+e*cos(t))+Y*(h-e+e*sin(t))
			var r=b[0]+b[1]*(rayon-e+e*cos(t))+Y*(h-e+e*sin(t))
			m.face(f,g,r,l,BLANC,4)
			f=l
			g=r
		m.bouchon(p+Y*h,g,f,BLANC,4)
	boite(p+Y*h*.5,Vector3(w,h,d))

func architecture():
	volume(Vector3(.29,0,0),5.58,H,5.5,.19)
	volume(Vector3(0,H,-1.03),4.98,2.56,3.37,.135)
	volume(Vector3(.29,H,2.59),5.58,.89,.32)
	volume(Vector3(2.92,H,.07),.32,.89,4.78)
	volume(Vector3(-2.34,H,2.13),.32,.86,.89)
	# Voûte en berceau et bande de chaux en rive.
	var o=Vector3(0,H+2.54,0)
	var n=64 if m.fin else 24
	for i in n:
		var a=PI*i/n
		var b=PI*(i+1)/n
		var u=Vector3(2.47*cos(a),1.64*sin(a),0)
		var v=Vector3(2.47*cos(b),1.64*sin(b),0)
		var c=BLEU.lerp(AZUR,.25+.21*cos(a*3.))
		m.face(o+u-Z*2.72,o+v-Z*2.72,o+v+Z*.66,o+u+Z*.66,c,1)
		for z in [-2.731,.676]:
			m.bouchon(o+Z*z,o+u*1.013+Z*z,o+v*1.013+Z*z,BLANC,4)
			m.face(o+u*1.013+Z*z,o+v*1.013+Z*z,o+v*1.013+Z*(z-.15*sign(z)),o+u*1.013+Z*(z-.15*sign(z)),BLANC,4)
		if m.fin:
			for z in [-2.30,-1.80,-1.3,-.80,-.30,.20]:
				m.face(o+u*1.003+Z*z,o+v*1.003+Z*z,o+v*1.003+Z*(z+.02),o+u*1.003+Z*(z+.02),BLEU.darkened(.34),1)
	boite(o+Y*.64,Vector3(3.92,1.27,3.14))
	porte(Vector3(-.72,H,.66))

	fenetre(Vector3(1.57,1.51,2.75),0.,false)
	for s in [-1,1]:
		fenetre(Vector3(2.49*s,H+1.26,-1.),s*PI/2,true)
		fenetre(Vector3(1.37*s,4.35,-2.716),PI,true)
		fenetre(Vector3(1.6*s,1.56,-2.75),PI,false)
	fenetre(Vector3(3.08,1.51,-.72),PI/2,false)

func embrasure(p,r,w,h):
	# Tableaux en biais, avec linteau ombré et appui lumineux.
	var a=r.x*w*.5
	var b=Y*h*.5
	var u=a+r.x*.125
	var v=b+Y*.12
	var q=p+r.z*.146
	var g=p+r.z*.05
	for k in [-1,1]:
		m.face(q+u*k-v,q+u*k+v,g+a*k+b,g+a*k-b,Color("d6c6bd") if k<0 else Color("f6e8d9"),3)
		m.face(q-u+v*k,q+u+v*k,g+a+b*k,g-a+b*k,Color("b49f92") if k>0 else BLANC,3)
		m.face(q+u*k-v,q+u*k+v,p+u*k+v,p+u*k-v,BLANC,4)
		m.face(q-u+v*k,q+u+v*k,p+u+v*k,p-u+v*k,BLANC,4)

func porte(p):
	embrasure(p+Y*1.15,I,1.34,2.08)
	m.bloc(p+Y*1.09+Z*.012,Vector3(1.48,2.25,.04),Color("bcab9a"),I,3)
	m.bloc(p+Y*1.08,Vector3(1.34,2.16,.073),NUIT,I,3)
	for i in 9:
		var b=p+X*(i-4)*.129+Y*1.038+Z*.067
		m.bloc(b,Vector3(.125,2.048,.052),BLEU.lerp(AZUR,.45+.26*sin(i*3.)),I)
	for s in [-1,1]:
		m.bloc(p+X*s*.62+Y*1.07+Z*.08,Vector3(.09,2.14,.135),BLEU)
		for h in [.37,1.67]:
			m.bloc(p+X*s*.51+Y*h+Z*.082,Vector3(.19,.035,.024),NUIT,I,3)
	m.bloc(p+Y*2.119+Z*.072,Vector3(1.34,.1,.138),AZUR)
	m.bloc(p+Y*.043+Z*.14,Vector3(1.37,.086,.34),OMBRE,I,4)
	m.anneau(p+X*.37+Y*.98+Z*.126,Z,.073,.018,OR)
	m.rond(p+X*.37+Y*1.05,p+X*.37+Y*1.05+Z*.144,.032,OR)

func fenetre(p,a,volets):
	var r=Basis(Y,a)
	var w=.89 if volets else .51
	var h=1.1 if volets else .94
	embrasure(p,r,w,h)
	m.bloc(p+r.z*.009,Vector3(w+.125,h+.15,.032),Color("b6a595"),r,3)
	m.bloc(p+r.z*.032,Vector3(w,h,.031),Color("102640"),r,3)
	for s in [-1,1]:
		m.bloc(p+r.z*.071+r.x*(s*w*.47),Vector3(.058,h,.071),BLEU,r)
		m.bloc(p+r.z*.067+Y*(s*h*.47),Vector3(w,.07,.07),BLEU,r)
		if volets:
			var b=p+r.x*(s*w*.9)+r.z*.196
			for i in 4:
				m.bloc(b+r.x*(i-1.5)*.11,Vector3(.106,h,.071),BLEU.lerp(AZUR,.21*i),r)
			for k in [-1,1]:
				m.bloc(b+Y*k*.376+r.z*.049,Vector3(.454,.064,.043),NUIT,r)
				if m.fin:
					for j in [-1,1]:
						m.bloc(b+Y*k*.376+r.z*.075+r.x*j*.16,Vector3(.028,.03,.013),OR,r,3)
	m.bloc(p+Y*.034+r.z*.065,Vector3(w,.04,.05),AZUR,r)
	m.bloc(p+r.z*.067,Vector3(.047,h,.06),AZUR,r)
	m.bloc(p-Y*(h*.5+.053)+r.z*.061,Vector3(w+.21,.098,.234),BLANC,r,4)

func centre(t):
	# Départ arrondi, puis palier le long de la terrasse.
	var x=-2.12-.58*smoothstep(.04,.32,t)-.99*smoothstep(.45,.83,t)+.38*smoothstep(.83,1.,t)
	return Vector3(x,0,5.08-4.00*t)
func hauteur(t,s):
	if s>0:return .07+1.05*sqrt(maxf(0.,1.-pow(1.-t/.288,2.)))
	return H*t+.82-.39*exp(-t*24.)+.16*cos(t*TAU*1.22)-.11*t
func bord(t,s):
	var ecart=.79
	if s<0:ecart+=.32*pow(sin(PI*t),2.)+.16*sin(TAU*t)
	return centre(t)+X*s*ecart
func escalier():
	var n=17
	var largeur=1.58
	for i in n:
		var a=centre(float(i)/n)
		var b=centre(float(i+1)/n)
		var bas=H*i/n
		var haut=H*(i+1)/n
		var u=X*largeur*.5
		var l=bord(float(i)/n,-1)
		var r=bord(float(i+1)/n,-1)
		var droit=a+u
		var fin=b+u
		if i>=10:droit.x=maxf(droit.x,-2.46)
		if i>=9:fin.x=maxf(fin.x,-2.46)
		if i>=4:
			m.face(droit,droit+Y*haut,fin+Y*haut,fin,BLANC,4)
		m.face(l+Y*bas,droit+Y*bas,droit+Y*haut,l+Y*haut,OMBRE,4)
		m.face(l+Y*haut,droit+Y*haut,fin+Y*haut,r+Y*haut,BLANC,4)
		m.poutre(l+Y*(haut-.024),droit+Y*(haut-.024),.057,BLANC,.058,4)
		# La pente physique suit les nez des marches.
		if m.fin:
			var col=CollisionShape3D.new()
			var forme=ConvexPolygonShape3D.new()
			var points=PackedVector3Array()
			for s in [-1,1]:
				points.append_array([a+u*s-Y*.04,b+u*s-Y*.04,a+u*s+Y*(bas+.085),b+u*s+Y*(haut+.085)])
			forme.points=points
			col.shape=forme
			corps.add_child(col)
	for s in [-1,1]:
		var fin=1. if s<0 else .288
		for i in 48:
			var t=fin*i/48.
			var t2=fin*(i+1)/48.
			var a=bord(t,s)
			var b=bord(t2,s)
			var h=hauteur(t,s)
			var k=hauteur(t2,s)
			for j in 12:
				var ra=PI*j/12.
				var rb=PI*(j+1)/12.
				var f=X*.146*cos(ra)+Y*.132*sin(ra)
				var g=X*.146*cos(rb)+Y*.132*sin(rb)
				m.face(a+Y*h+f,a+Y*h+g,b+Y*k+g,b+Y*k+f,BLANC,4)
				if i==0:m.bouchon(a+Y*h,a+Y*h+f,a+Y*h+g,BLANC,4)
				if i==47:m.bouchon(b+Y*k,b+Y*k+g,b+Y*k+f,BLANC,4)
			for d in [-.146,.146]:
				var u=X*d
				m.face(a+u,b+u,b+u+Y*k,a+u+Y*h,BLANC,4)
			if i==0:m.face(a-X*.146,a+X*.146,a+X*.146+Y*h,a-X*.146+Y*h,BLANC,4)
			if i==47:m.face(b-X*.146,b+X*.146,b+X*.146+Y*k,b-X*.146+Y*k,BLANC,4)
			if i%6==0:
				var q=bord(fin*(i+6)/48.,s)
				var v=q-a
				boite((a+q)*.5+Y*(h+.16)*.5,Vector3(.27,h+.16,v.length()+.04),Basis(Y,atan2(v.x,v.z)))
	volume(Vector3(-3.32,0,.03),1.66,H,2.1,.09)
	volume(Vector3(-4.11,0,.0),.29,H+.82,2.16)
	volume(Vector3(-3.31,0,-.94),1.62,H+.81,.28)

func bougainvillier():
	var racine=Vector3(2.33,H,2.09)
	var j=Color("ae5327")
	m.rond(racine,racine+Y*.47,.255,j,22,5)
	m.rond(racine+Y*.41,racine+Y*.54,.299,TERRE,24,5)
	m.rond(racine+Y*.532,racine+Y*.55,.248,M.BRUN,24,5)
	for k in 16:
		var az=k*2.4
		var rayon=Vector3(cos(az),0,sin(az))
		var coude=racine+Vector3(cos(az)*.56,1.18+.16*sin(k*1.6),.24+.14*sin(az))
		var bout=Vector3(3.29+.09*sin(az),3.88-.62*absf(sin(az)),1.92+.83*cos(az))
		if k==4:bout=Vector3(3.29,2.04,1.46)
		if k>=10:bout=Vector3(2.29+.74*cos(az),4.09+.13*sin(az),2.86)
		if k<4:bout=coude+rayon*.39+Y*.14
		var precedent=racine+Y*.52
		for i in 12:
			var u=(i+1)/12.
			var p=precedent
			if u<.5:p=(racine+Y*.52).lerp(coude,u*2.)
			else:p=coude.bezier_interpolate(coude+Y*.53+(bout-coude)*.46,bout+Y*(1.71 if k==4 else .61)+X*(.9 if k==4 else 0.),bout,2.*u-1.)
			m.poutre(precedent,p,.039-.027*u,Color("68371d"))
			precedent=p
			if i<3:continue
			for l in ((9 if k==4 else 13) if m.fin else 4):
				var t=rng.randf()*TAU
				var v=Vector3(cos(t),rng.randf_range(-.5,.9),sin(t))
				var b=p+v*rng.randf_range(.025,.109 if k==4 else .194)
				var cote=v.cross(Y).normalized()*.084
				var vert=Color("156334").lerp(Color("8eb43a"),rng.randf())
				m.bouchon(p,b+cote,b+v*.143,vert,5)
				m.bouchon(p,b+v*.143,b-cote,vert.darkened(.13),5)
				if rng.randf()>(.51 if k==4 else .76):continue
				var rose=Color("d5024e").lerp(Color("ff78a7"),rng.randf())
				var dir=v.normalized()
				for a in 3:
					var f=cote.rotated(dir,a*TAU/3)
					var g=f.cross(dir)*.61
					var e=b+f*.92+dir*.072
					m.face(b,e+g-f*.39,e+dir*.04,e-g-f*.39,rose.lightened(a*.061),6)
				if m.fin:m.bouchon(b+dir*.095,b+dir*.109+cote*.17,b+dir*.108+Y*.021,Color("fff1a3"),5)
