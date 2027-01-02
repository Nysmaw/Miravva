extends RefCounted
const C=preload("../cartes.gd")
const PREFS="user://preferences.cfg"
const DOS=["auto","mir","glace","vapeur","lave","foudre","bois","sable"]
const TEINTES={"feu":"#ff6a3d","eau":"#3aa6ff","terre":"#b5793f","air":"#e9f1fa"}
const SIGNES={"feu":"M50,14 L88,82 L12,82Z","eau":"M12,18 L88,18 L50,86Z","air":"M50,14 L88,82 L12,82Z M22,56 H78","terre":"M12,18 L88,18 L50,86Z M22,44 H78"}
static var choix="auto"
static var prenom=""
static var masquage=true
static var afficher_fps=false
static var sons=true
static var aide=true
static var cache={}
static func lire():
	var f=ConfigFile.new()
	if f.load(PREFS)!=OK:return
	prenom=str(f.get_value("options","prenom",""))
	var dos=f.get_value("options","dos","auto")
	choix=dos if dos in DOS else "auto"
	masquage=f.get_value("options","masquage",true)==true
	afficher_fps=f.get_value("options","fps",false)==true
	sons=f.get_value("options","sons",true)==true
	aide=f.get_value("options","aide",true)==true

static func garder():
	var f=ConfigFile.new()
	f.set_value("options","prenom",prenom)
	f.set_value("options","dos",choix)
	f.set_value("options","fps",afficher_fps)
	f.set_value("options","sons",sons)
	f.set_value("options","masquage",masquage)
	f.set_value("options","aide",aide)
	if f.save(PREFS)!=OK:push_warning("Préférences indisponibles")

static func grad(id,a,b,x="1"):
	return '<linearGradient id="%s" x1="0" y1="0" x2="%s" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>'%[id,x,a,b]

static func dos(el,style=""):
	if style=="":style=choix
	if style=="auto":style=el
	if not style in C.PAIRES:return preload("../images/dos.webp")
	if cache.has(style):return cache[style]
	var paire=TEINTES.keys().filter(func(e):return e in C.PAIRES[style])
	var a=TEINTES[paire[0]]
	var b=TEINTES[paire[1]]
	var sig={"foudre":["#fff27a","#ffb300"],"bois":["#9be37a","#2f8f3a"]}.get(style,[a,b])
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="224" viewBox="0 0 40 56"><defs>'
	svg+=grad("g",a,b,"0")+grad("r","#"+Color("15171e").lerp(Color(a),.45).to_html(false),"#"+Color("15171e").lerp(Color(b),.45).to_html(false))+grad("s",sig[0],sig[1])
	svg+='</defs><rect x=".9" y=".9" width="38.2" height="54.2" rx="5" fill="url(#r)" stroke="url(#g)" stroke-width="1.8"/>'
	for e in paire:
		svg+='<path d="'+SIGNES[e]+'" transform="translate(10.5 21) scale(.19)" fill="none" stroke="url(#s)" stroke-width="9" stroke-linejoin="round" stroke-linecap="round"/>'
	svg+='<path d="M13 10V6L15 9L17 6V10M20 6V10M23 10V6H26V8H23L26 10" fill="none" stroke="#f3e3b0" stroke-width=".67"/></svg>'
	var img=Image.new()
	if img.load_svg_from_string(svg)!=OK:return preload("../images/dos.webp")
	cache[style]=ImageTexture.create_from_image(img)
	return cache[style]
