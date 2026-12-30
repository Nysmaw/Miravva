"""Variante de coiffure. Aucune écriture dans le projet ou dans le modèle source."""
import json
from pathlib import Path
import sys
import numpy as np
from poses import ecrire

racine = Path(__file__).resolve().parents[2]
assets = racine / "godot/projet/assets"
sortie = Path(sys.argv[1])
meta = json.loads((racine / "port3d/model.json").read_text())
types = np.array(meta["types"])
garder = (types < 7) | (types > 32)
n = meta["count"]
assert len(types) == n and meta["pal"][7][0] == "Calotte" and meta["pal"][32][0] == "Meche25"


def corps():
    # Lire les couleurs et les triangles originaux dans l'ordre des identifiants UV.
    with (assets / "heros.glb").open("rb") as f:
        f.seek(12)
        taille = int.from_bytes(f.read(4), "little")
        f.read(4)
        gltf = json.loads(f.read(taille))
        f.read(8)
        bloc = f.read()
    primitive = gltf["meshes"][0]["primitives"][0]

    def lire(index, largeur, code=5126):
        a = gltf["accessors"][index]
        vue = gltf["bufferViews"][a["bufferView"]]
        assert a["componentType"] == code and "byteStride" not in vue
        offset = vue.get("byteOffset", 0) + a.get("byteOffset", 0)
        return np.frombuffer(bloc, "<f4" if code == 5126 else "<u4",
                             a["count"]*largeur, offset).reshape(-1, largeur)

    uv = lire(primitive["attributes"]["TEXCOORD_0"], 2)
    ids = np.rint(uv @ [1, 1024]).astype(int)
    np.testing.assert_array_equal(np.sort(ids), np.arange(n))
    couleurs = lire(primitive["attributes"]["COLOR_0"], 4)[np.argsort(ids)]
    faces = ids[lire(primitive["indices"], 1, 5125).reshape(-1,3)]
    assert np.all(garder[faces].all(1) == garder[faces].any(1))
    faces = faces[garder[faces].all(1)]
    # Godot et glTF ont des conventions de face avant opposées.
    return couleurs[garder], (garder.cumsum()-1)[faces[:, ::-1]]


# Le crâne, arrondi : azimut 0 devant, positif vers +x ; hauteur en radians.
CENTRE = np.array([0., 1.17, .008])
RAYONS = np.array([.108, .112, .124])


def crane(az, haut, r):
    return CENTRE + r*RAYONS*np.array([np.cos(haut)*np.sin(az), np.sin(haut), np.cos(haut)*np.cos(az)])


def courbe(points, n):
    # Courbe lisse qui passe par tous les points.
    p = np.vstack([2*points[0]-points[1], points, 2*points[-1]-points[-2]])
    sortie = []
    for t in np.linspace(0, len(points)-1, n):
        i = min(int(t), len(points)-2)
        u = t-i
        a, b, c, d = p[i:i+4]
        sortie.append(.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    return np.array(sortie)


def fil(u):
    """Le trajet d'un cheveu, de la raie à la pointe. u va de -1 (devant à droite) à 1 (devant à gauche), 0 derrière."""
    s = abs(u)
    cote = 1 if u >= 0 else -1
    devant = np.clip((s-.45)/.55, 0, 1)
    devant = devant*devant*(3-2*devant)
    bord = .90 if cote > 0 else 1.02
    az = cote*(np.pi-s*(np.pi-bord))
    m = lambda x, y: x+(y-x)*devant
    vers = lambda k: RAIE+(az-RAIE)*k if devant > 0 else az
    sx, cz = np.sin(az), np.cos(az)
    libre = lambda r, y: np.array([RAYONS[0]*sx*r, y, CENTRE[2]+RAYONS[2]*cz*r*(.90 if cz < 0 else .82)])
    return np.array([
        crane(vers(m(1, 0)), m(1.50, .74), 1.09),
        crane(vers(m(1, .36)), m(1.10, .80), m(1.16, 1.17)),
        crane(vers(m(1, .74)), m(.62, .56), m(1.19, 1.19)),
        crane(az, m(.10, .08), 1.17),
        libre(m(1.13, 1.12), 1.095),
        libre(m(1.08, 1.08), 1.040),
        libre(m(1.22, 1.17), .978)])


RAIE = -.32


def nappe(u, demi, long=1., leve=0., onde=.010, phase=0., penche=0., ton=.5, rangs=30, colonnes=11, bombe=.012):
    """Une grande mèche : une feuille bombée dont les bords plongent sous les voisines.

    Couleur : (ton, position en largeur, position en longueur) ; le dessin des traits est fait à l'affichage."""
    w = np.linspace(-1, 1, colonnes)
    v = np.linspace(0, 1, rangs)
    # La largeur reste pleine, puis se referme en pointe arrondie.
    pince = np.clip((v-.58)/.42, 0, 1)
    largeur = (.50+.50*np.clip(v/.35, 0, 1)**.7)*(1-pince**1.9)
    axes = np.array([courbe(fil(np.clip(u+x*demi, -1.04, 1.04)), 60) for x in w])
    centre = courbe(fil(u), 60)
    position = v*long*59
    i = np.minimum(position.astype(int), 58)
    f = (position-i)[:, None]
    lire = lambda c: c[i]*(1-f)+c[i+1]*f
    ligne = lire(centre)
    toutes = np.array([lire(c) for c in axes])
    sens = np.gradient(ligne, axis=0)
    sens /= np.linalg.norm(sens, axis=1, keepdims=True)
    dehors = ligne-(CENTRE+[0, -.03, 0])
    dehors[:, 1] *= np.where(ligne[:, 1] > CENTRE[1], 1, .1)
    dehors -= (dehors*sens).sum(1, keepdims=True)*sens
    dehors /= np.linalg.norm(dehors, axis=1, keepdims=True)
    travers = np.cross(dehors, sens)
    force = np.clip((v-.35)/.4, 0, 1)
    vague = onde*force*np.sin(2*np.pi*(1.35*v+phase))
    glisse = 1.1*onde*force*np.sin(2*np.pi*(1.35*v+phase)+1.2)+penche*pince**1.5
    sommets = np.zeros((rangs, colonnes, 3))
    for k, x in enumerate(w):
        bord = ligne+(toutes[k]-ligne)*largeur[:, None]
        bosse = leve*np.clip(v/.25, 0, 1)+bombe*(np.clip(v/.3, .25, 1))*(1-1.9*abs(x)**2.6)*(1-.6*pince)
        sommets[:, k] = bord+dehors*(bosse+vague)[:, None]+travers*glisse[:, None]
    ids = np.arange(rangs*colonnes).reshape(rangs, colonnes)
    q = np.stack([ids[:-1, :-1], ids[1:, :-1], ids[1:, 1:], ids[:-1, 1:]], 2).reshape(-1, 4)
    couleur = np.stack([np.full((rangs, colonnes), ton), np.tile(.5+.5*w, (rangs, 1)), np.tile(v[:, None], (1, colonnes))], 2)
    return sommets.reshape(-1, 3), np.vstack([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]), couleur.reshape(-1, 3)


def calotte():
    # Le fond sombre sous les mèches. Le front et les tempes restent dégagés.
    nh, na = 12, 40
    az = np.linspace(0, 2*np.pi, na, endpoint=False)
    ecart = np.abs((az+np.pi) % (2*np.pi)-np.pi)
    bas = np.interp(ecart, [0, .5, 1., 1.35, 1.7, np.pi], [.66, .56, .10, -.25, -.45, -.62])
    pts = [crane(0, np.pi/2, 1.05)]
    for i in range(1, nh+1):
        for a, b in zip(az, bas):
            pts.append(crane(a, np.pi/2+(b-np.pi/2)*i/nh, 1.05))
    faces = [[0, 1+(k+1) % na, 1+k] for k in range(na)]
    for i in range(nh-1):
        for k in range(na):
            a, b = 1+i*na+k, 1+i*na+(k+1) % na
            faces += [[a, b, b+na], [a, b+na, a+na]]
    return np.array(pts), np.array(faces), np.tile([1., .5, 0.], (len(pts), 1))


def coiffure():
    pieces = [calotte()]
    # Dessous : une couche sombre et plus courte, qui remplit les creux entre les pointes.
    for k, u in enumerate(np.linspace(-.80, .80, 9)):
        pieces.append(nappe(u, .15, .955, -.014, .006, .1*k, .006*(-1)**k, 1., 18, 7, .006))
    # Dessus : peu de mèches, de largeurs inégales, chacune avec son mouvement.
    for u, demi, long, leve, phase, penche, ton in [
            (0, .150, 1.00, .004, .02, .012, .5), (-.235, .135, .97, .000, .10, -.014, .35), (.235, .140, 1.01, .001, .95, .016, .6),
            (-.46, .140, 1.01, .005, .00, -.016, .6), (.46, .135, .97, .005, .08, .014, .4),
            (-.68, .130, .98, .001, .10, -.014, .45), (.68, .135, 1.00, .001, .96, .016, .55),
            (-.87, .120, 1.00, .006, .02, -.012, .55), (.87, .125, .98, .006, .04, .014, .45)]:
        pieces.append(nappe(u, demi, long, leve, .010, phase, penche, ton))
    # Deux fines mèches libres le long des joues.
    pieces.append(nappe(-.985, .035, .90, .010, .009, .15, .010, .6, 26, 7, .006))
    pieces.append(nappe(.990, .040, .86, .010, .009, .10, -.010, .6, 26, 7, .006))
    points, faces, couleurs = [], [], []
    total = 0
    for p, f, c in pieces:
        # Orienter chaque feuille vers l'extérieur, comme le calcul des normales plus bas.
        a, b, d = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
        if np.einsum("ij,ij->i", np.cross(d-a, b-a), (a+b+d)/3-[0, 1.10, 0]).sum() < 0:
            f = f[:, [0, 2, 1]]
        points.append(p)
        faces.append(f+total)
        couleurs.append(c)
        total += len(p)
    # Une transparence de .3 signale des cheveux à dessiner au shader.
    return np.vstack(points), np.vstack(faces), np.column_stack([np.vstack(couleurs), np.full(total, .3)])


def animer(source, cheveux, faces):
    # Reconstituer la rotation rigide de la tête par ajustement des sommets de peau.
    tete = source[:,types == 0]
    centre = tete.mean(1)
    local = tete-centre[:,None]
    u, _, vt = np.linalg.svd(local[0].T @ local)
    rotations = u @ vt
    assert np.max(abs(local[0] @ rotations-local)) < .002
    poses = (cheveux-centre[0]) @ rotations + centre[:,None]
    souplesse = np.clip((1.124-cheveux[:,1])/.15,0,1)**2
    for i in range(1,len(poses)):
        phase = ((i-1)%30)*np.pi/15
        course = i > 30
        poses[i,:,0] += souplesse*np.sin(phase-.65)*(.010 if course else .005)
        poses[i,:,2] -= souplesse*(1+.45*np.cos(2*phase))*(.041 if course else .009)
    # Normales lissées après la déformation.
    a,b,c = faces.T
    normales = np.zeros_like(poses)
    for p, nor in zip(poses,normales):
        face = np.cross(p[c]-p[a],p[b]-p[a])
        for indices in faces.T:
            np.add.at(nor,indices,face)
    normales /= np.maximum(1e-10,np.linalg.norm(normales,axis=2,keepdims=True))
    return poses,np.rint(127.5*(1+normales))


def charger(suffixe, dtype):
    def lire(prefixe,k):
        fichier = assets / f"heros{prefixe}_{suffixe}.bin"
        return np.fromfile(fichier,dtype,count=k*n*4).reshape(k,n,4)[:,:,:3]
    return np.concatenate([lire("",31),lire("_course",30)])


def habiller(couleurs):
    # Les teintes de l'aventurière, par partie du corps.
    teintes = {52: (.435, .470, .235), 40: (.545, .425, .300), 49: (.545, .425, .300),
               41: (.430, .255, .150), 50: (.430, .255, .150), 42: (.270, .160, .100), 51: (.270, .160, .100)}
    sorte = types[garder]
    couleurs = couleurs.copy()
    for k, teinte in teintes.items():
        couleurs[sorte == k, :3] = teinte
    return couleurs


def ruban(centre, u, v, zone, largeur, epaisseur, teinte, corps_faces, pos, nor, arc=(0, 2*np.pi), n=36, depasse=0.):
    """Une bande posée sur la tunique, accrochée à ses triangles pour la suivre dans chaque pose."""
    ferme = arc[1]-arc[0] > 6.28
    axe = np.cross(u, v)
    repos = pos[0]
    tri = repos[corps_faces]
    f = corps_faces[zone(tri.mean(1))]
    a, b, c = repos[f].transpose(1, 0, 2)
    angles = np.linspace(*arc, n, endpoint=not ferme)
    accroches, rayons = [], []
    for hauteur in (-largeur/2, largeur/2):
        o = centre+axe*hauteur
        for angle in angles:
            d = np.cos(angle)*u+np.sin(angle)*v
            h = np.cross(d, c-a)
            det = np.einsum("ij,ij->i", b-a, h)
            det = np.where(abs(det) < 1e-12, 1e-12, det)
            bu = np.einsum("ij,ij->i", o-a, h)/det
            q = np.cross(o-a, b-a)
            bv = q@d/det
            t = np.einsum("ij,ij->i", c-a, q)/det
            t[(bu < -.02) | (bv < -.02) | (bu+bv > 1.02)] = -1
            k = t.argmax()
            assert t[k] > 0, (centre, angle)
            accroches.append((f[k], np.array([1-bu[k]-bv[k], bu[k], bv[k]]), d))
            rayons.append(t[k])
    # Lisser le rayon : la bande tend le tissu au lieu d'en suivre chaque creux.
    r = np.array(rayons).reshape(2, n)
    lisse = r.copy()
    for _ in range(3):
        voisins = np.pad(lisse, ((0, 0), (1, 1)), mode="wrap" if ferme else "edge")
        lisse = np.maximum(r, (voisins[:, :-2]+voisins[:, 1:-1]+voisins[:, 2:])/3)
    ecart = (lisse-r).ravel()
    rangs = [(0, -.002), (0, epaisseur), (1, epaisseur), (1, -.002)]
    sommets = np.zeros((len(pos), 4*n, 3))
    normales = np.zeros_like(sommets)
    for j, (bord, sortie_) in enumerate(rangs):
        for k in range(n):
            ids, poids, d = accroches[bord*n+k]
            normale = np.einsum("j,ijk->ik", poids, nor[:, ids]/127.5-1)
            normale /= np.linalg.norm(normale, axis=1, keepdims=True)
            sommets[:, j*n+k] = np.einsum("j,ijk->ik", poids, pos[:, ids])+normale*(ecart[bord*n+k]+sortie_)
            normales[:, j*n+k] = normale
    # Prolonger la bande vers le bas, pour couvrir l'ourlet d'une manche.
    if depasse:
        bas, haut = (sommets[:, :2*n], sommets[:, 2*n:][:, np.r_[n:2*n, 0:n]])
        if bas[0, :, 1].mean() > haut[0, :, 1].mean():
            bas, haut = sommets[:, 2*n:], sommets[:, :2*n][:, np.r_[n:2*n, 0:n]]
        bas += (bas-haut)*depasse
    faces = []
    for j in range(3):
        for k in range(n if ferme else n-1):
            p, q = j*n+k, j*n+(k+1) % n
            faces += [[p, q, q+n], [p, q+n, p+n]]
    return sommets, np.rint(127.5*(1+normales)), np.array(faces), np.tile([*teinte, 0.], (4*n, 1))


def tenue(pos, nor, corps_faces):
    X, Y, Z = np.eye(3)
    faces = corps_faces[(types[garder][corps_faces] == 52).all(1)]
    torse = lambda m: abs(m[:, 0]) < .128
    cuir, or_, creme = (.400, .235, .130), (.800, .600, .260), (.860, .790, .640)
    pieces = []
    # Sangle : de l'épaule droite à la hanche gauche.
    haut = np.array([-.066, .985, 0])-np.array([.078, .735, 0])
    haut /= np.linalg.norm(haut)
    pieces.append(ruban(np.array([.004, .862, .003]), haut, Z, torse, .022, .006, cuir, faces, pos, nor, n=48))
    pieces.append(ruban(np.array([.004, .862, .003]), haut, Z, torse, .030, .010, or_, faces, pos, nor, (1.02, 1.30), 5))
    # Ceinture et sa boucle.
    pieces.append(ruban(np.array([0, .735, .004]), Z, X, torse, .026, .008, cuir, faces, pos, nor, n=40))
    pieces.append(ruban(np.array([0, .735, .004]), Z, X, torse, .036, .012, or_, faces, pos, nor, (-.22, .22), 5))
    # Revers crème au bout des manches.
    for s in (-1, 1):
        bras = np.array([s*.30, -.954, 0])
        cote = np.array([.954, s*.30, 0])
        pieces.append(ruban(np.array([s*.128, .830, .004]), cote, Z, lambda m, s=s: (m[:, 0]*s > .070) & (m[:, 1] < .90) & (m[:, 1] > .77), .026, .006, creme, faces, pos, nor, n=22, depasse=.75))
    return pieces


couleur, indices = corps()
points, faces, teintes = coiffure()
pos = charger("pos","<f2").astype(float)
nor = charger("nor","u1")
p, normals = animer(pos,points,faces)
couleur = habiller(couleur)
morceaux = tenue(pos[:, garder], nor[:, garder].astype(float), indices)
positions = np.concatenate([pos[:,garder],p]+[m[0] for m in morceaux],axis=1)
normales = np.concatenate([nor[:,garder],normals]+[m[1] for m in morceaux],axis=1)
listes, total = [indices, faces+len(couleur)], len(couleur)+len(points)
for m in morceaux:
    listes.append(m[2]+total)
    total += m[0].shape[1]
triangles = np.vstack(listes)
teintes = np.vstack([teintes]+[m[3] for m in morceaux])
with (sortie / "fille.meshbin").open("wb") as f:
    np.array([positions.shape[1],triangles.size],"<i4").tofile(f)
    np.vstack([couleur,teintes]).astype("<f4").tofile(f)
    triangles.astype("<i4").tofile(f)
ecrire(sortie / "fille",positions[:31],normales[:31])
ecrire(sortie / "fille_course",positions[31:],normales[31:])
print("Fille",positions.shape[1],"sommets,",len(triangles),"triangles")
