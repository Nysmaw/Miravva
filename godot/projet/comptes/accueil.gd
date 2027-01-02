extends CanvasLayer
const P=preload("profil.gd")
const Aspect=preload("../duel/livre/aspect.gd")
const Style=preload("../duel/style.gd")
var sync
var colonne=VBoxContainer.new()
var info:Label
var mail=""
var occupe=false
var retenir=false

func _enter_tree():
	var actuel=get_node_or_null("/root/Partie")
	if actuel:
		mail=actuel.mail
		retenir=P.lire("user://dernier_compte")==actuel.api.id and actuel.api.id!=""

func _ready():
	layer=108
	sync=get_node_or_null("/root/Partie")
	if not sync:
		sync=preload("synchro.gd").new()
		sync.name="Partie"
		get_tree().root.add_child.call_deferred(sync)
	var fond=ColorRect.new()
	fond.color=Color("0c2840")
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll=ScrollContainer.new()
	fond.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus=true
	var centre=CenterContainer.new()
	scroll.add_child(centre)
	centre.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	centre.size_flags_vertical=Control.SIZE_EXPAND_FILL
	centre.add_child(colonne)
	colonne.theme=Theme.new()
	colonne.theme.default_font=preload("../duel/nunito.ttf")
	colonne.theme.default_font_size=18
	colonne.add_theme_constant_override("separation",9)
	var tailler=func():
		if not is_inside_tree() or not is_instance_valid(colonne):return
		var t=get_viewport().get_visible_rect().size
		var taille=clampf(min(t.x/390.,t.y/400.),.82,2.8)
		colonne.custom_minimum_size.x=minf(t.x-24,328*taille)
		colonne.theme.default_font_size=roundi(18*taille)
		colonne.add_theme_constant_override("separation",roundi(8*taille))
		for c in colonne.get_children():
			if c is Button or c is LineEdit:c.custom_minimum_size.y=roundi(45*taille)
			if c.name=="Titre":c.add_theme_font_size_override("font_size",roundi(29*taille))
	colonne.child_order_changed.connect(tailler)
	get_viewport().size_changed.connect(tailler)
	call_deferred("accueil")

func page(titre,texte=""):
	for c in colonne.get_children():
		colonne.remove_child(c)
		c.queue_free()
	var l=Label.new()
	l.name="Titre"
	l.text=titre
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.modulate=Color("ffd78b")
	colonne.add_child(l)
	info=Label.new()
	info.text=texte
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(info)

func bouton(titre,action,principal=false):
	var b=Button.new()
	b.text=titre
	b.add_theme_stylebox_override("normal",Style.boite(Color("186277" if principal else "123752"),12,Style.OR if principal else Color("467082"),1,4))
	b.pressed.connect(func():
		if not occupe:action.call())
	colonne.add_child(b)

func champ(texte,code=false):
	var c=LineEdit.new()
	c.placeholder_text=texte
	c.max_length=10 if code else 254
	c.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER if code else LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	c.alignment=HORIZONTAL_ALIGNMENT_CENTER
	c.expand_to_text_length=false
	colonne.add_child(c)
	return c

func accueil():
	sync.mail=mail
	if sync.api.id!="":
		sync.actif=false
		while sync.occupe:await get_tree().process_frame
		if sync.etat=="conflit":
			await charger()
			return
		if sync.chemin!="":
			occupe=true
			var ok=await sync.sauver()
			occupe=false
			if sync.etat=="conflit":
				await charger()
				return
			compte(ok)
			return
	page("Miravva","Pays de l’Eau")
	var id=P.lire("user://dernier_compte")
	if P.repertoire(id)!="":
		bouton("Continuer hors ligne",func():jouer(P.repertoire(id)))
	bouton("Se connecter",func():adresse(false),true)
	bouton("Créer un compte",func():adresse(true))
	bouton("Continuer en invité" if FileAccess.file_exists("user://histoire.cfg") else "Jouer en invité",func():jouer("user://"))

func adresse(creation):
	page("Créer un compte" if creation else "Se connecter","Entre ton adresse pour recevoir un code à usage unique.")
	var c=champ("Adresse e-mail")
	c.text=mail
	var envoyer=func():
		if occupe:return
		mail=c.text.strip_edges()
		if not "@" in mail or " " in mail:
			info.text="Vérifie ton adresse e-mail."
			return
		occupe=true
		info.text="Envoi du code…"
		await sync.api.demander(mail,creation)
		occupe=false
		if sync.api.erreur!="":info.text=sync.api.erreur
		else:verification()
	c.text_submitted.connect(func(_s):envoyer.call())
	bouton("Recevoir mon code",envoyer,true)
	bouton("Retour",accueil)

func verification():
	page("Vérification","Saisis le code reçu sur "+mail+".")
	var c=champ("Code reçu par e-mail",true)
	var mem=CheckBox.new()
	mem.text="Autoriser le jeu hors ligne ici"
	mem.button_pressed=retenir
	colonne.add_child(mem)
	var valider=func():
		if occupe:return
		if c.text.length()<6 or not c.text.is_valid_int():
			info.text="Vérifie le code reçu."
			return
		occupe=true
		retenir=mem.button_pressed
		var ok=await sync.api.verifier(mail,c.text)
		occupe=false
		if not ok:
			info.text=sync.api.erreur if sync.api.erreur!="" else "Vérifie ton code."
			return
		await charger()
	c.text_submitted.connect(func(_s):valider.call())
	bouton("Valider",valider,true)
	bouton("Retour",accueil)

func charger():
	page("Mon compte","Lecture de ta partie…")
	occupe=true
	var resultat=await sync.lire()
	occupe=false
	match resultat:
		"nouveau":
			page("Ta première partie","La partie invitée restera disponible sur cet appareil.")
			if not P.contenu("user://").get("fichiers",{}).is_empty():
				bouton("Copier ma partie invitée",func():initialiser(P.contenu("user://")),true)
			bouton("Nouvelle aventure",func():initialiser({"format":1,"fichiers":{}}))
			bouton("Se déconnecter",quitter)
		"pret":
			sync.etat="pret"
			accueil()
		"conflit":
			page("Deux progressions","La partie en ligne a changé. Laquelle veux-tu garder ?\nEn ligne le "+str(sync.distant.get("date","")).left(16).replace("T"," ")+" UTC")
			bouton("Celle de cet appareil",func():confirmer(true))
			if sync.distant.revision>0:bouton("Celle en ligne",func():confirmer(false))
			bouton("Se déconnecter",quitter)
		_:
			page("Partie indisponible","Ta sauvegarde locale reste intacte. Vérifie la connexion et le service.")
			bouton("Réessayer",charger)
			bouton("Se déconnecter",quitter)

func confirmer(local):
	page("Confirmer","Remplacer la partie en ligne par celle de cet appareil ?" if local else "Remplacer la partie locale par celle en ligne ?")
	bouton("Remplacer",func():
		occupe=true
		var ok=await sync.sauver(true) if local else sync.restaurer()=="pret"
		occupe=false
		if ok:
			sync.etat="pret"
			accueil()
		else:charger())
	bouton("Annuler",charger)

func initialiser(data):
	sync.chemin=P.installer(sync.api.id,data,0)
	if sync.chemin=="":info.text="Impossible de copier les données sur cet appareil."
	else:accueil()

func compte(ok):
	page("Mon compte","Partie synchronisée." if ok else "Partie locale uniquement. Synchronisation en attente.")
	if retenir:P.ecrire("user://dernier_compte",sync.api.id)
	elif P.lire("user://dernier_compte")==sync.api.id:DirAccess.remove_absolute("user://dernier_compte")
	bouton("Continuer mon aventure",func():jouer(sync.chemin),true)
	if not ok:bouton("Synchroniser",charger)
	bouton("Se déconnecter",quitter)
	bouton("Supprimer mon compte",suppression)

func suppression():
	page("Suppression","Ton compte, ta progression Godot et ton ancien profil Miravva seront définitivement effacés. Saisis SUPPRIMER pour continuer.")
	var c=champ("SUPPRIMER")
	c.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_DEFAULT
	bouton("Recevoir un nouveau code",func():
		if c.text!="SUPPRIMER":return
		occupe=true
		await sync.api.demander(mail,false)
		occupe=false
		if sync.api.erreur!="":
			info.text=sync.api.erreur
			return
		page("Dernière vérification","Saisis le nouveau code pour effacer ton compte.")
		var code=champ("Code reçu",true)
		bouton("Supprimer définitivement",func():effacer(code.text))
		bouton("Annuler",accueil))
	bouton("Annuler",accueil)

func effacer(code):
	occupe=true
	if await sync.api.verifier(mail,code):
		var r=await sync.api.appel("/rest/v1/rpc/effacer_miravva",{"confirmation":"SUPPRIMER"},true,false)
		if r.get("supprime")==true:
			P.effacer(sync.api.id)
			occupe=false
			quitter()
			return
	occupe=false
	info.text="Suppression non confirmée. Vérifie le code et la connexion."

func quitter():
	occupe=true
	if P.lire("user://dernier_compte")==sync.api.id:DirAccess.remove_absolute("user://dernier_compte")
	if sync.api.acces!="":await sync.api.appel("/auth/v1/logout?scope=local",{},true,false)
	sync.api.oublier()
	sync.chemin=""
	sync.etat=""
	mail=""
	retenir=false
	occupe=false
	accueil()

func jouer(path):
	if path=="":return
	occupe=true
	P.dossier=path
	Aspect.lire()
	AudioServer.set_bus_mute(0,not Aspect.sons)
	sync.actif=sync.api.id!="" and path==sync.chemin
	get_parent().lancer(false)

# Le joystick a besoin que l’émulation globale de la souris reste désactivée.
# Limiter la conversion au premier doigt, sur cet écran uniquement.
func _input(e):
	if e is InputEventScreenTouch and e.index==0:
		var b=InputEventMouseButton.new()
		b.button_index=MOUSE_BUTTON_LEFT
		b.pressed=e.pressed
		b.position=e.position
		b.global_position=e.position
		get_viewport().set_input_as_handled()
		get_viewport().push_input(b,true)
	elif e is InputEventScreenDrag and e.index==0:
		var m=InputEventMouseMotion.new()
		m.position=e.position
		m.global_position=e.position
		m.relative=e.relative
		m.button_mask=MOUSE_BUTTON_MASK_LEFT
		get_viewport().set_input_as_handled()
		get_viewport().push_input(m,true)
