extends Node
# Clé publique du client historique. Aucune clé d'administration dans le jeu.
const URL="https://zxixmcclmloiqwkteygy.supabase.co"
const CLE="sb_publishable_YLhgJXdBKcdg6McrPVQLIg_TvjHfVv5"
# Tant que la migration et les courriels ne sont pas validés, ne pas inscrire
# de joueur par inadvertance dans le service historique.
const ACTIF=false
var acces=""
var renouvellement=""
var id=""
var erreur=""

func oublier():
	acces=""
	renouvellement=""
	id=""

func demander(mail:String,creation:bool):
	if not ACTIF:
		erreur="Les comptes en ligne sont en préparation. Tu peux jouer en invité."
		return {}
	return await appel("/auth/v1/otp",{"email":mail,"create_user":creation})

func verifier(mail:String,code:String):
	var r=await appel("/auth/v1/verify",{"email":mail,"token":code,"type":"email"})
	return session(r)

func session(r):
	if not r.has("access_token") or not r.has("refresh_token") or not r.get("user") is Dictionary:return false
	var uid=r.user.get("id","")
	if not preload("profil.gd").id_valide(uid) or (id!="" and id!=uid):return false
	id=uid
	acces=r.access_token
	renouvellement=r.refresh_token
	return true

func partie(args:Dictionary):
	return await appel("/rest/v1/rpc/partie_miravva",args,true)

func appel(route:String,params:Dictionary,prive=false,reessai=true) -> Dictionary:
	erreur=""
	var req=HTTPRequest.new()
	add_child(req)
	req.timeout=12.
	req.max_redirects=0
	req.body_size_limit=524288
	var headers=PackedStringArray(["Content-Type: application/json","apikey: "+CLE])
	if prive:headers.append("Authorization: Bearer "+acces)
	var statut=0
	var data={}
	if req.request(URL+route,headers,HTTPClient.METHOD_POST,JSON.stringify(params))==OK:
		var reponse=await req.request_completed
		if reponse[0]==HTTPRequest.RESULT_SUCCESS:
			statut=reponse[1]
			if statut>=200 and statut<300:
				var json=JSON.new()
				if reponse[3].size()>0 and json.parse(reponse[3].get_string_from_utf8())==OK and json.data is Dictionary:
					data=json.data
				elif statut!=204:statut=0
	req.queue_free()
	if statut==401 and prive and reessai and renouvellement!="":
		var r=await appel("/auth/v1/token?grant_type=refresh_token",{"refresh_token":renouvellement})
		if session(r):return await appel(route,params,true,false)
		erreur="Reconnecte-toi pour synchroniser."
	elif statut==429:erreur="Trop de tentatives. Réessaie dans quelques minutes."
	elif statut==0:erreur="Connexion indisponible. Ta partie locale reste sur cet appareil."
	elif statut<200 or statut>=300:
		erreur="Code incorrect ou expiré." if route.ends_with("verify") else "Service indisponible. Réessaie plus tard."
	return data
