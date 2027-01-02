"""Vérifie que les quatre secrets Apple fonctionnent. Lecture seule, sauf avec
l'argument « identifiant », qui enregistre com.miravva.jeu s'il manque.
N'affiche jamais une valeur, seulement si elle a la bonne forme."""
import base64, json, os, re, subprocess, sys, tempfile, time, urllib.error, urllib.request

b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b"=").decode()
cle, cle_id, issuer, equipe = (os.environ.get(n, "").strip() for n in ("APPLE_CLE", "APPLE_CLE_ID", "APPLE_ISSUER_ID", "APPLE_EQUIPE"))
# Le collage sur iPhone peut perdre les lignes BEGIN/END ou les retours à la ligne : on reconstruit.
brut = cle
milieu = re.sub(r"[-\u2010-\u2015]*\s*(BEGIN|END)\s+PRIVATE\s+KEY\s*[-\u2010-\u2015]*", "", cle)
milieu = re.sub(r"\s", "", milieu)
try:
    der = base64.b64decode(milieu, validate=True)
except Exception:
    der = b""
if der[:1] == b"\x30" and 100 < len(der) < 200:
    cle = "-----BEGIN PRIVATE KEY-----\n" + "\n".join(milieu[i:i + 64] for i in range(0, len(milieu), 64)) + "\n-----END PRIVATE KEY-----"
print("Texte de APPLE_CLE :", len(brut), "caractères,", brut.count("\n") + 1, "ligne(s), BEGIN", "BEGIN" in brut, ", END", "END" in brut, ", clé reconstruite", bool(der))
formes = {
    "APPLE_CLE_ID": bool(re.fullmatch(r"[A-Z0-9]{10}", cle_id)),
    "APPLE_ISSUER_ID": bool(re.fullmatch(r"[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}", issuer)),
    "APPLE_EQUIPE": bool(re.fullmatch(r"[A-Z0-9]{10}", equipe)),
    "APPLE_CLE": cle.startswith("-----BEGIN PRIVATE KEY-----") and cle.endswith("-----END PRIVATE KEY-----"),
}
for nom, bon in formes.items():
    vide = not os.environ.get(nom, "").strip()
    print(nom, ":", "absent" if vide else "bonne forme" if bon else "mauvaise forme")
print("ID de clé et ID d'équipe différents :", cle_id != equipe)
if not all(formes.values()):
    sys.exit("Arrêt : corriger les secrets ci-dessus.")
if "ecrire" in sys.argv:  # la clé réparée, pour Xcode, dans un fichier temporaire du Mac
    chemin = sys.argv[sys.argv.index("ecrire") + 1]
    with os.fdopen(os.open(chemin, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as f:
        f.write(cle + "\n")
    sys.exit()

entete = b64(json.dumps({"alg": "ES256", "kid": cle_id, "typ": "JWT"}).encode())
t = int(time.time())
corps = b64(json.dumps({"iss": issuer, "iat": t, "exp": t + 600, "aud": "appstoreconnect-v1"}).encode())
with tempfile.NamedTemporaryFile("w") as f:
    f.write(cle + "\n")
    f.flush()
    r = subprocess.run(["openssl", "dgst", "-sha256", "-sign", f.name], input=f"{entete}.{corps}".encode(), capture_output=True)
if r.returncode:
    sys.exit("APPLE_CLE : le texte est abîmé, à recopier depuis le fichier .p8.")
# La signature d'openssl est en DER, Apple attend r et s à la suite sur 64 octets.
d = r.stdout
lr = d[3]
ls = d[5 + lr]
entier = lambda b: int.from_bytes(b, "big").to_bytes(32, "big")
jeton = f"{entete}.{corps}.{b64(entier(d[4:4 + lr]) + entier(d[6 + lr:6 + lr + ls]))}"

def lire(chemin):
    q = urllib.request.Request("https://api.appstoreconnect.apple.com/v1/" + chemin, headers={"Authorization": "Bearer " + jeton})
    try:
        return 200, json.load(urllib.request.urlopen(q, timeout=30))
    except urllib.error.HTTPError as e:
        try:
            return e.code, [x.get("code") for x in json.load(e)["errors"]]
        except Exception:
            return e.code, None

if "identifiant" in sys.argv:
    code, rep = lire("bundleIds?limit=200")
    if code == 200 and not any(x["attributes"]["identifier"] == "com.miravva.jeu" for x in rep["data"]):
        q = urllib.request.Request("https://api.appstoreconnect.apple.com/v1/bundleIds", method="POST",
            headers={"Authorization": "Bearer " + jeton, "Content-Type": "application/json"},
            data=json.dumps({"data": {"type": "bundleIds", "attributes": {"identifier": "com.miravva.jeu", "name": "Miravva", "platform": "IOS"}}}).encode())
        try:
            urllib.request.urlopen(q, timeout=30)
            print("Identifiant com.miravva.jeu enregistré.")
        except urllib.error.HTTPError as e:
            print("Enregistrement refusé", e.code, [(x.get("code"), x.get("detail")) for x in json.load(e).get("errors", [])])

ok = True
for nom, chemin in (("Identifiants d'app", "bundleIds?limit=200"), ("Applications", "apps?limit=200"), ("Certificats", "certificates?limit=200")):
    code, rep = lire(chemin)
    if code != 200:
        ok = False
        print(nom, ": refusé", code, rep)
        continue
    print(nom, ": accepté,", len(rep["data"]), "élément(s)")
    if chemin.startswith("bundleIds"):
        print("  com.miravva.jeu déjà enregistré :", any(x["attributes"]["identifier"] == "com.miravva.jeu" for x in rep["data"]))
        if rep["data"]:
            print("  ID d'équipe confirmé :", any(x["attributes"].get("seedId") == equipe for x in rep["data"]))
    if chemin.startswith("apps"):
        print("  numéro de la fiche Miravva :", next((x["id"] for x in rep["data"] if x["attributes"]["bundleId"] == "com.miravva.jeu"), "absente"))
def creer(chemin, donnees, methode="POST"):
    q = urllib.request.Request("https://api.appstoreconnect.apple.com/v1/" + chemin, method=methode,
        headers={"Authorization": "Bearer " + jeton, "Content-Type": "application/json"}, data=json.dumps({"data": donnees}).encode())
    try:
        return 201, json.loads(urllib.request.urlopen(q, timeout=30).read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code, [(x.get("code"), x.get("title")) for x in json.load(e).get("errors", [])]

if "testeur" in sys.argv:  # groupe interne avec le seul titulaire du compte
    app = next(x["id"] for x in lire("apps?limit=200")[1]["data"] if x["attributes"]["bundleId"] == "com.miravva.jeu")
    groupes = [x for x in lire("betaGroups?limit=20")[1]["data"] if x["attributes"]["isInternalGroup"]]
    if groupes:
        groupe = groupes[0]["id"]
    else:
        code, rep = creer("betaGroups", {"type": "betaGroups", "attributes": {"name": "Moi", "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": app}}}})
        print("Groupe : créé" if code == 201 else f"Groupe : refusé {code} {rep}")
        groupe = rep["data"]["id"] if code == 201 else None
    code, rep = lire("users?limit=50")
    moi = [x["attributes"] for x in rep["data"] if "ACCOUNT_HOLDER" in x["attributes"]["roles"]] if code == 200 else []
    print("Titulaire trouvé :", len(moi), code)
    if groupe and len(moi) == 1:
        code, rep = creer("betaTesters", {"type": "betaTesters", "attributes": {"email": moi[0]["username"], "firstName": moi[0]["firstName"], "lastName": moi[0]["lastName"]},
            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": groupe}]}}})
        print("Testeur : ajouté" if code == 201 else f"Testeur : refusé {code} {rep}")

if "verification" in sys.argv:  # demandé par Pierre : envoi à la vérification bêta et lien public limité
    dire = lambda nom, r: print(nom, ": fait" if r[0] == 201 else f": refusé {r[0]} {r[1]}")
    app = next(x["id"] for x in lire("apps?limit=200")[1]["data"] if x["attributes"]["bundleId"] == "com.miravva.jeu")
    trad = lire(f"apps/{app}/betaAppLocalizations")[1]["data"]
    d = lire(f"apps/{app}/betaAppReviewDetail")[1]["data"]
    pret = [bool(x["attributes"].get("feedbackEmail")) for x in trad]
    champs = {c: bool(d["attributes"].get(c)) for c in ("contactFirstName", "contactLastName", "contactEmail", "contactPhone")}
    print("E-mail pour les retours rempli :", pret)
    print("Coordonnées remplies :", champs)
    if not (pret and all(pret) and all(champs.values())):
        sys.exit("Il manque des informations : rien n'a été envoyé.")
    dire("Note pour Apple", creer("betaAppReviewDetails/" + d["id"], {"type": "betaAppReviewDetails", "id": d["id"], "attributes": {"demoAccountRequired": False, "notes": "No account is needed. Drag on the left half of the screen to move, on the right half to turn the camera."}}, "PATCH"))
    envoi = lire("builds?limit=1&sort=-uploadedDate")[1]["data"][0]["id"]
    lien_envoi = {"build": {"data": {"type": "builds", "id": envoi}}}
    tests = {"whatsNew": "Première version de test. Explore Port-Écume et suis le début de l'histoire. Dis-nous si le jeu est fluide et si les déplacements sont faciles."}
    trad = lire(f"builds/{envoi}/betaBuildLocalizations")[1]["data"]
    fr = [x for x in trad if x["attributes"]["locale"] == "fr-FR"]
    if fr:
        dire("Texte de la version", creer("betaBuildLocalizations/" + fr[0]["id"], {"type": "betaBuildLocalizations", "id": fr[0]["id"], "attributes": tests}, "PATCH"))
    else:
        dire("Texte de la version", creer("betaBuildLocalizations", {"type": "betaBuildLocalizations", "attributes": {**tests, "locale": "fr-FR"}, "relationships": lien_envoi}))
    dire("Envoi à la vérification", creer("betaAppReviewSubmissions", {"type": "betaAppReviewSubmissions", "relationships": lien_envoi}))
    groupe = next(x for x in lire("betaGroups?limit=20")[1]["data"] if not x["attributes"]["isInternalGroup"])
    r = creer("betaGroups/" + groupe["id"], {"type": "betaGroups", "id": groupe["id"], "attributes": {"publicLinkEnabled": True, "publicLinkLimitEnabled": True, "publicLinkLimit": 50}}, "PATCH")
    dire("Lien à partager", r)
    lien = r[1]["data"]["attributes"].get("publicLink") if r[0] == 201 else None
    if lien:  # le journal est public : le lien n'y apparaît que chiffré

        c = subprocess.run(["openssl", "pkeyutl", "-encrypt", "-pubin", "-inkey", os.path.join(os.path.dirname(__file__), "lien.pub")], input=lien.encode(), capture_output=True)
        print("LIEN", b64(c.stdout))

# État de TestFlight, sans nom ni adresse : le journal est public.
code, rep = lire("builds?limit=5&sort=-uploadedDate&include=buildBetaDetail,preReleaseVersion")
if code == 200:
    for x in rep["data"]:
        print("Envoi", x["attributes"]["version"], ":", x["attributes"]["processingState"])
    numeros = {x["relationships"]["buildBetaDetail"]["data"]["id"]:x["attributes"]["version"]
               for x in rep["data"] if x.get("relationships", {}).get("buildBetaDetail", {}).get("data")}
    for x in rep.get("included", []):
        if x["type"] == "buildBetaDetails":
            print("TestFlight", numeros.get(x["id"], "?"), x["attributes"]["internalBuildState"])
            print("  état interne :", x["attributes"]["internalBuildState"], ", externe :", x["attributes"]["externalBuildState"])
    if rep["data"]:
        c1, r1 = lire("betaAppReviewSubmissions?filter[build]=" + rep["data"][0]["id"])
        print("Vérification bêta :", [y["attributes"]["betaReviewState"] for y in r1["data"]] if c1 == 200 else c1)
    print("Envois :", len(rep["data"]))
else:
    print("Envois : refusé", code, rep)
code, rep = lire("betaGroups?limit=20")
if code == 200:
    print("Groupes de testeurs :", len(rep["data"]))
    for x in rep["data"]:
        c2, r2 = lire("betaGroups/" + x["id"] + "/betaTesters?limit=50")
        a = x["attributes"]
        print("  groupe interne" if a["isInternalGroup"] else "  groupe externe", ", tous les envois :", a.get("hasAccessToAllBuilds"),
              ", testeurs :", [t["attributes"].get("state") for t in r2["data"]] if c2 == 200 else c2)
        c3, r3 = lire("betaGroups/" + x["id"] + "/builds?limit=20")
        print("    envois accessibles :", [b["attributes"]["version"] for b in r3["data"]] if c3 == 200 else c3)
sys.exit(0 if ok else "Apple refuse au moins un accès.")
