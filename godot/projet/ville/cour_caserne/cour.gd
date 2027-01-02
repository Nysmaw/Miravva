extends Node3D
const M=preload("res://chantier/atelier.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const PAILLE=Color("df9e42")
const CORDON=Color("8a522b")
const LIN=Color("f7deaa")
const MER=Color("144b93")
const ROUGE=Color("bc452a")
var rng=RandomNumberGenerator.new()
var solide=StaticBody3D.new()

func lot(nom,mesh,mat):
	var o=MeshInstance3D.new()
	o.name=nom
	o.mesh=mesh
	o.material_override=mat
	add_child(o)
	return o

func obstacle(p,taille,r=Basis.IDENTITY):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=taille
	col.transform=Transform3D(r,p)
	solide.add_child(col)

func _ready():
	rng.seed=21073
	add_child(solide)
	var p=Vector3(8.3,0,65.2)
	preload("res://ville/cour_caserne/chene.gd").new().installer(self,p)
	obstacle(p+Y*1.1,Vector3(.68,2.2,.7))
	var sol=M.new(true)
	var a=Vector3(1,.012,66)
	sol.face(a,a+Z*16,a+Z*16+X*20,a+X*20,Color.WHITE)
	var terre=ShaderMaterial.new()
	terre.shader=preload("res://ville/cour_caserne/terre.gdshader")
	terre.set_shader_parameter("argile",preload("res://route3d/art/argile.webp"))
	terre.set_shader_parameter("fixes",true)
	terre.set_shader_parameter("soleil_ville",preload("res://ville/soleil_ville.png"))
	var cadre=preload("res://ville/projection.gd").ILES.ville
	terre.set_shader_parameter("cadre_ville",Vector4(cadre.position.x,cadre.position.y,cadre.size.x,cadre.size.y))
	lot("Terre",sol.finir(),terre).cast_shadow=0
	var m=M.new(true)
	mannequin(m,Vector3(10.6,0,71.9),-1.82,0)
	mannequin(m,Vector3(13.3,0,72.9),-1.2,1)
	mannequin(m,Vector3(11.6,0,75.1),-2.03,2)
	cible(m,Vector3(17.3,0,74.6),-1.98,3)
	cible(m,Vector3(16.4,0,77.1),-2.23,2)
	armurerie(m,Vector3(10.6,0,77.5))
	for i in 3:cloture(m,Vector3(9.25,0,68.12)+Vector3(3.75,0,1.87)*i,i)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://ville/cour_caserne/paille.gdshader")
	mat.set_shader_parameter("bois",preload("res://assets/peint_bois.jpg"))
	lot("Exercice",m.finir(),mat)

# Sections effilées de la toile, du cou et des bottes de paille.
func bande(m,p,r,y0,y1,bas,haut,c,n=12):
	for i in n:
		var u=r*Z.rotated(Y,TAU*i/n)
		var v=r*Z.rotated(Y,TAU*(i+1)/n)
		m.face(p+r.y*y0+u*bas,p+r.y*y0+v*bas,p+r.y*y1+v*haut,p+r.y*y1+u*haut,c,5)

func mannequin(m,p,angle,i):
	var axe=Basis(Y,angle)
	var r=axe*Basis(Z,[.025,.148,-.046][i])
	var y=r.y
	var x=r.x
	var z=r.z
	obstacle(p+y*.91,Vector3(.52,1.84,.5),axe)
	m.poutre(p,p+y*1.79,.138,M.BRUN)
	m.poutre(p+y*1.36-x*.82,p+y*1.36+x*.82,.09,M.CHENE)
	var tissu=[Color("af7b49"),Color("927555"),Color("d3a469")][i]
	for e in [[.61,.77,.24,.18,PAILLE],[.73,1.27,.17,.265,tissu],[1.27,1.43,.265,.255,tissu],[1.43,1.52,.255,.092,tissu],[1.51,1.61,.088,.167,LIN],[1.61,1.81,.167,.15,LIN],[1.81,1.89,.15,.035,tissu]]:
		bande(m,p,r,e[0],e[1],e[2],e[3],e[4])
	for e in [[.74,.19],[.794,.193],[1.02,.224],[1.48,.183],[1.52,.133],[1.815,.154]]:
		bande(m,p,r,e[0],e[0]+.032,e[1],e[1],CORDON)
	for s in [-1,1]:
		var bras=p+y*1.36
		m.rond(bras+x*s*.19,bras+x*s*.61,.099,PAILLE,8,5)
		for j in [.29,.50,.54]:m.rond(bras+x*s*j,bras+x*s*(j+.026),.11,CORDON,8,5)
		for k in 14:
			var u=(y*cos(k*2.4)+z*sin(k*2.4))
			var b=bras+x*s*.55
			m.bouchon(b+u*.098,b+u*.084+y*.032,b+u*rng.randf_range(.1,.17)+x*s*rng.randf_range(.08,.22),PAILLE.lerp(LIN,rng.randf()),5)
	for k in 30:
		var u=r*Z.rotated(Y,TAU*k/30)
		var b=p+y*.74+u*.185
		m.bouchon(b,b+u.cross(y)*.046,b+u*.087-y*rng.randf_range(.1,.26),PAILLE.lerp(LIN,rng.randf()),5)
	var foulard=[ROUGE,MER,Color("487064")][i]
	bande(m,p,r,1.437,1.513,.262,.148,foulard)
	var noeud=p+y*1.46+z*.18+x*.123
	m.poutre(noeud,noeud-y*.38+z*.103+x*.025,.093,foulard,.025,5)
	# Pièces de toile reprises, couture rabattue et brins échappés.
	var centre=p+y*1.169+z*.257-x*.065
	var biais=Basis(z,.23-.21*i)*r
	m.bloc(centre,Vector3(.158,.191,.018),[Color("764129"),Color("ba874f"),Color("836449")][i],biais,5)
	for j in 4:
		var cote=centre+biais.y*(j*.041-.062)+z*.012
		m.poutre(cote-x*.09,cote-x*.054+y*.009,.009,LIN)
	for j in 9:
		var q=p+y*1.86+z*.048+x*(j-4)*.014
		m.bouchon(q,q+x*.018,q+y*(.062+.041*sin(j*2.))+x*(j-4)*.017,PAILLE,5)
	for k in i+2:
		var b=p+y*(1.09+.056*k)+z*(.231+.01*k)
		m.poutre(b+x*.04,b+x*.103+y*.042,.014,M.BRUN)

func cible(m,p,angle,n):
	var r=Basis(Y,angle)
	var x=r.x
	var z=r.z
	var c=p+Y*1.26
	obstacle(p+Y*.9-z*.16,Vector3(1.,1.8,.66),r)
	for s in [-1,1]:
		m.poutre(p+x*s*.51+z*.1,c+x*s*.09+Y*.44-z*.17,.095,M.CHENE)
	m.poutre(p-z*.71,c+Y*.22-z*.21,.092,M.BRUN)
	m.poutre(p-x*.43+Y*.65,p+x*.43+Y*.65,.09,M.TECK)
	m.rond(c-z*.2,c,.603,PAILLE,28,5)
	for k in 6:
		var rad=[.562,.475,.38,.286,.19,.098][k]
		var b=c+z*(.003+k*.003)
		m.rond(b-z*.003,b,rad,[CORDON,LIN,MER,LIN,ROUGE,M.BRONZE][k],28,6)
	for i in n:
		var b=c+z*.02+x*(.19*i-.17)+Y*(.17*sin(i*3.9+.3))
		var e=b+z*.54+Y*(.045*i-.014)+x*(.085*i-.07)
		m.poutre(b,e,.016,M.BRUN)
		m.poutre(e,e-z*.103,.027,ROUGE,.065,5)

func armurerie(m,p):
	var r=Basis(Y,-2.68)
	var x=r.x
	var z=r.z
	obstacle(p+Y*.71,Vector3(2.,1.42,.74),r)
	for s in [-1,1]:
		var b=p+x*s*.88
		m.poutre(b,b+Y*1.26,.105,M.CHENE)
		m.poutre(b-z*.36+Y*.06,b+z*.36+Y*.06,.12,M.BRUN)
	for h in [.15,.89,1.16]:m.poutre(p-x+Y*h,p+x+Y*h,.1,M.TECK)
	for i in 7:
		var b=p+x*(.19*i-.55)+z*.22+Y*.13
		var u=Y-z*.153
		m.poutre(b,b+u*(1.27 if i%2 else 1.65),.058 if i%2 else .036,M.MIEL)
		if i%2:m.poutre(b+u-x*.14,b+u+x*.14,.06,M.CHENE)
	for s in [-1,1]:
		var b=p+x*s*.65+Y*.51+z*.29
		m.rond(b,b+z*.065,.353,M.BRONZE,16)
		m.rond(b+z*.065,b+z*.085,.323,MER,16)
		m.rond(b+z*.085,b+z*.15,.095,M.BRONZE,10)
		for j in [-1,1]:
			var v=b+z*.093+x*.15*j
			m.poutre(v+Y*.085,v-Y*.106-x*.088*j,.026,M.BRONZE)
		for i in 8:
			var u=x*sin(i*PI/4)+Y*cos(i*PI/4)
			m.rond(b+u*.273+z*.085,b+u*.273+z*.1,.021,M.BRONZE,5)

func cloture(m,p,i):
	var r=Basis(Y,-.46)
	var x=r.x
	obstacle(p+Y*.43,Vector3(2.22,.86,.15),r)
	for s in [-1,1]:
		var b=p+x*1.04*s
		m.poutre(b,b+Y*.93,.132,M.CHENE)
		m.bloc(b+Y*.88,Vector3(.148,.06,.148),M.FER,r,3)
	for h in [.34,.75]:m.poutre(p-x*1.1+Y*h,p+x*1.1+Y*h,.088,M.TECK,.135)
	if i!=1:return
	for s in [-1,1]:
		var z=r.z*s
		for j in 9:
			var b=p+x*(j-4)*.06+Y*.84+z*.08
			var fin=b+z*(.03+.035*sin(2.*j))-Y*(.53-.016*abs(j-4))
			m.face(b,b+x*.063,fin+x*.063,fin,MER.lerp(M.BLEU,.22*(j%2)),5)
			m.poutre(fin,fin+x*.062,.024,M.BRONZE)
		m.poutre(p+x*.195+Y*.81,p+x*.39+Y*.39+z*.16,.144,MER,.09,5)
	m.bloc(p+Y*.835,Vector3(.54,.048,.17),MER,r,5)
