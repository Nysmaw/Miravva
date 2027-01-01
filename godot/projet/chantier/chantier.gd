@tool
extends Node3D
## Origine de la charpente à (-47,0,-29). +X vers la cale, +Z vers le pont.
const Atelier=preload("res://chantier/atelier.gd")
const Halle=preload("res://chantier/halle.gd")
const Quai=preload("res://chantier/quai.gd")
const SEUIL=34.
var corps:StaticBody3D

func _enter_tree():
	# Avant que Place._ready ne découpe ses parapets. La rive reste protégée.
	var place=get_node_or_null("../Place")
	if place and not place.has_node("Ouvrages"):
		place.ouverture_rive(Vector2(-29,-29),Vector2(-26,-29),5.)

func _ready():
	if has_node("Charpente"):
		return
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://chantier/chantier.gdshader")
	mat.set_shader_parameter("bois",preload("res://assets/peint_bois.jpg"))
	mat.set_shader_parameter("pierre",preload("res://assets/peint_pierre.jpg"))
	for detail in [true,false]:
		var h=Halle.new(detail)
		h.construire()
		lot("Charpente",h,mat,AABB(Vector3(-8,0,-5.5),Vector3(16,9,11)))
		var q=Quai.new(detail)
		q.construire()
		lot("Cale",q,mat,AABB(Vector3(8,-2,-10),Vector3(15,11,20)))
	corps=StaticBody3D.new()
	corps.collision_layer=3
	add_child(corps)
	limites()

func lot(nom:String,a:Atelier,mat:ShaderMaterial,volume:AABB):
	var objet:=MeshInstance3D.new()
	objet.name=nom if a.fin else nom+"Loin"
	objet.mesh=a.finir()
	objet.material_override=mat
	objet.custom_aabb=volume
	objet.visibility_range_begin=0. if a.fin else SEUIL
	objet.visibility_range_end=SEUIL if a.fin else 145.
	add_child(objet)

func obstacle(x:float,z:float,l:float,p:float,h:float,bas:=0.):
	var c:=CollisionShape3D.new()
	var boite:=BoxShape3D.new()
	# La sonde de guidage part à 2,15 m. Empêcher de prendre le dessus pour un sol.
	if bas==0.: h=maxf(h,2.25)
	boite.size=Vector3(l,h,p)
	c.shape=boite
	c.position=Vector3(x,bas+h*.5,z)
	corps.add_child(c)

func limites():
	obstacle(-7.52,0,.54,10.3,6)
	obstacle(0,-5,15.43,.54,6)
	obstacle(0,0,15.7,10.45,.25,5.75)
	for x in Halle.FERMES:
		obstacle(x,5,.82,.82,5.9)
	obstacle(-.4,-1.95,9.2,3.45,3.25)
	obstacle(-1.5,2.63,8.35,2.45,1.42)
	obstacle(-6.48,-1.1,1.25,3.4,1.1)
	obstacle(13.54,-5.35,3.05,2.7,2.)
	obstacle(14.24,-5.35,1.5,1.5,6.6)
	obstacle(15.85,5.55,5.2,1.95,1.25)
	obstacle(12.91,4.78,1.7,.94,1.2)
	obstacle(17.23,-4.18,1.74,1.5,1.)
	# Le train de mise à l'eau est fermé au passage. La butée couvre les deux
	# extrémités du parapet, y compris au-delà du niveau de la mer.
	obstacle(15.79,0,7.58,4.96,1.05)
	obstacle(19.35,0,.55,5.6,3.,-.6)
