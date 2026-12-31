extends SceneTree
# Partie isolée, sans charger l'histoire ni ouvrir son fichier de progression.
var fin=false
func _initialize():
	run.call_deferred()

func run():
	Engine.time_scale=4
	var textes=JSON.parse_string(FileAccess.get_file_as_string("res://histoire/avva.json"))
	for cas in ["mur","carriere"]:
		var combat=cas=="carriere"
		var d=load("res://duel/"+("carriere" if combat else "lecon")+".gd").new()
		d.guide=textes.guide.merged(textes.guide_combat,true) if combat else textes.guide
		fin=false
		d.terminee.connect(func():fin=true)
		# La leçon vit sous un plateau actif même pendant la pause.
		var plateau=CanvasLayer.new()
		plateau.process_mode=Node.PROCESS_MODE_ALWAYS
		root.add_child(plateau)
		plateau.add_child(d)
		root.move_child(root.get_node("AccesLivre"),-1)
		for f in 3:await process_frame
		var o=root.get_node("AccesLivre").options
		var e=InputEventScreenTouch.new()
		e.position=o.vue.to_global(o.gear.get_center())
		e.pressed=true
		root.push_input(e,true)
		assert(paused and not d.can_process())
		var phase=d.phase
		for f in 30:await process_frame
		assert(phase==d.phase)
		o.fermer()
		assert(d.can_process())
		var sequence=[]
		for frame in 3000:
			await process_frame
			if fin:break
			if d.phase.is_empty() or (sequence.size() and sequence.back()==d.phase):continue
			sequence.append(d.phase)
			if combat:
				var pv={"intro":3,"troisieme":2,"quatrieme":1}
				if pv.has(d.phase):assert(d.ennemi.h==pv[d.phase])
			if d.phase in ["attaque","bloc"]:
				d.debut=d.noeuds[d.cible].position
				d.sous=d.cible
				d._lache(d.debut,false)
			elif d.cible:
				assert(d.R.empechement(0,d.cible)=="")
				d.poser()
			else:
				d.debut=d.boutons()[0].r.get_center()
				d._lache(d.debut,false)
		print(cas," ",sequence)
		assert(fin)
		if combat:
			assert(d.R.gagnant==0 and d.ennemi.h<=0 and sequence.count("bloc")==2)
			assert(sequence.count("parchemin")==1 and sequence.count("cristal")==1)
		else:
			assert(sequence.count("bloc")==1 and d.R.j[0].plateau[0].h==4)
		plateau.queue_free()
		await process_frame
	print("Leçons terminées")
	quit()
