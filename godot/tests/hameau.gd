extends SceneTree
# Le moteur anime les deux camps. Un tour de décision automatique par image.
const Duel=preload("res://duel/hameau.gd")
const IA=preload("res://duel/adversaire.gd")
var d
var nombre=0
var victoires=0
var secondes=0.
var tours=0
var duree=0.
var termine=false

func _initialize():
	suivant.call_deferred()

func suivant():
	if nombre==200:
		print("Hameau ",victoires,"/200 · moyenne ",secondes/200.," s · ",tours/200.," tours du joueur")
		await create_timer(3.).timeout
		quit()
		return
	d=Duel.new()
	d.graine=29000+nombre
	root.add_child(d)
	Engine.max_fps=0
	d.hide()
	for j in d.R.j:assert(j.main.size()+j.pioche.size()==24)
	assert(d.R.j[0].pv==20 and d.R.j[1].pv==10)
	d.resultat.connect(func(v):terminer(v),CONNECT_ONE_SHOT)
	duree=0.
	termine=false
	d.garder()

func terminer(v):
	termine=true
	nombre+=1
	if v:victoires+=1
	secondes+=duree
	if nombre%20==0:print(nombre," duels, ",victoires," victoires")
	d.queue_free()
	d=null
	suivant.call_deferred()

func _process(dt):
	if not d or termine:return
	duree+=dt
	if duree>900:
		push_error("Duel bloqué "+str(nombre))
		quit(1)
		return
	var r=d.R
	if d.etat=="bloc":
		var blocs=IA.blocages(r,0,d.assaillants)
		for a in blocs:
			for b in blocs[a]:d.blocs[b]=a
		d.action("principal")
	elif d.etat=="moi":
		var e=IA.energie(r,0)
		if e.size():
			d.jouer(e[0],e[1]=="recycler")
			return
		var c=IA.creature(r,0)
		if c:
			d.jouer(c)
			return
		var s=IA.sort(r,0)
		if s.size():
			d.jouer(s[0])
			return
		if not d.attaque_faite:d.attaquants=IA.attaquants(r,0)
		if d.attaquants.is_empty():tours+=1
		d.action("principal")
