extends Node3D
# Coordonnées ville. La scène du pays est tournée de 180°.
const VILLE=Vector2(-274.9,-120.1)
const ANGLE=deg_to_rad(-138.)
const H=3.12
const A="res://ville/maison_a/"
const B="res://ville/maison_b/"
var axe:Transform3D
var sol:Vector2

func installer(route):
	name="MaisonB"
	var q=route.terre.local([VILLE.x,VILLE.y])
	position=route.pos(q.x,q.y)
	rotation.y=ANGLE
	route.add_child(self)
	route.terre.mat.set_shader_parameter("portee_b",load(B+"portee.png"))
	route.terre.mat.set_shader_parameter("repere_b",Vector4(position.x,position.z,cos(ANGLE),-sin(ANGLE)))
	sol=q
	axe=transform.affine_inverse()
	var lot=MeshInstance3D.new()
	lot.mesh=load(B+"maison.res")
	lot.visibility_range_end=125.
	lot.visibility_range_end_margin=4.
	add_child(lot)
	for i in 3:
		var mat=ShaderMaterial.new()
		mat.shader=load(A+["mur","pieces","vigne"][i]+".gdshader")
		mat.set_shader_parameter("force",Vector3(1.21,1.14,1.04))
		if i==0:
			mat.set_shader_parameter("lumieres",load(A+"jour.webp"))
			mat.set_shader_parameter("chaux",load(A+"chaux.webp"))
		if i==1:mat.set_shader_parameter("bois",load("res://assets/peint_bois.jpg"))
		if i==2:mat.set_shader_parameter("feuille",load(B+"bractees.png"))
		lot.set_surface_override_material(i,mat)
	# Obstacles de caméra. Le pays utilise des volumes en repère local.
	for paire in [[Vector3(.28,1.46,0),Vector3(5.5,2.95,5.42)],[Vector3(-1.93,4.52,-1.32),Vector3(2.6,2.83,2.55)],[Vector3(-1.93,6.35,-1.32),Vector3(2.12,1.26,2.48)],[Vector3(1.,4.43,-1.),Vector3(3.28,2.6,3.2)]]:
		route.volume(transform*paire[0],paire[1],ANGLE)
	for i in 10:
		var t=(i+.5)*.1
		var l=gauche(t)
		var d=droite(t)
		route.volume(transform*Vector3((l+d)*.5,t*H*.5,5.08-3.85*t),Vector3(d-l,t*H,.39),ANGLE)

func local(q:Vector2)->Vector2:
	var v=axe*Vector3(q.x,0,-q.y)
	return Vector2(v.x,v.z)

static func gauche(t):
	var pts=[-2.14,-2.16,-2.30,-2.59,-3.28,-3.89,-4.18,-4.32,-4.22,-4.15,-4.13]
	var i=clampi(int(t*10.),0,9)
	return lerpf(pts[i],pts[i+1],t*10.-i)
static func droite(t):
	return -.06-2.41*clampf((t-.27)/.33,0,1)
func niveau(p):
	if p.y>5.08 or p.y<-.01:return 0.
	if p.y<=1.23:
		if p.x< -4.11 or p.x>2.66:return 0.
		return H
	if p.y<2.75 and p.x> -2.51 and p.x<3.08:return H
	var t=clampf((5.08-p.y)/3.85,0,1)
	if p.x<gauche(t) or p.x>droite(t):return 0.
	return H*t
func hauteur(q,y):
	if sol.distance_squared_to(q)>65.:return y
	var h=niveau(local(q))
	return position.y+h if h>0 else y
func libre(q):
	if sol.distance_squared_to(q)>65.:return true
	var p=local(q)
	if p.x< -4.65 or p.x>3.32 or p.y< -2.96 or p.y>5.3:return true
	if p.y>1.23:
		var t=clampf((5.08-p.y)/3.85,0,1)
		var l=gauche(t)
		var d=droite(t)
		if p.x>l+.39 and p.x<d-.32:return true
		if p.x>l-.43 and p.x<maxf(d+.38,3.3 if p.y<2.94 else d+.38):return false
		return true
	if p.y<-.19:return p.x< -4.39 or p.x>3.29
	return p.x< -4.49 or p.x>3.28 or (p.x> -3.70 and p.x<2.48 and p.y>(.25 if p.x<-.96 else .88))
func passage(a,b):
	if sol.distance_squared_to(b)>65.:return true
	var p=local(a)
	var q=local(b)
	if not libre(b):return false
	if absf(niveau(q)-niveau(p))>.26:return false
	return true
