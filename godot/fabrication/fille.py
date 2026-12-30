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


def meche(points, largeur, epaisseur, ton, anneaux=11, cotes=8, pointe=2.3):
    # Une mèche : une lame bombée, large au milieu et pointue au bout.
    axe = courbe(np.array(points), anneaux)
    sens = np.gradient(axe, axis=0)
    sens /= np.linalg.norm(sens, axis=1, keepdims=True)
    dehors = axe-(CENTRE+[0, -.02, 0])
    dehors[:, 1] *= np.where(axe[:, 1] > CENTRE[1], 1, .15)
    dehors -= (dehors*sens).sum(1, keepdims=True)*sens
    dehors /= np.linalg.norm(dehors, axis=1, keepdims=True)
    travers = np.cross(dehors, sens)
    t = np.linspace(0, 1, anneaux)
    profil = np.where(t < .5, .62+.38*np.sin(np.pi*t), 1-np.clip((t-.5)/.5, 0, 1)**pointe)
    a = np.arange(cotes)*2*np.pi/cotes
    forme = axe[:, None] + (np.cos(a)[None, :, None]*travers[:, None]*(largeur/2*profil)[:, None, None]
                            + np.sin(a)[None, :, None]*dehors[:, None]*(epaisseur/2*profil**.6)[:, None, None])
    sommets = forme.reshape(-1, 3)
    ids = np.arange(len(sommets)).reshape(anneaux, cotes)
    s = np.roll(ids, -1, 1)
    q = np.stack([ids[:-1], ids[1:], s[1:], s[:-1]], 2).reshape(-1, 4)
    faces = np.vstack([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    # Le dessus bombé est plus clair que les bords ; un reflet passe à mi-hauteur.
    reflet = np.exp(-((t-.36)/.13)**2)[:, None]*np.maximum(0, np.sin(a))[None]**2
    nuance = ton*(.82+.20*np.maximum(0, np.sin(a))[None]+.95*reflet-.12*(1-t)[:, None])
    return sommets, faces, nuance.ravel()


def calotte():
    # Le fond sombre sous les mèches. Le front et les tempes restent dégagés.
    nh, na = 12, 40
    az = np.linspace(0, 2*np.pi, na, endpoint=False)
    ecart = np.abs((az+np.pi) % (2*np.pi)-np.pi)
    bas = np.interp(ecart, [0, .5, 1., 1.35, 1.7, np.pi], [.66, .60, -.10, -.30, -.45, -.62])
    pts = [crane(0, np.pi/2, 1.05)]
    for i in range(1, nh+1):
        for a, b in zip(az, bas):
            pts.append(crane(a, np.pi/2+(b-np.pi/2)*i/nh, 1.05))
    faces = [[0, 1+(k+1) % na, 1+k] for k in range(na)]
    for i in range(nh-1):
        for k in range(na):
            a, b = 1+i*na+k, 1+i*na+(k+1) % na
            faces += [[a, b, b+na], [a, b+na, a+na]]
    return np.array(pts), np.array(faces), np.full(len(pts), .62)


def coiffure():
    hasard = np.random.default_rng(12)
    r = lambda k: hasard.uniform(-k, k)
    pieces = [calotte()]
    raie = -.32   # la raie, un peu à gauche du visage
    # L'arrière : une couche dessous, puis de grandes mèches du sommet jusqu'aux épaules.
    for couche, nombre, bas, large in [(0, 9, .996, .070), (1, 11, .984, .074)]:
        for k in range(nombre):
            az = np.interp(k, [0, nombre-1], [1.62-.27*couche, 2*np.pi-1.62+.27*couche])+r(.05)
            x, _, z = crane(az, 0, 1.)-CENTRE
            relief = .035*(-1)**k*couche   # une mèche sur deux ressort
            creux, pointe = 1.01+.07*couche+relief, 1.13+.15*couche+2*relief+r(.05)
            bas_k = bas+r(.014)
            pli, fin = [np.array([x*p+dx, y, CENTRE[2]+z*p*(.86 if z < 0 else 1)])
                        for p, y, dx in [(creux, 1.050, 0), (pointe, bas_k, r(.010))]]
            debut = [crane(raie+(az-raie)*.25, 1.36, 1.05+.04*couche)]
            pieces.append(meche(debut+[crane(az, 1.05, 1.06+.06*couche), crane(az, .55, 1.08+.07*couche+relief),
                                       crane(az+r(.05), .02, 1.08+.09*couche+relief), pli, fin], large, .040, .88+.24*couche+3*relief+r(.10), 15, 8, 1.7))
    # Deux mèches longues de chaque côté du visage, devant les oreilles.
    for s, az, bas, ecarte in [(1, 1.12, .985, .108), (1, 1.36, 1.000, .110), (-1, 1.10, .990, .106), (-1, 1.36, 1.000, .110)]:
        pieces.append(meche([crane(raie, 1.20, 1.07), crane(s*az*.80, .78, 1.14), crane(s*az, .12, 1.14),
                             np.array([s*ecarte, 1.095, .070 if az < 1.2 else .040]), np.array([s*(ecarte-.010), 1.035, .072 if az < 1.2 else .040]),
                             np.array([s*(ecarte-.022), bas, .084 if az < 1.2 else .054])], .052, .032, 1.06+r(.10), 14, 8, 1.6))
    # La frange balayée : la plupart des mèches vont vers +x, deux de l'autre côté.
    for debut, fin, bas, large, ray in [(-.30, -.06, .10, .044, .02), (-.24, .26, -.02, .056, .05), (-.18, .62, .02, .056, .02), (-.12, .95, -.30, .064, .06),
                                        (-.38, -.40, -.02, .054, .04), (-.44, -.82, -.12, .058, .02), (-.46, -1.02, -.42, .056, .05)]:
        pieces.append(meche([crane(raie+debut*.3, 1.22, 1.07), crane(debut*.75+fin*.25, .95, 1.12+ray), crane(debut*.4+fin*.6, .55, 1.15+ray),
                             crane(fin*.88+debut*.12, bas+.24, 1.13+ray), crane(fin+.20*np.sign(fin), bas, 1.12)], large, .034, 1.08+r(.14), 13, 8, 1.35))
    points, faces, tons = [], [], []
    total = 0
    for p, f, t in pieces:
        # Orienter chaque pièce vers l'extérieur, comme le calcul des normales plus bas.
        a, b, c = p[f[:, 0]], p[f[:, 1]], p[f[:, 2]]
        if np.einsum("ij,ij->i", np.cross(c-a, b-a), (a+b+c)/3-p.mean(0)).sum() < 0:
            f = f[:, [0, 2, 1]]
        points.append(p)
        faces.append(f+total)
        tons.append(t)
        total += len(p)
    tons = np.concatenate(tons)
    couleurs = np.column_stack([tons[:, None]*[.285, .262, .290], np.zeros(len(tons))])
    return np.vstack(points), np.vstack(faces), couleurs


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


couleur, indices = corps()
points, faces, teintes = coiffure()
pos = charger("pos","<f2").astype(float)
nor = charger("nor","u1")
p, normals = animer(pos,points,faces)
positions = np.concatenate([pos[:,garder],p],axis=1)
normales = np.concatenate([nor[:,garder],normals],axis=1)
triangles = np.vstack([indices,faces+len(couleur)])
with (sortie / "fille.meshbin").open("wb") as f:
    np.array([positions.shape[1],triangles.size],"<i4").tofile(f)
    np.vstack([couleur,teintes]).astype("<f4").tofile(f)
    triangles.astype("<i4").tofile(f)
ecrire(sortie / "fille",positions[:31],normales[:31])
ecrire(sortie / "fille_course",positions[31:],normales[31:])
print("Fille",positions.shape[1],"sommets,",len(triangles),"triangles")
