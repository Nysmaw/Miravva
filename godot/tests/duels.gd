extends SceneTree
# godot --headless --path godot/projet --script ../tests/duels.gd
const R=preload("res://duel/regles.gd")
const C=preload("res://duel/cartes.gd")
const IA=preload("res://duel/adversaire.gd")
var jouees={}
var tours=0

func partie(a,b,graine):
	var r=R.new(a,b,graine)
	r.pioche_guidee=false
	for p in r.j:assert(p.pioche.size()+p.main.size()==40)
	for t in 240:
		var i=t%2
		r.debut_tour(i,t==0)
		if r.gagnant>=0:return
		var e=IA.energie(r,i)
		if e.size():
			if e[1]=="poser":assert(r.poser_energie(i,e[0]))
			else:assert(r.recycler(i,e[0]))
		for k in 6:
			var c=IA.creature(r,i)
			if not c:break
			assert(r.invoquer(i,c))
			jouees[c.cle]=true
		for k in 20:
			var s=IA.sort(r,i)
			if s.is_empty():break
			assert(r.lancer(i,s[0],s[1]))
			jouees[s[0].cle]=true
			assert(k<19)
		var attaques=IA.attaquants(r,i)
		var blocs=IA.blocages(r,1-i,attaques)
		for a1 in attaques:
			for b1 in blocs[a1]:assert(r.peut_bloquer(b1,a1))
			r.frapper(i,a1,blocs[a1])
			if r.gagnant>=0:return
		for p in r.j:
			assert(p.main.size()<=8 and p.plateau.size()<=5)
			assert(p.pioche.size()+p.main.size()+p.plateau.size()+p.defausse.size()+p.energies.size()==40)
		r.journal.clear()
		tours+=1
	assert(false,"Partie bloquée")

func creer():
	var r=R.new("terre","air",45)
	for p in r.j:
		p.main.clear()
		p.pioche.clear()
	return r

func sorts():
	var n=0
	for k in C.CARTES:
		var m=C.CARTES[k]
		if m.type!="sort" or k.begins_with("tmp_") or k.begins_with("parchemin_"):continue
		var r=creer()
		var p=r.j[0]
		var o=r.j[1]
		var c=R.Carte.new(k)
		var a=R.Carte.new("ele_terre")
		var b=R.Carte.new("drg_feu")
		p.main.append(c)
		p.plateau.append(a)
		o.plateau.append(b)
		p.pv=19
		a.h=1
		p.pioche.append(R.Carte.new("pes"))
		p.pioche.append(R.Carte.new("energie_eau"))
		for i in 8:p.energies.append(R.Carte.new("energie_"+("terre" if m.el=="" else m.el)))
		var cible=a if m.cible=="mc" else (b if m.cible in ["ec","ech"] else null)
		if cible:assert(not r.lancer(0,c,b if cible==a else a))
		assert(p.libres()==8 and r.lancer(0,c,cible))
		assert(p.libres()==(0 if k=="sei" else 8-m.cout))
		match m.id:
			"fou":
				assert(a.a==5)
				r.debut_tour(1,true)
				assert(a.a==3)
			"car":assert(a.h==5 and a.mh==7)
			"mur":assert(a.h==3 and a.mh==5 and p.pv==19)
			"sou":assert(a.h==3 and a.mh==5 and p.pv==21)
			"mar","bdf","ven":assert(b.h==4)
			"ebo":assert(b.h==2)
			"nue":assert(b.h==5)
			"cou":assert(b.h==6)
			"tmp":assert(b.h==3)
			"tsu":assert(b.h==3 and a.h==3 and p.pv==20)
			"plu":assert(b.h==6 and a.h==2)
			"inc":assert(b.h==1 and o.pv==16)
			"sei":assert(b.h==1 and o.pv==14)
			"bou","cyc":assert(o.plateau.is_empty() and o.main[0]==b)
			"svt","sve","svf","sva":assert(p.pv==21 and p.main.size()==1)
			"cri":assert(p.main[0].cle=="pes")
			"pro":assert(p.main[0].cle=="energie_eau")
			"sag":assert(p.main.size()==2)
			_:assert(false)
		n+=1
	assert(n==24)
	print(n," sorts vérifiés")

func capacites():
	var r=creer()
	var p=r.j[0]
	var o=r.j[1]
	var a=R.Carte.new("ele")
	p.main.append(a)
	for el in ["air","eau","feu"]:p.energies.append(R.Carte.new("energie_"+el))
	assert(not r.invoquer(0,a,"terre"))
	assert(not r.invoquer(0,a,"air",[p.energies[0],p.energies[0],p.energies[1]]))
	assert(p.libres()==3 and a.cle=="ele")
	assert(r.invoquer(0,a,"air",p.energies))
	var b=R.Carte.new("mur_terre")
	o.plateau.append(b)
	r.debut_tour(0,true)
	assert(not r.peut_bloquer(R.Carte.new("pel_feu"),a))
	assert(r.peut_bloquer(b,a) and r.peut_bloquer(R.Carte.new("drg_eau"),a))
	r.frapper(0,a,[b])
	assert(b.h==1 and not r.peut_attaquer(b))
	r.renvoyer(0,a)
	assert(a.cle=="ele" and a.paiement.is_empty())
	assert(r.invoquer(0,a,"feu") and a.prete)
	r.renvoyer(0,a)
	r.debut_tour(0,true)
	assert(r.invoquer(0,a,"eau"))
	r.frapper(0,a,[b])
	assert(a.h==2) # 3 - 2 (avantage Terre) + 1 dégât réellement infligé.
	var d=R.Carte.new("drg_terre")
	p.plateau.append(d)
	b=R.Carte.new("mur_feu")
	b.h=1
	o.plateau.append(b)
	r.frapper(0,d,[b])
	assert(o.pv==14)
	var s=R.Carte.new("sei")
	p.main.append(s)
	r.debut_tour(0,true)
	assert(not r.lancer(0,s))
	for i in 2:p.energies.append(R.Carte.new("energie_terre"))
	assert(r.lancer(0,s) and p.libres()==0 and o.pv==11)
	var esprit=R.Carte.new("pes")
	p.main.append(esprit)
	p.pioche.append(R.Carte.new("col"))
	r.debut_tour(0,true)
	assert(r.invoquer(0,esprit,"terre") and p.main[0].cle=="col")
	assert(esprit.a==1 and esprit.h==2)
	print("Capacités et paiement mixte vérifiés")

func _initialize():
	quit(1) # Un assert interrompu ne doit pas laisser le test en attente.
	sorts()
	capacites()
	var n=0
	for a in C.AVANTAGE:
		for b in C.AVANTAGE:
			for k in 40:
				partie(a,b,5000+n)
				n+=1
	print(n," duels, ",tours," tours terminés, ",jouees.size()," formes jouées")
	for k in C.CARTES:
		if C.CARTES[k].type!="energie" and not k in C.FORMES and k!="parchemin":assert(jouees.has(k),k)
	quit(0)
