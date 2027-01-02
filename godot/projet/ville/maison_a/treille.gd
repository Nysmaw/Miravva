extends Node3D
var force:=Vector3.ONE
# Maison blanche à la treille, d'après le dessin A. Fabrication : godot/fabrication/maison_a.
const DOSSIER="res://ville/maison_a/"
# Dossier de la variante : "", "longue/", "miroir/" ou "terrasse/".
var variante:=""
# Centre et taille de chaque obstacle, rangés avec le maillage. Une base carrée désigne un rond.
var obstacles:Array
const LOIN=24.
func _ready():
	var d:=DOSSIER+variante
	for nom in ["Maison","Silhouette"]:
		var lot:=MeshInstance3D.new()
		lot.name=nom
		lot.mesh=load(d+("maison.res" if nom=="Maison" else "loin.res"))
		matiere(lot,0,"mur",{"lumieres":d+"jour.webp","chaux":DOSSIER+"chaux.webp"})
		matiere(lot,1,"pieces",{"bois":"res://assets/peint_bois.jpg"})
		if lot.mesh.get_surface_count()>2:matiere(lot,2,"vigne",{"feuille":DOSSIER+"vigne.webp"})
		if nom=="Maison":
			lot.visibility_range_end=LOIN
			obstacles=lot.mesh.get_meta("obstacles")
		else:
			lot.visibility_range_begin=LOIN
			lot.visibility_range_end=170.
		add_child(lot)
	var corps:=StaticBody3D.new()
	corps.collision_layer=3
	add_child(corps)
	for o in obstacles:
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
