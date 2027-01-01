extends Node3D
const Formes = preload("res://ville/vie/formes.gd")
var mat := {}

func peinture(id:int)->ShaderMaterial:
	if not mat.has(id):
		var m:=ShaderMaterial.new()
		m.shader=preload("res://ville/vie/peinture.gdshader")
		m.set_shader_parameter("famille",id)
		mat[id]=m
	return mat[id]

func poser(mesh:Mesh,p:Vector3,id:int,portee:float,angle:=0.):
	var objet:=MeshInstance3D.new()
	objet.mesh=mesh
	objet.material_override=peinture(id)
	objet.position=p
	objet.rotation.y=angle
	objet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	objet.visibility_range_end=portee
	objet.extra_cull_margin=1.2 if id==5 else .2
	add_child(objet)

func _ready():
	var maison := $"../Sud/ChezToi" as Node3D
	poser(Formes.new().chat(),maison.to_global(Vector3(1.07,0,2.88)),1,19.,maison.rotation.y)
	# Chaque corde a sa propre emprise pour que le moteur puisse la masquer.
	secher($"../Populaires/Volets", Vector3(.51,6.32,2.98), $"../MaisonNord",6.32,2.86,0)
	secher($"../Palais/Loggia", Vector3(-3.12,5.94,3.44), $"../Populaires/Terrasse",5.94,2.93,1)
	port()
	var fumee:Mesh=Formes.new().fumee()
	var voile:=ShaderMaterial.new()
	voile.shader=preload("res://ville/vie/vapeur.gdshader")
	mat[5]=voile
	poser(fumee,$"../Taverne".to_global(Vector3(-4.56,9.21,-.66)),5,45.)
	poser(fumee,$"../Angles/Arcades".to_global(Vector3(-1.97,11.48,-1.48)),5,45.)
	poser(fumee,$"../Populaires/Volets".to_global(Vector3(-1.48,10.45,-1.21)),5,45.)

func secher(nord:Node3D,a:Vector3,sud:Node3D,y:float,z:float,i:int):
	var origine:=nord.to_global(a)
	var b:=Vector3(sud.to_local(origine).x,y,z)
	poser(Formes.new().lessive(Vector3.ZERO,sud.to_global(b)-origine,i),origine,2,32.)

func port():
	var place=$"../Place"
	var barque:Mesh=Formes.new().barque()
	var oiseau:Mesh=Formes.new().mouette(false)
	for x in [-7.5,0.,7.5]:
		# Même intersection avec la rive que Place.ponton.
		var z:float=-17.+place.coupe(Vector2(x,-17),Vector2.DOWN,place.rives.Place)+.68
		poser(barque,Vector3(x-2.84,-1.05,z-6.03),3,46.)
		if x!=7.5:
			poser(oiseau,Vector3(x+1.51,.60,z-2.8),4,29.,1. if x==0. else -.83)
	var bande:=MultiMesh.new()
	bande.transform_format=MultiMesh.TRANSFORM_3D
	bande.use_custom_data=true
	bande.mesh=Formes.new().mouette(true)
	bande.instance_count=3
	for i in 3:
		bande.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(-5.+i*4.5,4.2+.63*i,-28.-i)))
		bande.set_instance_custom_data(i,Color(i*2.15,0,0))
	bande.custom_aabb=AABB(Vector3(-11,3.5,-36),Vector3(21,3.2,14))
	var vol:=MultiMeshInstance3D.new()
	vol.multimesh=bande
	vol.custom_aabb=bande.custom_aabb
	vol.material_override=peinture(4)
	vol.visibility_range_end=56.
	vol.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(vol)
