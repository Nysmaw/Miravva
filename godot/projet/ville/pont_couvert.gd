@tool
extends MeshInstance3D
const P=Color("f7ddb3")
const C=Color("fff1d2")
const W=Color("9c5935")
const D=Color("603626")
const B=Color("2372c7")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var st=SurfaceTool.new()
func face(a,b,c,d,col,genre=0.,v=0.):
	var n=(b-a).cross(c-a).normalized()
	st.set_normal(n)
	st.set_color(col)
	st.set_uv(Vector2(genre,v))
	for p in [a,b,c,a,c,d]:
		st.add_vertex(p)

func boite(p,size,col,t=0.,r=Basis.IDENTITY):
	var x=r.x*size.x*.5
	var y=r.y*size.y*.5
	var z=r.z*size.z*.5
	for i in 3:
		face(p+z-x-y,p+z+x-y,p+z+x+y,p+z-x+y,col,t)
		face(p-z-x-y,p-z-x+y,p-z+x+y,p-z+x-y,col,t)
		var a=x
		x=y
		y=z
		z=a

func poutre(a,b,d,col):
	var v=b-a
	boite((a+b)*.5,Vector3(v.length()+.01,d,d),col,1.,Basis(Z,atan2(v.y,v.x)))

func entree(s):
	var z=4.37*s
	for j in 16:
		var a=PI*j/16.
		var b=PI*(j+1)/16.
		var u=Vector3(1.76*cos(a),2.64+1.5*sin(a),z)
		var v=Vector3(1.76*cos(b),2.64+1.5*sin(b),z)
		var dy=Y*(4.56-u.y)
		var ey=Y*(4.56-v.y)
		for f in [-.125,.125]:
			var e=Z*f
			face(u+e,u+dy+e,v+ey+e,v+e,P)
		face(u-Z*.125,v-Z*.125,v+Z*.125,u+Z*.125,C)
		var e=Z*.155*s
		face(u+e,u+e+Vector3(cos(a),sin(a),0)*.24,v+e+Vector3(cos(b),sin(b),0)*.24,v+e,C if j%2 else P)
	face(Vector3(-2,4.56,z),Vector3(0,5.83,z),Vector3(2,4.56,z),Vector3(0,4.56,z),P)
	for f in [-1,1]:
		var x=f*1.93
		boite(Vector3(x,1.32,z),Vector3(.34,2.64,.36),C)
		for y in [.16,2.59]:
			boite(Vector3(x,y,z),Vector3(.49,.22,.46),P)
		poutre(Vector3(0,5.81,z+.15*s),Vector3(2*f,4.53,z+.15*s),.16,W)
		poutre(Vector3(0,4.51,z+.15*s),Vector3(f*.97,5.13,z+.15*s),.12,W)
	boite(Vector3(0,4.51,z+.15*s),Vector3(4.4,.18,.18),D,1.)
	boite(Vector3(0,5.12,z+.15*s),Vector3(.17,1.17,.16),W,1.)

func construire(place,longueur:=9.):
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if name=="PontEst":
		var corrections=JSON.parse_string(FileAccess.get_file_as_string("res://ville/corrections_v52.json"))
		for joint in corrections.fermetures_pont:
			var bord=PackedVector3Array()
			for q in joint.contour:
				var p=to_local(Vector3(q[0],0,q[1]))
				p.z*=9./longueur
				bord.append(p)
			var haut=Y*joint.hauteur_y
			for i in bord.size():
				face(bord[i-1],bord[i],bord[i]+haut,bord[i-1]+haut,P)
			face(bord[0]+haut,bord[1]+haut,bord[2]+haut,bord[3]+haut,C)
			var mur=StaticBody3D.new()
			mur.collision_layer=3
			add_child(mur)
			var c=CollisionShape3D.new()
			var volume=ConvexPolygonShape3D.new()
			# Les pierres chevauchent les jambages. Leur collision doit
			# rester en retrait du nu intérieur (1,96 - 0,32 / 2).
			var points=PackedVector3Array()
			for p in bord:
				p.x=signf(p.x)*maxf(1.80,absf(p.x))
				points.append(p)
				points.append(p+haut)
			volume.points=points
			c.shape=volume
			mur.add_child(c)
	for i in 20:
		var z=-4.5+.45*i
		var a=Vector3(0,.39*(1.-pow(z/4.5,2)),z)
		var b=Vector3(0,.39*(1.-pow((z+.45)/4.5,2)),z+.45)
		var u=Vector3(0,-.045-2.1*pow(z/4.5,2),z)
		var v=Vector3(0,-.045-2.1*pow((z+.45)/4.5,2),z+.45)
		var facteur=longueur/9.
		var r=Basis(X,-atan2(b.y-a.y,.45*facteur if name=="PontPort" else .45))
		place.obstacle(Vector3(1,1,facteur)*(a+b)*.5-r.y*.125,Vector3(4.2,.25,a.distance_to(b)*facteur+.004),r)
		face(a-X*2.1,b-X*2.1,b+X*2.1,a+X*2.1,P,5.)
		face(u-X*2.1,u+X*2.1,v+X*2.1,v-X*2.1,Color("94704d"))
		for s in [-1,1]:
			var e=X*2.1*s
			face(u+e,v+e,b+e,a+e,P)
			e+=X*.024*s
			face(u+e,v+e,v+e+Y*.29,u+e+Y*.29,C if i%2 else P)
	for s in [-1,1]:
		if name!="PontEst":entree(s)
		var x=s*1.96
		place.obstacle(Vector3(x,2.28,0),Vector3(.32,4.7,longueur))
		boite(Vector3(x,.66,0),Vector3(.32,1.32,8.85),P)
		boite(Vector3(x,1.27,0),Vector3(.44,.14,8.9),C)
		if name=="PontEst":boite(Vector3(x,4.125,0),Vector3(.32,.55,8.85),P)
		else:boite(Vector3(x,4.19,0),Vector3(.32,.68,8.85),P)
		if name!="PontOuest":
			# Les longueurs des arches sont locales au pont avant mise à l'échelle.
			var facteur=longueur/9.
			var centre=0.
			if name=="PontEst":
				var but=preload("res://ville/maison_pont_v54.json").data.pont.centre_x_monde
				centre=(but-global_position.x)/(global_basis.z.x*facteur)
			var demi=1.05/facteur if name=="PontPort" else 1.05
			for signe in [-1,1]:
				var bord=centre+demi*signe
				var fin=4.425*signe
				boite(Vector3(x,2.585,(bord+fin)*.5),Vector3(.32,2.53,absf(fin-bord)),P)
				boite(Vector3(x,3.765,bord+.17*signe),Vector3(.4,.17,.34),C)
			var o=Vector3(x,2.58,centre)
			face(o-Y*1.29-Z*demi,o-Y*1.29+Z*demi,o+Y*1.29+Z*demi,o+Y*1.29-Z*demi,C,3.,centre)
			for k in [-1,0,1]:
				boite(o+Z*k*(demi-.05),Vector3(.12,2.6,.075),D,1.)
				boite(o+Y*k*1.22,Vector3(.12,.08,2.*demi-.06),D,1.)
		else:
			for z in [-4.05,-1.35,1.35,4.05]:
				boite(Vector3(x,2.59,z),Vector3(.32,2.59,.66),P)
				boite(Vector3(x,3.8,z),Vector3(.39,.17,.77),C)
			for z in [-2.7,0.,2.7]:
				var o=Vector3(x,2.58,z)
				face(o-Y*1.29-Z*1.05,o-Y*1.29+Z*1.05,o+Y*1.29+Z*1.05,o+Y*1.29-Z*1.05,C,3.,z)
				for k in [-1,0,1]:
					boite(o+Z*k,Vector3(.12,2.6,.075),D,1.)
					boite(o+Y*k*1.22,Vector3(.12,.08,2.04),D,1.)
		if name=="PontEst":continue
		boite(Vector3(x,4.49,0),Vector3(.45,.24,9.38),W,1.)
		boite(Vector3(s*1.2,5.22,0),Vector3(2.85,.16,9.74),B,2.,Basis(Z,-s*.55))
		boite(Vector3(s*2.4,4.43,0),Vector3(.14,.2,9.69),W,1.)
	if name=="PontEst":
		# Sous-face du plancher, entre les deux jambages. Une seule lanterne.
		for i in 16:
			boite(Vector3((i-7.5)*.226,4.32,0),Vector3(.226,.16,9.),W if i%2 else D,1.)
	else:boite(Vector3(0,5.99,0),Vector3(.24,.21,9.79),B,2.)
	for z in [-4.2,-2.7,-1.35,0.,1.35,2.7,4.2]:
		if name=="PontEst":break
		boite(Vector3(0,4.42,z),Vector3(4.36,.2,.17),D,1.)
		for s in [-1,1]:
			poutre(Vector3(0,5.84,z),Vector3(s*2.39,4.35,z),.16,W)
			poutre(Vector3(s*1.84,3.83,z),Vector3(s*1.24,4.42,z),.135,W)
	for z in ([0.] if name=="PontEst" else [-2.15,2.15]):
		if name=="PontEst":boite(Vector3(0,3.86,z),Vector3(.045,.76,.045),D,1.)
		else:boite(Vector3(0,4.18,z),Vector3(.045,1.59,.045),D,1.)
		boite(Vector3(0,3.45,z),Vector3(.29,.43,.29),Color("ffdb86"),4.)
		for s in [-1,1]:
			boite(Vector3(0,3.45+s*.23,z),Vector3(.41,.084,.41),D,1.)
			for k in [-1,1]:boite(Vector3(s*.15,3.45,z+k*.15),Vector3(.035,.46,.035),D,1.)
	st.index()
	mesh=st.commit()
	scale.z=longueur/9.
	st=null
	var m=ShaderMaterial.new()
	m.shader=preload("res://ville/pont_couvert.gdshader")
	m.set_shader_parameter("roche",preload("res://assets/roche.jpg"))
	material_override=m
