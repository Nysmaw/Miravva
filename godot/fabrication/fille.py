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


def coiffure():
    # Anneaux de la raie vers les épaules. L'ouverture s'élargit aux tempes.
    largeur = 112
    angle = np.linspace(0, 2*np.pi, largeur+1)
    anneaux = []
    nuances = []
    for i in range(31):
        t = i/30
        v = min(1., t/.44)
        h = max(0., (t-.44)/.56)
        ouverture = 1.22 * (1 - np.exp(-3.7*v**3.8))
        a = ouverture + angle*(1-ouverture/np.pi)
        a += -.36*(1-v) + h*.12*np.sin(6*h+2*angle)
        boucle = 13*a + 1.07*np.sin(9*t + a*2) + .38*np.sin(5*a)
        onde = np.cos(boucle)
        rayon = np.sin(v*np.pi/2)
        r = rayon*(1 + .043*onde + .026*np.sin(a*4+5*t) +
                   h*(.15+.09*np.sin(10*h+2*a)) - .08*h**14)
        x = .130*r*np.sin(a) - .023*(1-v)**2
        y = 1.149 + .152*np.cos(v*np.pi/2) - h*(.163+.009*np.sin(5*a)+.007*onde)
        z = .012 + .136*r*np.cos(a) - .027*h
        # Mèche de devant balayée de côté, le front reste dégagé.
        y -= .032*np.maximum(np.cos(a),0)**3*rayon*(1+.45*np.sin(3*a))
        z += .015*np.maximum(np.cos(a),0)**3*rayon
        anneaux.append(np.stack((x,y,z), axis=1))
        nuances.append((.91+.115*onde+.04*np.cos(4*a)+.09*(1-t))[:,None])
    surface = np.array(anneaux)
    # Retourner les bords vers le crâne pour donner de l'épaisseur aux pointes.
    bord = np.vstack([surface[:-1,0],surface[-1],surface[-2::-1,-1]])
    interieur = bord.copy()
    interieur[:,[0,2]] *= .74
    interieur[:,1] += np.clip((1.14-interieur[:,1])*.32,-.035,.04)
    points = np.vstack([surface.reshape(-1,3), interieur])
    ids = np.arange(surface.size//3).reshape(surface.shape[:2])
    contour = np.r_[ids[:-1,0],ids[-1],ids[-2::-1,-1]]
    quads = np.vstack([np.stack([ids[:-1,:-1],ids[:-1,1:],ids[1:,1:],ids[1:,:-1]],2).reshape(-1,4),
                       np.array([[a,b,len(ids.flat)+i+1,len(ids.flat)+i]
                                 for i,(a,b) in enumerate(zip(contour,contour[1:]))])])
    faces = np.vstack([quads[:,[0,1,2]],quads[:,[0,2,3]]])
    tons = np.r_[np.array(nuances).ravel(),np.full(len(bord),.73)]
    couleurs = np.column_stack([tons[:,None]*[.286,.263,.276],np.zeros(len(tons))])
    return points, faces, couleurs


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
