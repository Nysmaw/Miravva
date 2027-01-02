extends Node
# Le quartier et ses deux repères restent visibles sur leur couche habituelle.
# La caméra retire uniquement la couche extérieure. La physique est inchangée.
# Couches supplémentaires réservées aux échappées du Port. Désactivées
# dans le masque normal afin de préserver les règles de la rue du héros.
const PERSPECTIVE=1<<18
const CHANTIER=1<<19
# Les lots restent uniques. Les normales de la ville et la table de masquage
# continuent à agir sur ces mêmes objets hors du quartier.
const RIVE_OUEST=1<<7
const EXTERIEUR=1<<8
const VUE_OUEST=1<<9
const VUE_EST=1<<11
const SOL=1<<12
const CANAL=1<<17
const OUEST=1<<13
const EST=1<<14
const CENTRE=1<<15
const FOND=1<<16
const VILLE=OUEST|EST|CENTRE|FOND
const Y=Vector3.UP
var socle
var ile
var pont_port:Node3D
var portiques=[]
var sonde=PhysicsShapeQueryParameters3D.new()
var mur=PhysicsShapeQueryParameters3D.new()
var distance=0.
var precedente=Vector3.ZERO
var dernier_pivot=Vector3.INF
var actif=-1
var dedans=false
var amorce=false
var normal=0

func installer(quartier,passages):
	socle=quartier.socle
	var ville=quartier.get_parent()
	proteger_caserne(ville.get_node("Caserne"))
	ile=ville.get_node("Place").rives.Heros
	normal=socle.cam.cull_mask & ~(RIVE_OUEST|EXTERIEUR|SOL|PERSPECTIVE|CHANTIER|VUE_OUEST|VUE_EST)
	socle.cam.cull_mask=normal
	mur.shape=SphereShape3D.new()
	mur.shape.radius=.19
	mur.collision_mask=4
	sonde.shape=SphereShape3D.new()
	sonde.shape.radius=.2
	sonde.collision_mask=2
	for p in passages:portiques.append(p.duplicate())
	for nom in ["PontOuest","PontEst"]:
		var pont=ville.get_node("Place/"+nom)
		var corps=StaticBody3D.new()
		corps.collision_layer=2
		pont.add_child(corps)
		for s in [-1,1]:quartier.boite(corps,Vector3(1.96*s,2.2,0),Vector3(.32,4.4,9))
		quartier.boite(corps,Vector3(0,4.8,0),Vector3(4.5,1.2,9))
		var indice=0 if nom=="PontOuest" else 1
		var fin=pont.to_global(Vector3.BACK*4.5*(1 if indice==0 else -1))
		var bouche=2*pont.global_position-fin
		if nom=="PontEst":bouche=Vector3(4.15,0,48.4)
		portiques.append([bouche,fin,1.82])
	# Les deux passages du héros gardent leurs indices.
	pont_port=ville.get_node("Place/PontPort")
	var parois=StaticBody3D.new()
	parois.collision_layer=2
	pont_port.add_child(parois)
	for s in [-1,1]:
		quartier.boite(parois,Vector3(1.96*s,2.2,0),Vector3(.32,4.4,9))
	quartier.boite(parois,Vector3(0,4.8,0),Vector3(4.5,1.2,9))
	portiques.append([pont_port.to_global(Vector3.FORWARD*4.5),pont_port.global_position+pont_port.global_basis.z.normalized()*6.36,1.82])
	portiques.append([Vector3(-35.7,0,9.85),Vector3(-40.65,0,10.2),2.13])
	portiques.append([Vector3(-46.896,0,23.662),Vector3(-50.636,0,25.206),1.6])
	for chemin in ["Riche/Maison13","Quartier","Muraille","QuartierDuPhare/Phare","Socle"]:
		var obj=ville.get_node_or_null(chemin)
		if obj:obj.add_to_group("interieur")
	for objet in ville.find_children("*","GeometryInstance3D",true,false):
		var noeud=objet
		while noeud!=ville and not noeud.is_in_group("interieur"):noeud=noeud.get_parent()
		if noeud==ville and objet.layers==1:
			var centre=objet.to_global(objet.get_aabb().get_center())
			objet.layers=secteur(centre)
		if objet.layers & (CENTRE|FOND):
			var p=objet.to_global(objet.get_aabb().get_center())
			if p.x< -27. and p.z< -5.:
				objet.layers|=CHANTIER
			elif objet.get_parent()==ville.get_node("Place") or ville.get_node("HotelDeVille").is_ancestor_of(objet):
				objet.layers|=PERSPECTIVE
	# Volets9 porte les trois façades de la rangée. Les deux LOD des
	# maisons riches suivent le même masque, même au zoom maximal.
	for chemin in ["Rues/Volets2","Rues/Loggia3","Rues/Terrasse4"]:
		echappee(ville.get_node(chemin),VUE_OUEST)
	for chemin in ["Rues/Volets9","Artisans/Tonnelier","Rues/Aile"]:
		echappee(ville.get_node(chemin),RIVE_OUEST)
	for chemin in ["Riche/Maison3","Luxe/Patio","Riche/Maison7","Riche/Maison8","Riche/Maison10","Riche/Maison11","Riche/Maison12","Riche/Maison13","Rues/PanCoupe7","Rues/Volets6"]:
		echappee(ville.get_node(chemin),VUE_EST)
	for lot in ville.get_node("Rues").get_children():
		if lot.is_in_group("raccord_ouest"):lot.layers|=VUE_OUEST
		if lot.is_in_group("raccord_est"):lot.layers|=VUE_EST
	for lot in ville.get_node("Place").get_children():
		# Le parapet ouest dépasse des deux bouts de la rangée N8–N10.
		if lot is MultiMeshInstance3D and lot.layers==OUEST and lot.name.begins_with("Pierre"):
			lot.layers|=SOL
		if lot is MeshInstance3D and lot.mesh and lot.get_aabb().size.y<.01:
			if lot.layers==OUEST:lot.layers|=VUE_OUEST
			elif lot.layers==EST:lot.layers|=VUE_EST
	process_priority=60

func echappee(batiment,couche):
	for lot in batiment.find_children("*","MeshInstance3D",true,false):
		if lot.name!="Portee":lot.layers|=couche

# Prolonger le cône reliant les deux ouvertures du pont. La marge de
# préaffichage inclut l'épaisseur des montants et les deux bords du cadre.
func visible_par_pont(k):
	var camera=socle.cam
	var bouche=portiques[k+2][0]
	var entree=portiques[k+2][1]
	var axe=(entree-bouche).normalized()
	var recul=camera.global_position-entree
	var longitudinal=recul.dot(axe)
	if longitudinal<0.:return true
	if absf(recul.dot(Y.cross(axe)))>2.65+4.4*longitudinal/bouche.distance_to(entree):return false
	var centre=entree+Y*2.-camera.global_position
	if centre.length_squared()<25.:return true
	# Sphère englobant l'ouverture, élargie avant que l'arche entre à l'écran.
	var tangente=tan(deg_to_rad(camera.fov)*.5)
	var format=camera.get_viewport().get_visible_rect().size.aspect()
	var local=camera.global_basis.transposed()*centre
	return absf(local.x)<-local.z*tangente*format+5.*(1.+tangente*format)


# De la place, la grande rangée sud reste entièrement derrière le
# jambage. Projeter son angle le plus au nord sur la sortie du pont.
func vue_ouest():
	var bouche=portiques[2][0]
	var axe=(portiques[2][1]-bouche).normalized()
	var cote=Y.cross(axe)
	var oeil=socle.cam.global_position-bouche
	var recul=oeil.dot(axe)
	if recul<2.:return VUE_OUEST|RIVE_OUEST
	var coin=Vector3(-44.7,0.,20.4)-bouche
	var limite=oeil.lerp(coin,recul/(recul-coin.dot(axe)))
	return VUE_OUEST | (RIVE_OUEST if limite.dot(cote)>-2.5 else 0)

static func secteur(p:Vector3)->int:
	if p.x< -30 and p.z>= -6:return OUEST
	if p.z>19. and p.x> -3 and p.z<57.+p.x*.5 and p.z>p.x*.70+12.:return EST
	if p.z> -20 and p.z<55:return CENTRE
	return FOND

func _process(_dt):
	if socle.cam.is_current():actualiser(socle.heros.global_position)

# N10 laisse d’abord voir la rive de la Taverne, puis N9 dégage
# la diagonale vers la Caserne et le Marché le long du rempart.
# Marges prises en amont des deux angles, en mètres depuis la fontaine.
static func ouverture(p:Vector3)->int:
	if (p.x< -37. and p.z>48.) or (p.x< -34. and p.z>55.):return VILLE
	if p.x< -32. and p.z>40. and p.z<48.:return OUEST
	return 0

func actualiser(p):
	if p.y>2.2:
		dedans=false
		socle.cam.cull_mask=normal|EXTERIEUR
		return
	var q=Vector2(p.x,p.z)
	var interieur=Geometry2D.is_point_in_polygon(q,ile)
	var masque=normal
	# Mesure depuis la bouche extérieure du pont vers la rue.
	for k in [0,1]:
		var a=portiques[k][0]
		var b=portiques[k][1]
		var entree=portiques[k+2][0]
		var axe=(b-a).normalized()
		var vers=(a-entree).normalized()
		var avance=(p-entree).dot(vers)
		var sortie=(p-b).dot(axe)
		if sortie>(.18 if dedans else .42) or avance<0.:continue
		if minf(Geometry3D.get_closest_point_to_segment(p,a,b).distance_to(p),Geometry3D.get_closest_point_to_segment(p,entree,a).distance_to(p))>3.:continue
		interieur=false
		masque=normal & ~VILLE
		# La voûte intérieure masque encore les quartiers adjacents.
		if avance>7.5:
			masque|=vue_ouest() if k==0 else EST
			break
		masque|=OUEST if k==0 else EST
		# La caméra qui regarde la sortie a besoin du fond avant de déboucher.
		# Au retour, le dos du joueur et les flancs du pont occultent ces lots.
		var camera=socle.cam
		var vers_sortie=camera.global_basis.z.dot(vers)
		var marge=4.2*smoothstep(-.35,.35,vers_sortie)
		if avance<.75+marge:masque|=CENTRE
		if avance<.45+marge*.8:masque|=FOND
		if avance<.2+marge*.6:masque|=EST|OUEST
		break
	dedans=interieur
	if dedans:
		# Les retours de façade côté canal sont visibles aux extrémités.
		masque=(normal & ~VILLE) | SOL
		# La caméra peut franchir le coin avant le héros, ou y rester en reculant.
		masque|=ouverture(p)|ouverture(socle.cam.global_position)
		if visible_par_pont(0):masque|=OUEST if p.z<48. else vue_ouest()
		if visible_par_pont(1):masque|=EST if p.z<48. else VUE_EST
	elif masque==normal and p.x< -24.:
		masque=masque_port(p)
	# Une caméra haute peut regarder par-dessus les créneaux.
	if socle.cam.global_position.y>6.:masque|=EXTERIEUR
	if socle.cam.cull_mask!=masque:socle.cam.cull_mask=masque
	if dedans and not amorce and (p.distance_to(portiques[1][1])<7. or p.distance_to(portiques[0][1])<7.):
		amorce=true
		if DisplayServer.get_name()!="headless":preparer()

# Même monde, même lumière. Préparer les deux sorties avant de rendre la ville.
func preparer():
	var ecran=SubViewport.new()
	ecran.size=Vector2i(48,32)
	ecran.msaa_3d=get_viewport().msaa_3d
	add_child(ecran)
	var c=Camera3D.new()
	ecran.add_child(c)
	c.cull_mask=VILLE|CANAL
	c.fov=93
	for i in [2,3]:
		c.look_at_from_position(portiques[i][0]+Y*3,portiques[i][0]*2-portiques[i][1]+Y*3)
		ecran.render_target_update_mode=SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
	ecran.queue_free()

func cadre(ou:Vector3,position:Vector3,regard:Vector3,dt:float)->Array:
	var plan=cadre_quartier(ou,position,regard,dt) if ou.y<2.2 else [position,regard]
	socle.cam.near=.3
	if ou.z<4. or (ou.z<41. and absf(ou.x)<61.):return plan
	# Le pivot reste dans le volume libre du héros, même en demi-tour sur un palier.
	socle.cam.near=.075
	var pivot_mur=ou+Y*1.36
	mur.transform.origin=pivot_mur
	mur.motion=plan[0]-pivot_mur
	var fraction=socle.get_world_3d().direct_space_state.cast_motion(mur)[0]
	if fraction<1.:
		var axe=(plan[1]-plan[0]).normalized()
		var oeil=pivot_mur+mur.motion*fraction
		return [oeil,oeil+axe]
	return plan

func cadre_quartier(ou,position,regard,dt,zoom:=0.):
	var meilleur=0.
	var numero=-1
	for k in portiques.size():
		var a=portiques[k][0]
		var b=portiques[k][1]
		var axe=(b-a).normalized()
		var lateral=absf((ou-a).dot(Y.cross(axe)))
		var z=(ou-a).dot(axe)
		var r=portiques[k][2]
		var t=(1.-smoothstep(r-.18,r+1.24,lateral))*(1.-smoothstep(0.,3.45,maxf(-z,z-a.distance_to(b))))
		if t>meilleur:
			numero=k
			meilleur=t
	if numero<0 and zoom==0.:
		actif=-1
		distance=0.
		return [position,regard]
	# Ne jamais modifier le cap. Même axe que commandes.gd pour les deux pouces.
	var direction=Vector3.BACK.rotated(Y,socle.cmd.yaw)
	var longueur=4.1
	# Sous l’aile basse, éviter les changements brusques au ras des jambages.
	if numero==6:longueur=2.65
	var cible=ou+Y*1.28
	var pivot=regard.lerp(cible,meilleur)
	var recul=position-regard
	var pente=clampf(tan(socle.cmd.pitch)*.55,.09,.32)
	var delta=recul.lerp((direction+Y*pente)*longueur,meilleur)
	sonde.collision_mask=2
	if zoom>0.:
		# Même pivot et même pente de part et d'autre du seuil.
		sonde.collision_mask=2|4
		longueur=lerpf(zoom,minf(zoom,longueur),meilleur)
		delta=(direction+Y*pente)*longueur
	var rayon=delta.length()
	if rayon<.001:return [position,regard]
	var unite=delta/rayon
	sonde.transform.origin=pivot
	sonde.motion=delta
	var monde=socle.get_world_3d().direct_space_state
	var limite=rayon*monde.cast_motion(sonde)[0]
	if zoom>0.:limite=minf(limite,rayon*socle._limite_bassin(pivot,delta))
	# Anticiper les montants avant que la sphère ne les touche.
	var voulu=limite
	for cote in [-1,1]:
		sonde.motion=delta.rotated(Y,.16*cote)
		var voisin=rayon*monde.cast_motion(sonde)[0]
		voulu=minf(voulu,voisin+.14)
	var premiere=actif<0 and (zoom==0. or actif!=-2)
	# Anticiper la fermeture latérale du champ à l’angle du porche.
	var arche=zoom>0. and absf(ou.x-5.)<6. and absf(ou.z-47.)<6.
	if arche and not premiere and dernier_pivot.is_finite():
		var pas=pivot-dernier_pivot
		if pas.length_squared()>.000001 and pas.length()<.5:
			for avance in [.25,.5,.75]:
				sonde.transform.origin=pivot+pas.normalized()*avance
				sonde.motion=delta
				voulu=minf(voulu,rayon*monde.cast_motion(sonde)[0]+avance*.3)
			sonde.transform.origin=pivot
	dernier_pivot=pivot
	if premiere:distance=limite
	actif=-2 if numero<0 else numero
	distance=lerpf(distance,voulu,1.-exp(-dt*(15. if voulu<distance else 5.)))
	distance=minf(limite,lerpf(rayon,distance,1. if zoom>0. else smoothstep(0.,.35,meilleur)))
	var but=pivot+unite*maxf(.001,distance)
	if zoom>0. and distance<1.6:
		# Dos au mur, remonter la caméra sans percer un plafond bas.
		sonde.motion=but-pivot+Y*2.35*(1.-smoothstep(.0,1.6,distance))
		but=pivot+sonde.motion*monde.cast_motion(sonde)[0]
	# Pendant un changement instantané de cap, décaler le point visé avec
	# la caméra pour conserver exactement le cap du joueur.
	var pos=but
	if arche and not premiere:
		# Continuer le suivi au-delà du seuil sans basculer brutalement à 1,5 m.
		var suivant=precedente.move_toward(but,12.*dt)
		sonde.motion=suivant-pivot
		pos=pivot+sonde.motion*monde.cast_motion(sonde)[0]
	elif not premiere and meilleur>.01:
		var propose=precedente.move_toward(but,16.*dt)
		if propose.distance_to(but)<1.5:
			sonde.motion=propose-pivot
			if monde.cast_motion(sonde)[0]>=1.:pos=propose
	precedente=pos
	return [pos,pivot+pos-but]


# La rue se termine avant les quais. On rend la profondeur dans l'ordre
# des quartiers, avec une avance supplémentaire si la caméra vise le Centre.
func masque_port(p:Vector3)->int:
	var local=pont_port.to_local(p)
	var rue=p.x>=-70. and p.x<=-40.5 and p.z>=5. and p.z<=22.
	var jardin=p.x>=-72. and p.x< -49. and p.z>=21. and p.z<31.
	var nord=p.x>=-47. and p.x<=-41. and p.z>=.0 and p.z<5.
	var sud=p.x>=-53. and p.x<=-40.9 and p.z>22. and p.z<27.
	var sous_etage=p.x>=-40.6 and p.x< -33. and p.z>=7.7 and p.z<12.
	var pont=absf(local.x)<1.86 and absf(local.z)<=4.5 # repère du maillage avant réduction
	if not (rue or jardin or nord or sud or sous_etage or pont):return normal
	var masque=(normal & ~(EST|CENTRE|FOND)) | CHANTIER
	# Depuis la Taverne les deux arches se superposent. Leur cône commun
	# s’élargit de 3,6 m pour 9 m de recul. Garder les sols dans cet axe.
	var vise=socle.cam.global_basis.z.dot(pont_port.global_basis.z.normalized())
	var oeil=pont_port.to_local(socle.cam.global_position)
	if vise>-.45 and absf(oeil.x)<2.35+.44*maxf(0.,(oeil.z-4.5)*pont_port.scale.z+.5) and (oeil.z+4.5)*pont_port.scale.z> -.5:
		masque|=PERSPECTIVE
	var avance=(local.z+4.5)*pont_port.scale.z
	var prevoir=smoothstep(.15,.85,vise)
	if pont or sous_etage or (absf(local.x)<2. and avance<16.):
		if avance<4.+12.*prevoir:masque|=CENTRE
		if avance<2.8+9.*prevoir:masque|=FOND
		if avance<1.6+7.*prevoir:masque|=EST
	if nord or sud or (p.x< -66. and not jardin):
		masque|=CENTRE
		if p.z<3. or p.z>24. or p.x< -68.:masque|=FOND
	return masque

# Les petits corps de la caserne ne bloquaient que les pieds du héros.
# Compléter leur masque et suivre la courbe des trois voûtes côté caméra.
func proteger_caserne(caserne):
	for n in caserne.find_children("*","StaticBody3D",true,false):
		n.collision_layer|=2
	var voutes=StaticBody3D.new()
	voutes.name="VoutesCamera"
	voutes.collision_layer=2
	caserne.add_child(voutes)
	for aile in 3:
		var r=Basis(Y,aile*TAU/3.)
		for i in 8:
			var points=PackedVector3Array()
			for j in [i,i+1]:
				var angle=PI*j/8.
				for z in [3.15,7.1]:
					for h in [2.+1.25*sin(angle),6.]:
						points.append(r*Vector3(1.25*cos(angle),h,z))
			var c=CollisionShape3D.new()
			var forme=ConvexPolygonShape3D.new()
			forme.points=points
			c.shape=forme
			voutes.add_child(c)
