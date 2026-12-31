extends Node
# Cache borné. Les requêtes qui n'ont pas démarré suivent la fenêtre visible.
signal disponible
const Carte=preload("../carte.gd")
var visibles={}
var textures={}
var actifs={}
var rates={}
var web=OS.has_feature("web")

func debut():
	visibles.clear()

func obtenir(k):
	var cle=Carte.visuel(k)
	if cle in ["dos","prospecteur","cristal","parchemin_eau","parchemin"]:return Carte.image_de(k)
	visibles[cle]=true
	return textures.get(cle)

func _process(_dt):
	if textures.size()>24:
		for k in textures.keys():
			if not k in visibles:textures.erase(k)
	for k in visibles:
		if k in textures or k in actifs or k in rates:continue
		if actifs.size()>=3:break
		if web:
			var r=HTTPRequest.new()
			actifs[k]=r
			add_child(r)
			r.timeout=18
			r.request_completed.connect(recu.bind(k))
			var base=JavaScriptBridge.eval("new URL('../godot/projet/duel/illustrations/',location.href).href")
			if r.request(base+k+".webp")!=OK:recu(-1,0,[],PackedByteArray(),k)
		else:
			var path="res://duel/illustrations/"+k+".webp"
			if ResourceLoader.load_threaded_request(path)==OK:actifs[k]=path
			else:rates[k]=true
	if web:return
	for k in actifs.keys():
		var statut=ResourceLoader.load_threaded_get_status(actifs[k])
		if statut==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
		if statut==ResourceLoader.THREAD_LOAD_LOADED:textures[k]=ResourceLoader.load_threaded_get(actifs[k])
		else:rates[k]=true
		actifs.erase(k)
		disponible.emit()

func recu(resultat,code,_h,data,k):
	actifs[k].queue_free()
	actifs.erase(k)
	var image=Image.new()
	if resultat==HTTPRequest.RESULT_SUCCESS and code==200 and image.load_webp_from_buffer(data)==OK:
		if image.get_height()>600:image.resize(roundi(600.*image.get_width()/image.get_height()),600,Image.INTERPOLATE_BILINEAR)
		textures[k]=ImageTexture.create_from_image(image)
	else:rates[k]=true
	disponible.emit()
