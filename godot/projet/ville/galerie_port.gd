extends "res://ville/pont_couvert.gd"
# Repere du pont sans mise a l'echelle. Depart au jambage, fin sur la facade.
const A=4.425*6.4/9.
const R=1.15
const PIED=2.15
func fin(x):return 6.36+.1705*x
func z(x,t):return lerpf(A,fin(x),t)
func galerie():
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1,1]:
		var x=1.96*s
		var c=(A+fin(x))*.5
		var l=fin(x)-A
		for cote in [-1,1]:
			var q=x+.16*cote
			for bord in [[A,c-R],[c+R,fin(q)]]:
				face(Vector3(q,0,bord[0]),Vector3(q,0,bord[1]),Vector3(q,4.56,bord[1]),Vector3(q,4.56,bord[0]),P)
			for j in 16:
				var a=PI*j/16.;var b=PI*(j+1)/16.
				var u=Vector3(q,PIED+1.25*sin(a),c-R*cos(a));var v=Vector3(q,PIED+1.25*sin(b),c-R*cos(b))
				face(u,v,Vector3(q,4.56,v.z),Vector3(q,4.56,u.z),P)
				var e=X*.03*cote;var g=Vector3(0,sin(a),-cos(a))*.18;var h=Vector3(0,sin(b),-cos(b))*.18
				face(u+e,v+e,v+h+e,u+g+e,C if j%2 else P)
		for j in 16:
			var a=PI*j/16.;var b=PI*(j+1)/16.
			var u=Vector3(x,PIED+1.25*sin(a),c-R*cos(a));var v=Vector3(x,PIED+1.25*sin(b),c-R*cos(b))
			face(u-X*.19,v-X*.19,v+X*.19,u+X*.19,C)
		for k in [-1,1]:
			face(Vector3(x-.16,0,c+R*k),Vector3(x+.16,0,c+R*k),Vector3(x+.16,PIED,c+R*k),Vector3(x-.16,PIED,c+R*k),C)
			var m=c+k*(R+l*.5)*.5
			boite(Vector3(x,.16,m),Vector3(.46,.3,l*.5-R+.02),P)
			boite(Vector3(x,PIED,m),Vector3(.44,.16,l*.5-R+.05),C)
		# toit, avec bord coupe sur la facade
		for dy in [0.,-.187]:
			face(Vector3(0,6.049+dy,4.87*6.4/9.),Vector3(0,6.049+dy,fin(0)),Vector3(2.45*s,4.547+dy,fin(2.45*s)),Vector3(2.45*s,4.547+dy,4.87*6.4/9.),B if dy==0. else W,2. if dy==0. else 1.)
		boite(Vector3(s*2.42,4.43,(4.845*6.4/9.+fin(2.4*s))*.5),Vector3(.14,.2,fin(2.4*s)-4.845*6.4/9.),W,1.)
		boite(Vector3(x,4.49,(4.69*6.4/9.+fin(x))*.5),Vector3(.45,.24,fin(x)-4.69*6.4/9.),W,1.)
	boite(Vector3(0,5.99,(4.895*6.4/9.+fin(0))*.5),Vector3(.24,.21,fin(0)-4.895*6.4/9.),B,2.)
	for k in [.32,.8]:
		boite(Vector3(0,4.42,z(0,k)),Vector3(4.3,.2,.17),D,1.)
		for s in [-1,1]:poutre(Vector3(0,5.8,z(0,k)),Vector3(s*2.3,4.35,z(0,k)),.16,W)
	var o=Vector3(0,3.45,z(0,.55))
	boite(o+Y*.73,Vector3(.045,1.59,.045),D,1.);boite(o,Vector3(.29,.43,.29),Color("ffdb86"),4.)
	for s in [-1,1]:boite(o+Y*s*.23,Vector3(.41,.084,.41),D,1.)
	st.index();mesh=st.commit();st=null
	material_override=get_parent().get_node("PontPort").material_override
	var corps=StaticBody3D.new()
	corps.collision_layer=3
	add_child(corps)
	var plafond=CollisionShape3D.new()
	plafond.shape=BoxShape3D.new()
	plafond.shape.size=Vector3(4.4,.4,3.2)
	plafond.position=Vector3(0,4.52,4.8)
	corps.add_child(plafond)
	for s in [-1,1]:
		var x=1.96*s;var c=(A+fin(x))*.5;var l=fin(x)-A
		for b in [[Vector3(x,2.3,c-(R+l*.5)*.5),Vector3(.32,4.6,l*.5-R)],[Vector3(x,2.3,c+(R+l*.5)*.5),Vector3(.32,4.6,l*.5-R)],[Vector3(x,4.05,c),Vector3(.32,1.1,R*2)]]:
			var f=CollisionShape3D.new();f.shape=BoxShape3D.new();f.shape.size=b[1];f.position=b[0];corps.add_child(f)
