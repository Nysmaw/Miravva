extends Node
const Aspect=preload("res://duel/livre/aspect.gd")
const FICHIER="res://ville/masquage.bin"
var maisons:Array[Node3D]=[]
var lots:=[]
var couches:=[]
var table:=PackedByteArray()
var cache:int=0
var actif:=false
var fond=preload("res://ville/fond.gd").new()
var ilots=preload("res://ville/ilots.gd").new()
var lointain=preload("res://ville/lointain/gestion.gd").new()

func _ready():
	process_priority=100
	add_to_group("masquage_ville")
	for groupe in ["Rues","Populaires","Angles","Artisans","Marchands","Riche","Luxe","Pecheurs","Sud","."]:
		for m in get_parent().get_node(groupe).get_children():
			if not (m.has_node("Proche") or m.has_node("Facade") or m.has_node("DeLoin")):continue
			maisons.append(m)
			var pieces:=[]
			var normales:=[]
			for objet in m.get_children():
				if objet is MeshInstance3D and objet.name!="Portee":
					pieces.append(objet)
					normales.append(objet.layers)
			lots.append(pieces)
			couches.append(normales)
	if FileAccess.file_exists(FICHIER) and not OS.has_environment("OMBRES_TMP"):
		table=FileAccess.get_file_as_bytes(FICHIER)
		if table.size()!=160*160*8+4 or table.decode_u32(0)!=signature(): table.clear()
	var indices={}
	for i in lots.size():
		for lot in lots[i]:indices[lot]=1<<i
	fond.installer(get_parent(),indices)
	ilots.installer(get_parent(),maisons)
	lointain.installer(get_parent())
	activer(Aspect.masquage)

# Le paquet binaire peut relire le même demi-tour comme -π au lieu de +π.
static func angle_signature(angle:float)->int:
	var valeur=roundi(angle*1000)
	return 3142 if valeur==-3142 else valeur

func signature()->int:
	var noms:=""
	for m in maisons:
		noms+=str(get_parent().get_path_to(m),Vector3i((m.position*100).round()),angle_signature(m.rotation.y))
	return noms.hash()

func activer(oui:bool):
	actif=oui and not table.is_empty()
	set_process(actif)
	if not actif:
		ilots.restaurer()
		lointain.restaurer()
		fond.appliquer(0,0)
		appliquer(0)

func appliquer(masque:int):
	var changement:=cache^masque
	if not changement:return
	cache=masque
	for i in maisons.size():
		if changement & (1<<i):
			for j in lots[i].size():
				var lot=lots[i][j]
				lot.layers=0 if (masque & (1<<i) or fond.masque & fond.secteurs.get(lot,0)) else couches[i][j]

func _process(_dt):
	var camera:=get_viewport().get_camera_3d()
	if camera!=fond.socle.cam or not fond.socle.cmd.visible:
		ilots.restaurer()
		lointain.restaurer()
		fond.appliquer(0,cache)
		appliquer(0)
		return
	# La caméra peut être sur une autre île que le héros. Hors volume certifié,
	# tout reste dessiné, notamment pendant les cinématiques.
	var p:=camera.global_position
	ilots.actualiser(fond.socle.heros.global_position,p,fond.socle.cible,_dt)
	lointain.actualiser(p)
	fond.appliquer(fond.anticiper(fond.socle.heros.global_position,p,_dt),cache)
	var x:=floori(p.x)+80
	var z:=floori(p.z)+70
	if p.y<1.5 or p.y>4.5 or x<0 or x>=160 or z<0 or z>=160:
		appliquer(0)
		return
	appliquer(table.decode_u64(4+8*(x+160*z)))
