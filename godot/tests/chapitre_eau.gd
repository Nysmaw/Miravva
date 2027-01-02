extends SceneTree
# Partie neuve. Pilote la ville via les commandes et suit la flèche.
# Dans la salle, rapproche le joueur des piles. Sur la route, suivre les points du plan jusqu’au fort.
func _initialize():
	if not OS.get_user_data_dir().begins_with(OS.get_environment("TEST_ILES")+"/godot/"):
		quit(2)
		return
	run.call_deferred()

var phase=""
const IA=preload("res://duel/adversaire.gd")
var essais=0
var reprises=0
var rapport=false
var possede="--esprit" in OS.get_cmdline_user_args()

func jouer_fort(d):
	if d.etat=="bloc":
		d.action("principal")
	elif d.etat=="moi":
		if d.essai:
			d.toucher(d.essai,Vector2.ZERO)
			return
		if essais==0:
			d.finir_tour()
			return
		var r=d.R
		var e=IA.energie(r,0)
		if e.size():
			d.jouer(e[0],e[1]=="recycler")
			return
		var c=IA.creature(r,0)
		if c:
			d.jouer(c)
			return
		var sort=IA.sort(r,0)
		if sort:
			d.jouer(sort[0])
			return
		if not d.attaque_faite:d.attaquants=IA.attaquants(r,0)
		d.action("principal")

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
	if possede:
		var cfg=ConfigFile.new()
		cfg.set_value("ouverture","etape","promenade")
		for cle in ["pluie_apprise","petit_esprit_gagne","elementaire_gagne"]:cfg.set_value("ouverture",cle,true)
		cfg.save("user://histoire.cfg")
	change_scene_to_file("res://duel/entree.tscn")
	await scene_changed
	var dernier=""
	var duree=0
	var pluie=possede
	var points=[]
	var cible=""
	for i in 36000:
		await process_frame
		var s=current_scene
		if not s or s.scene_file_path.ends_with("entree.tscn"):continue
		if "replique" in s:
			var cas="carriere" if not s.detour else s.sud.mode
			if cas!=dernier:
				print("TEST ",cas," ",s.amie.position)
				dernier=cas
			if cas=="duel_fort" and is_instance_valid(s.sud.duel):
				jouer_fort(s.sud.duel)
				continue
			if cas=="gain_fort" and is_instance_valid(s.sud.recompense):
				s.sud.recompense.appris.emit()
				points=[]
				continue
			if cas in ["fourche","defaite_fort"]:
				if cas=="defaite_fort":
					essais+=1
					assert(essais<12)
				elif s.sud.retour():
					assert(not possede and s.sud.boutons[0]=="Rentrer faire le rapport")
					reprises+=1
				if not s.sud.boutons.is_empty():
					var e=InputEventScreenTouch.new()
					e.position=s.sud.rect(0).get_center()
					e.pressed=true
					s.sud._input(e)
					points=[]
				continue
			if not s.arrive:
				if points.is_empty():
					var retour=s.detour and s.sud.retour()
					if retour:
						for q in s.terre.chemins.sud:
							if q.y< -s.amie.position.z:points.push_front(q)
						points.append(s.seuils.sud[0])
					for q in s.terre.chemins.sud:
						if retour:break
						if s.detour and q.y>296.:
							points.append(Vector2(-138.55,297.))
							break
						if cas=="carriere" and q.y>159:break
						if q.y>=-s.amie.position.z:points.append(q)
					if cas=="carriere":
						points.append_array(Array(s.terre.chemins.carriere))
						points.append(Vector2(68.,183.))
				var p=s.distance_sol(s.amie.position)
				while points.size() and p.distance_to(points[0])<.24:points.pop_front()
				if not points.size():quit(1);return
				var d=points[0]-p
				s.cmd.yaw=atan2(-d.x,d.y)
				s.cmd.dir=Vector2.UP
				if i%500==0:print("pas ",p," vers ",points[0])
			else:points=[]
			if s.replique.visible and i%6==0:s.replique.suite.emit()
			elif is_instance_valid(s.lecon):jouer(s.lecon)
			elif is_instance_valid(s.carte) and i%8==0:s.carte.appris.emit()
			continue
		if s.etape=="promenade":
			if rapport:
				var cfg=ConfigFile.new()
				cfg.load("user://histoire.cfg")
				assert(cfg.get_value("ouverture","rapport_fort",false))
				assert(preload("res://duel/livre/collection.gd").new().cartes.sve==2)
				print("Rapport terminé, reprises ",essais," fourches au retour ",reprises)
				quit(0 if pluie and essais>0 and reprises==int(not possede) else 1)
				return
			s.commandes.yaw=PI
			s.commandes.dir=Vector2.UP
		if s.etape=="rapport_1" and s.second_rapport:rapport=true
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
