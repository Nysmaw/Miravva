extends RefCounted
# Même chêne et même lumière que sur la route. Le quai est plat.
const Route=preload("res://route3d/route.gd")
const Pays=preload("res://route3d/pays_eau.gd")
var branches=Route.Lot.new()
var couronne=Route.Lot.new()
func hauteur(_x,_s):return 0.
func pos(x,s):return Vector3(x,0,-s)
func installer(parent,p):
	Pays.new(self).chene(p,.86,true,Pays.Port.ANCIEN)
	# Resserrer les branches de l'arbre de plein champ à la largeur du quai.
	for lot in [branches,couronne]:
		for i in lot.pts.size():
			lot.pts[i]=p+(lot.pts[i]-p)*Vector3(.58,1.,.58)
	var bois=ShaderMaterial.new()
	bois.shader=preload("res://route3d/bois.gdshader")
	bois.set_shader_parameter("grain",preload("res://assets/peint_bois.jpg"))
	bois.set_shader_parameter("tronc",preload("res://route3d/art/ecorce.webp"))
	branches.installer(parent,bois)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://route3d/bouquet.gdshader")
	mat.set_shader_parameter("feuille",preload("res://route3d/art/feuilles.webp"))
	couronne.installer(parent,mat)
	var rng=RandomNumberGenerator.new()
	rng.seed=1234
	for fleur in [false,true]:
		var lot=Route.Lot.new()
		for i in (15 if fleur else 10):
			var a=i*2.4
			var q=p+radial(a)*rng.randf_range(.55,1.15)
			var w=rng.randf_range(.38,.72) if fleur else rng.randf_range(.68,1.14)
			for angle in [a,a+PI*.5]:
				touffe(lot,q,w,w*.63,angle,Color.WHITE)
		var tapis=mat.duplicate()
		tapis.set_shader_parameter("feuille",preload("res://route3d/art/fleurs.webp") if fleur else preload("res://route3d/art/buissons.webp"))
		lot.installer(parent,tapis)
		parent.get_child(-1).cast_shadow=0
func radial(a):
	return Vector3(cos(a),0,sin(a))
func touffe(lot,p,w,h,ang,c,penche=0.):
	if lot==couronne:
		# L'atlas des chênes est au format 2:1, même sur les pentes.
		w=clampf(w,2.22,3.68)
		h=w*.50
		penche=clampf(penche,-h*.19,h*.19)
	var a=radial(ang)*w*.5
	var b=Vector3.UP*h+radial(ang+PI*.5)*penche
	lot.quad(p-a,p+a,p+a+b,p-a+b,c)
func rameau(ps,rs,n):
	var v=Vector3.RIGHT if absf((ps[1]-ps[0]).normalized().x)<.92 else Vector3.FORWARD
	for i in ps.size():
		var d=(ps[mini(ps.size()-1,i+1)]-ps[maxi(0,i-1)]).normalized()
		var z=d.cross(v).normalized()
		v=z.cross(d)
		for j in n+1:
			var a=TAU*j/n+.09*i
			var normal=cos(a)*v+sin(a)*z
			var idx=branches.pts.size()
			var k=normal.dot(Vector3(-.72,.66,-.16))
			var c=Color(.44,.40,.39)*(.76+.46*k+.17*cos(7.*a-.41*i))
			# Alpha réservé au bois vivant, plus de mousse en bas et au revers.
			c.a=.08+.46*(1.-smoothstep(.0,1.8,ps[i].y-hauteur(ps[i].x,-ps[i].z)))+.27*maxf(0.,-k)
			branches.point(ps[i]+normal*rs[i]*(1.+.15*sin(7.*a-.41*i)),Vector2(float(j)/n*(2. if rs[0]>.40 else 1.),-i*.34),c)
			if i and j:branches.face(idx-n-2,idx-1,idx,idx-n-1)
# Un axe courbe par branche, puis deux prolongements plus fins.
func courbe(a,b,c,d,rayon,fin,n,faces):
	var ps=[]
	var rs=[]
	for j in n+1:
		var u=float(j)/n
		var q=a.bezier_interpolate(b,c,d,u)
		q.y=maxf(q.y,hauteur(q.x,-q.z)+2.16+rayon)
		ps.append(q)
		rs.append(lerpf(rayon,fin,u))
	rameau(ps,rs,faces)
