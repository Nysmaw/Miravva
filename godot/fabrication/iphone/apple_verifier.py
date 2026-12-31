"""Vérifie que les quatre secrets Apple fonctionnent. Lecture seule : ne crée rien.
N'affiche jamais une valeur, seulement si elle a la bonne forme."""
import base64, json, os, re, subprocess, sys, tempfile, time, urllib.error, urllib.request

b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b"=").decode()
cle, cle_id, issuer, equipe = (os.environ.get(n, "").strip() for n in ("APPLE_CLE", "APPLE_CLE_ID", "APPLE_ISSUER_ID", "APPLE_EQUIPE"))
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
        print("  application Miravva déjà créée :", any(x["attributes"]["bundleId"] == "com.miravva.jeu" for x in rep["data"]))
sys.exit(0 if ok else "Apple refuse au moins un accès.")
