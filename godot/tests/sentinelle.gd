extends SceneTree
# Le moteur anime les deux camps. Un tour de décision automatique par image.
const Duel=preload("res://duel/sentinelle.gd")
const IA=preload("res://duel/adversaire.gd")
var d
var nombre=0
var victoires=0
var secondes=0.
var tours=0
var duree=0.
var termine=false
var tuto=false
var fin_tour=false

func _initialize():
	suivant.call_deferred()

func suivant():
	if nombre==400:
		print("Sentinelle ",victoires,"/400 · moyenne ",secondes/400.," s · ",tours/400.," tours du joueur")
		await create_timer(3.).timeout
		quit()
		return
	d=Duel.new()
	d.esprit=nombre%2==1
	d.guide=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json")).fort
	d.graine=29000+nombre
	root.add_child(d)
	Engine.max_fps=0
	d.hide()
	for j in d.R.j:assert(not j.pioche.any(func(c):return c.cle=="sve"))
	var paquet=d.R.j[0].main+d.R.j[0].pioche
	assert(paquet.any(func(c):return c.cle=="pes")==d.esprit)
	assert(d.R.j[0].pv==20 and d.R.j[1].pv==20)
	d.resultat.connect(func(v):terminer(v),CONNECT_ONE_SHOT)
	duree=0.
	termine=false
	tuto=false
	fin_tour=false

func terminer(v):
	assert(tuto)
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
		if d.essai:
			assert(fin_tour and not tuto and r.j[1].defausse.back().cle=="sve")
			assert(r.j[0].main.back()==d.essai and r.empechement(0,d.essai)=="")
			tuto=true
			d.toucher(d.essai,Vector2.ZERO)
			return
		assert(tuto or not fin_tour)
		if not tuto:assert(not r.j[0].main.any(func(c):return c.cle=="sve"))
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
		if d.attaquants.is_empty():
			tours+=1
			fin_tour=true
		d.action("principal")
