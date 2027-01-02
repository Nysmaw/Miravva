extends Node3D
var force:=Vector3.ONE
# Maison blanche à la treille, d'après le dessin A. Fabrication : godot/fabrication/maison_a.
const DOSSIER="res://ville/maison_a/"
# Centre et taille des obstacles, en mètres, dans le repère de la maison.
const OBSTACLES=[
	[Vector3(-.125,1.8,0),Vector3(5.3,3.6,3.25)],[Vector3(-.58,.16,1.84),Vector3(1.44,.34,.55)],
	[Vector3(1.42,.3,1.88),Vector3(1.96,.6,.7)],[Vector3(-2.42,.55,2.16),Vector3(.9,1.1,.9)],
	[Vector3(-3.42,1.2,2.12),Vector3(.3,2.4,.3)],[Vector3(-4.25,1.25,3.02),Vector3(.18,2.5,.18)],
	[Vector3(-1.72,1.25,3.02),Vector3(.18,2.5,.18)],[Vector3(-4.25,1.25,1.05),Vector3(.18,2.5,.18)]]
func _ready():
	var lot:=MeshInstance3D.new()
	lot.name="Maison"
	lot.mesh=load(DOSSIER+"maison.res")
	matiere(lot,0,"mur",{"lumieres":DOSSIER+"jour.webp","chaux":DOSSIER+"chaux.webp"})
	matiere(lot,1,"pieces",{"bois":"res://assets/peint_bois.jpg"})
	matiere(lot,2,"vigne",{"feuille":DOSSIER+"vigne.webp"})
	add_child(lot)
	var corps:=StaticBody3D.new()
	corps.collision_layer=3
	add_child(corps)
	for o in OBSTACLES:
		var c:=CollisionShape3D.new()
		# Jarre, cep et poteaux sont ronds, pour que le héros glisse autour.
		if o[1].x==o[1].z:
			c.shape=CylinderShape3D.new()
			c.shape.radius=o[1].x*.5
			c.shape.height=o[1].y
		else:
			c.shape=BoxShape3D.new()
			c.shape.size=o[1]
		c.position=o[0]
		corps.add_child(c)

func matiere(lot:MeshInstance3D,surface:int,nom:String,images:Dictionary):
	var m:=ShaderMaterial.new()
	m.shader=load(DOSSIER+nom+".gdshader")
	for k in images:m.set_shader_parameter(k,load(images[k]))
	m.set_shader_parameter("force",force)
	lot.set_surface_override_material(surface,m)
