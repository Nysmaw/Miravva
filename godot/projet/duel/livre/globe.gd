extends Control
const S=preload("../style.gd")
const EAU=Basis(Vector3(.0916,-.6568,.7485),Vector3(.8332,-.3611,-.4189),Vector3(.5454,.662,.5142))
const LIEUX=[["pays","Eau",.693,.706,.148],["pays","Air",.648,-.429,-.63],["pays","Feu",-.537,.679,-.5],["pays","Terre",-.544,-.536,.645],["pays","Glace",.787,.415,-.457],["pays","Vapeur",-.226,.956,.185],["pays","Foudre",.136,-.002,-.991],["pays","Bois",.023,-.16,.987],["pays","Sable",.236,-.905,.355],["pays","Lave",-.932,.324,.16],["ile","?",-.577,-.577,-.577],["carrefour","15",.824,-.338,.455],["carrefour","18",.37,.831,-.417],["carrefour","21",-.356,.437,.826],["mer","Mer froide",.897,.312,.312],["mer","Mer chaude",.337,.92,.202],["mer","Mer verte",.165,.385,.908],["mer","Grand Océan",-.791,-.433,-.433]]
var axes=EAU
var zoom=1.
var doigts={}
var sphere=TextureRect.new()
var noms=Node2D.new()
func _ready():
	clip_contents=true
	mouse_filter=MOUSE_FILTER_IGNORE
	sphere.mouse_filter=MOUSE_FILTER_IGNORE
	sphere.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	# art/avva-globe.webp, octets d’origine inclus par le filtre *.bin.
	var image=Image.new()
	if image.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://duel/livre/avva-globe.webp.bin"))!=OK:return
	sphere.texture=ImageTexture.create_from_image(image)
	sphere.material=ShaderMaterial.new()
	sphere.material.shader=preload("globe.gdshader")
	add_child(sphere)
	add_child(noms)
	noms.draw.connect(legende)
	resized.connect(actualiser)
	actualiser()

func eau():
	axes=EAU
	zoom=1.
	doigts.clear()
	actualiser()

func actualiser():
	var cote=minf(size.x,size.y)*1.12*zoom
	sphere.size=Vector2.ONE*cote
	sphere.position=(size-sphere.size)/2
	var base={"droite":axes.x,"haut":axes.y,"face":axes.z}
	for k in base:
		sphere.material.set_shader_parameter(k,base[k])
	sphere.material.set_shader_parameter("zoom",.95/1.12)
	noms.queue_redraw()

func legende():
	var rayon=minf(size.x,size.y)*.475*zoom
	var pris=[]
	for l in LIEUX:
		var v=Vector3(l[2],l[3],l[4])*axes
		var mer=l[0]=="mer"
		var a=clampf((v.z-(.45 if mer else .2))*6,0,1)
		if a<.04:continue
		var p=size*.5+Vector2(v.x,-v.y)*rayon
		var t=13 if mer or l[0]=="carrefour" else 16
		var r=Rect2(p-Vector2(S.largeur(l[1],t)*.5+3,10),Vector2(S.largeur(l[1],t)+6,20))
		if not Rect2(Vector2.ZERO,size).encloses(r) or pris.any(func(b):return b.intersects(r)):continue
		pris.append(r)
		S.texte(noms,l[1],p.x,p.y,t,Color(Color("b7eaff") if mer else S.CREME,a),0,3)

func geste(e,p):
	if e is InputEventScreenTouch:
		if e.pressed and doigts.size()<2 and Rect2(Vector2.ZERO,size).has_point(p):doigts[e.index]=p
		else:doigts.erase(e.index)
	elif doigts.has(e.index):
		var avant=doigts[e.index]
		doigts[e.index]=p
		if doigts.size()==2:
			var autre=doigts[doigts.keys()[1] if doigts.keys()[0]==e.index else doigts.keys()[0]]
			zoom=clampf(zoom*p.distance_to(autre)/maxf(1,avant.distance_to(autre)),.8,4.)
		else:
			var d=(p-avant)/(.475*minf(size.x,size.y)*zoom)
			axes=(axes*Basis(Vector3.UP,-d.x)*Basis(Vector3.RIGHT,-d.y)).orthonormalized()
		actualiser()
