extends SceneTree
# Partie neuve. Pilote la ville via les commandes et suit la flèche.
# Dans la salle, rapproche le joueur des piles. Sur la route, saute le trajet.
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

var phase=""
func jouer(d):
	if not is_instance_valid(d):return
	if d.phase.is_empty() or phase==d.phase:return
	phase=d.phase
	if d.phase in ["attaque","bloc"]:
		d.debut=d.noeuds[d.cible].position
		d.sous=d.cible
		d._lache(d.debut,false)
	elif d.cible: d.poser()
	else:
		d.debut=d.boutons()[0].r.get_center()
		d._lache(d.debut,false)

func run():
	change_scene_to_file("res://histoire/ouverture.tscn")
	await scene_changed
	var dernier=""
	var duree=0
	var pluie=false
	for i in 18000:
		await process_frame
		var s=current_scene
		if not s:continue
		if "replique" in s:
			if s.detour:
				print("Départ fort ",pluie)
				quit(0 if pluie else 1)
				return
			if not s.arrive:
				s.arrive=true
				s.rencontre()
			elif s.replique.visible and i%6==0:s.replique.suite.emit()
			elif is_instance_valid(s.lecon):jouer(s.lecon)
			elif is_instance_valid(s.carte) and i%8==0:s.carte.appris.emit()
			continue
		if dernier!=s.etape:
			print(s.etape," ",s.heros.position)
			dernier=s.etape
			duree=0
		duree+=1
		if duree>2450:
			print("Blocage ",s.etape," ",s.heros.position)
			break
		if s.texte_scene.visible and i%6==0:s.texte_scene.suite.emit()
		if s.dialogue.ligne>=0 and duree%8==0:
			s.dialogue.ferme()
			continue
		if i%10==0:
			for carte in s.get_node("Socle/Ecran").get_children():
				if carte.has_signal("appris"):carte.appris.emit()
		match s.etape:
			"parchemin":s.commencer()
			"course":s.commandes.dir=Vector2.UP
			"camera":s.commandes.geste_droit+=.3
			"objectif","binome","retrouvailles","rapport":
				s.commandes.dir=Vector2.UP.rotated(s.ui.direction)
			"saisie":s.valider("Pierre")
			"presentation":s.valider("Lina")
			"lecon":jouer(s.lecon)
			"salle":
				if duree>40:s.ui.ranger.emit()
			"rangement":
				if i%8==0:
					var b=s.salle
					var p=b.rayons.cachette.position if b.restantes.is_empty() else b.rayons.PILES[b.restantes[0]]
					s.placer(Vector3(p.x,.05,p.z),0.)
			"decouverte":s.prendre()
			"exercice":
				var d=s.lecon
				if not is_instance_valid(d): continue
				if duree==130:await d.finir_tour()
				if duree>150 and is_instance_valid(d) and duree%30==0 and d.noeuds.has(d.pluie_en_main):
					for b in [true,false]:
						var e=InputEventScreenTouch.new()
						e.position=d.noeuds[d.pluie_en_main].position
						e.pressed=b
						root.push_input(e,true)
						await process_frame
			"bilan_pluie":pluie=true
	quit(1)
