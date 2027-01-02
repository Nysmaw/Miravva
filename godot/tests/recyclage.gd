extends SceneTree
const Duel=preload("res://duel/duel.gd")

func _initialize():
	essayer.call_deferred()

func essayer():
	for taille in [Vector2i(390,844),Vector2i(844,390)]:
		root.size=taille
		var d=Duel.new()
		d.libre_essai=true
		d.personnel={"energie_eau":40}
		root.add_child(d)
		var j=d.R.j[0]
		d.passer("moi")
		await create_timer(.4).timeout
		var c=j.main.back()
		var p=d.noeuds[c].position
		d._appui(p)
		d._glisse(Vector2(d.W/2,d.H/2))
		d._lache(Vector2(d.W/2,d.H/2),false)
		if d.zoom==null or not j.energies.is_empty():
			print("Glisser : choix absent, énergies posées = ",j.energies.size())
			quit(1)
			return
		var pioche=j.pioche.back()
		var b=d.boutons()
		assert(b[0].id=="recycler" and b[1].id=="jouer")
		var point=b[0].r.get_center()
		d._appui(point)
		d._lache(point,false)
		await create_timer(1.).timeout
		assert(c in j.defausse and pioche in j.main and j.main.size()==j.taille_main)
		assert(j.energies.is_empty() and not d.R.poser_energie(0,j.main[0]))
		d.R.debut_tour(0,true)
		var autre=j.main.back()
		p=d.noeuds[autre].position
		d._appui(p)
		d.doigt=0
		d._process(.5)
		d.doigt=-1
		d._lache(p,false)
		assert(d.zoom and d.boutons()[0].id=="recycler")
		d.action("fermer")
		d._appui(p)
		d._lache(p,false)
		assert(d.zoom and d.boutons()[1].id=="jouer")
		d.action("jouer")
		await create_timer(.4).timeout
		assert(autre in j.energies)
		print(taille," OK · glisser, recycler, appui long, fermer, toucher, poser")
		d.queue_free()
		await process_frame
	quit()
