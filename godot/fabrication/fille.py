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
# Les cinq pièces des oreilles, cachées sous les tempes, restent propres au garçon.
garder = (types < 2) | (types > 32)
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


RAIE = -.36


def fil(u):
    """De la raie décentrée à la boucle. u=0 nuque, |u|=1 tempe."""
    s, cote = abs(u), np.sign(u)
    az = cote*(np.pi-2.10*s) if u else np.pi
    sx, cz = np.sin(az), np.cos(az)
    devant = np.clip((s-.42)/.5, 0, 1)
    devant *= devant*(3-2*devant)
    m = lambda a,b: a+(b-a)*devant
    libre = lambda r,y: np.array([sx*r,y,.008+cz*r])
    # La raie se prolonge sur le sommet en arrière du front.
    debut = np.array([RAIE*.108, 1.279-.056*devant**2, -.018+.138*devant])
    arc = crane(az,1.10,1.145)
    # Seules les deux mèches de chaque tempe sont couchées vers l’arrière.
    front = s > .7
    sommet = (1.257 if cote>0 else 1.242) if front else (1.271 if cote>0 else 1.244)
    arc = arc*(1-devant)+np.array([.009 if cote>0 else -.065,sommet,.092 if front else .113])*devant
    return np.array([debut,arc,crane(az*m(1,.62),m(.69,.49),1.15+(-.015 if front else .035)*devant),
                     crane(az*m(1,.91),.22,1.135),libre(.126,1.139),
                     libre(.131,1.094),libre(.119,1.054),
                     libre(.135,1.017),libre(.125,.999),libre(.103,1.008)])


def nappe(u, demi, phase, ton, fin=0., joue=False, decalage=0):
    """Nappe bombée refermée sur elle-même, section elliptique et bout arrondi."""
    rangs, colonnes = (25,8) if joue else (32,14)
    v = np.linspace(0,1,rangs)
    ligne = courbe(fil(u),rangs)
    az = np.sign(u)*(np.pi-2.10*abs(u)) if u else np.pi
    radial = np.array([np.sin(az),0,np.cos(az)])
    travers = np.array([radial[2],0,-radial[0]])
    if joue==3:
        # Mèche latérale indépendante, glissée sous les ondulations de la version 02.
        ligne = courbe(np.array([[.085,1.207,.065],[.107,1.174,.054],
            [.116,1.147,.030],[.111,1.118,.009],[.116,1.091,.013],
            [.113,1.071,.009],[.106,1.053,-.014],[.102,1.046,-.042]]),rangs)
        ligne[:,0] *= np.sign(u)
    elif joue==2:
        ligne = courbe(np.array([[-.039,1.223,.120],[-.016,1.238,.119],
            [.032,1.226,.124],[.068,1.201,.121],[.098,1.18,.103],
            [.120,1.155,.074],[.121,1.134,.048]]),rangs)
    elif joue:
        ligne = courbe(np.array([[-.049,1.233,.113],[-.086,1.205,.109],
            [-.099,1.153,.103],[-.099,1.121,.085],[-.098,1.098,.072],
            [-.105,1.073,.075]]),rangs)
    else:
        force = np.clip((v-.26)/.37,0,1)
        vague = np.sin(3*np.pi*v+phase)*force
        ligne += (.018*vague)[:,None]*travers
        ligne += (.008*force*np.sin(4*np.pi*v+phase))[:,None]*radial
        ligne[:,1] += (fin+.009*abs(u)**1.5)*force**2
        # Les mèches recouvrent la tempe puis retrouvent la boucle existante.
        tempe = np.clip((abs(u)-.43)/.49,0,1)
        recul = np.interp(v,[0,.28,.40,.51,.64,.81,1],[0,0,.049,.100,.102,.069,.056])
        ligne[:,2] -= recul*tempe*(1.04 if u<0 else 1.0)
        ligne[:,0] -= u*tempe*.011*force
        ligne[:,1] += .003*tempe*force
    sens = np.gradient(ligne,axis=0)
    sens /= np.linalg.norm(sens,axis=1,keepdims=True)
    dehors = ligne-CENTRE
    dehors[:,1] = np.maximum(dehors[:,1],0)
    dehors[v>.70] = radial
    # Le repère suit la boucle jusqu'au retour vers l'intérieur.
    axe = np.cross(dehors,sens)
    axe[v>.68] = travers
    if joue==3:
        axe[:] = [0,0,1]
    axe -= (axe*sens).sum(1,keepdims=True)*sens
    axe /= np.linalg.norm(axe,axis=1,keepdims=True)
    for k in range(1,rangs):
        if axe[k]@axe[k-1]<0:
            axe[k]*=-1
    normal = np.cross(sens,axe)
    a = np.arange(colonnes)*2*np.pi/colonnes
    w = np.sin(a)
    largeur = np.interp(v,[0,.16,.34,.68,.89,1],[.45,.88,1.,1.,.72,.32])
    pince = np.sqrt(np.clip(1-((v-.5)*2)**12,0,1))
    if joue==1:
        largeur *= 1-v*.78
    p = ligne[:,None]+(largeur*pince)[:,None,None]*(
        demi*w[None,:,None]*axe[:,None]+(.004 if joue==1 else .008 if joue==2 else .014 if joue==3 else .012)*np.cos(a)[None,:,None]*normal[:,None])
    if not joue:
        # Rentrer les longueurs vers la nuque sans déplacer les racines ni les mèches du visage.
        bas = np.clip((1.17-p[:,:,1])/.088,0,1)
        bas *= bas*(3-2*bas)
        arriere = np.clip((.026-p[:,:,2])/.045,0,1)
        arriere *= arriere*(3-2*arriere)
        x = p[:,:,0]
        x -= np.sign(x)*bas*arriere*.46*np.maximum(abs(x)-.098,0)
        nuque = np.clip((1.131-p[:,:,1])/.073,0,1)
        nuque *= nuque*(3-2*nuque)
        p[:,:,2] -= .15*nuque*arriere*(p[:,:,2]-.008)
        p = onduler(p,u)
        # Lisser les plis latéraux sans déplacer la racine ni la boucle terminale.
        if abs(u) >= .55:
            doux = p.copy()
            for _ in range(4):
                doux[1:-1] = .25*doux[:-2]+.5*doux[1:-1]+.25*doux[2:]
            poids = np.clip((1.17-p[:,:,1])/.045,0,1)*np.clip((p[:,:,1]-1.025)/.04,0,1)
            poids *= np.clip((.019-p[:,:,2])/.034,0,1)
            p += poids[:,:,None]*(doux-p)
        bout = np.clip((v-.68)/.19,0,1)
        p[:,:,1] += .001*decalage*(bout*bout*(3-2*bout))[:,None]
    # Repousser le dessous des mèches hors de la tête, y compris les tempes.
    r = np.linalg.norm((p-CENTRE)/RAYONS,axis=2)
    p = CENTRE+(p-CENTRE)*np.maximum(1,1.061/r)[:,:,None]
    return fermer(p,w,v,ton)


def onduler(p, u):
    """Décaler les courbes de la nuque en conservant la bordure du visage."""
    x,y,z = p.transpose(2,0,1)
    def fondu(t):
        t = np.clip(t,0.,1.)
        return t*t*(3-2*t)
    t = (1.175-y)/.18
    dos = fondu((-z-.032)/.055)*fondu(t/.43)
    # Donner aux boucles des longueurs et des inflexions distinctes.
    fin = fondu((t-.58)/.4)
    phase = 2*np.pi*t+4.5*u+.65*np.sin(8*u)
    dos *= fondu((y-1.011)/.045)
    dos *= fondu((.115-abs(x))/.032+fondu((y-1.058)/.059))
    # Lisser les plis en conservant le rayon des sections et la forme des pointes.
    centre = p.mean(axis=1,keepdims=True)
    courbe_douce = centre.copy()
    for _ in range(5):
        courbe_douce[1:-1] = (.25*courbe_douce[:-2]+.5*courbe_douce[1:-1]+.25*courbe_douce[2:])
    p += dos[:,:,None]*(courbe_douce-centre)
    y += dos*(.013*np.sin(9*u+1.6)+.006*np.sin(7*t+u))
    x += dos*(.009*np.sin(phase)+.008*np.sin(8*t-1.6))*fondu((.113-abs(x))/.047)
    z -= dos*(.004+.005*np.cos(phase+.85))
    y += dos*fin*(.003+.006*np.sin(10*u+.7))
    return p


def cascade(controle, largeur, ton):
    """Une boucle secondaire effilée qui revient sous une mèche plus large."""
    ligne = courbe(np.asarray(controle)*.001,26)
    v = np.linspace(0,1,len(ligne))
    sens = np.gradient(ligne,axis=0)
    sens /= np.linalg.norm(sens,axis=1,keepdims=True)
    dehors = ligne-CENTRE
    dehors[:,1] = 0
    axe = np.cross(dehors,sens)
    axe /= np.linalg.norm(axe,axis=1,keepdims=True)
    normal = np.cross(sens,axe)
    a = np.arange(10)*np.pi/5
    w = np.sin(a)
    profil = np.sin(np.pi*v)**.54*(1.15-.53*v)
    p = ligne[:,None]+largeur*profil[:,None,None]*(
        w[None,:,None]*axe[:,None]+.48*np.cos(a)[None,:,None]*normal[:,None])
    return fermer(p,w,.43+.56*v,ton)


def boucles():
    # Points en millimètres, des mèches hautes vers les pointes.
    return [
        cascade([[-79,1172,-75],[-94,1136,-89],[-102,1100,-90],[-94,1066,-98],[-79,1042,-101],[-78,1020,-94],[-85,1015,-77]],.019,.52),
        cascade([[-48,1170,-100],[-39,1130,-123],[-46,1096,-121],[-50,1070,-114],[-41,1042,-121],[-27,1013,-116],[-33,1002,-99],[-45,1008,-85]],.020,.58),
        cascade([[29,1165,-108],[44,1124,-124],[42,1097,-121],[22,1060,-125],[19,1034,-124],[28,1014,-114],[41,1012,-89]],.022,.49),
        cascade([[99,1156,-46],[108,1111,-72],[99,1086,-92],[80,1056,-100],[77,1032,-100],[84,1019,-84],[83,1017,-61]],.016,.59),
    ]


def fermer(p,w,v,ton):
    rangs,colonnes = p.shape[:2]
    ids = np.arange(rangs*colonnes).reshape(rangs,colonnes)
    ids[0] = 0
    ids[-1] = ids[-1,0]
    suivant = np.roll(ids,-1,axis=1)
    q = np.stack([ids[:-1],ids[1:],suivant[1:],suivant[:-1]],axis=2).reshape(-1,4)
    f = np.vstack([q[:,[0,1,2]],q[:,[0,2,3]]])
    f = f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]
    couleurs = np.stack(np.broadcast_arrays(ton,.5+.5*w,v[:,None]),axis=2)
    utiles,indices = np.unique(f.ravel(),return_inverse=True)
    return p.reshape(-1,3)[utiles],indices.reshape(-1,3),couleurs.reshape(-1,3)[utiles]


def calotte():
    # Le fond sombre sous les mèches. Le front et les tempes restent dégagés.
    nh, na = 12, 40
    az = np.linspace(0, 2*np.pi, na, endpoint=False)
    ecart = np.abs((az+np.pi) % (2*np.pi)-np.pi)
    bas = np.interp(ecart, [0, .5, 1., 1.35, 1.7, np.pi], [.39, .28, .06, -.25, -.45, -.62])
    pts = [crane(0, np.pi/2, 1.078)]
    for i in range(1, nh+1):
        for a, b in zip(az, bas):
            pts.append(crane(a, np.pi/2+(b-np.pi/2)*i/nh, 1.078))
    faces = [[0, 1+(k+1) % na, 1+k] for k in range(na)]
    for i in range(nh-1):
        for k in range(na):
            a, b = 1+i*na+k, 1+i*na+(k+1) % na
            faces += [[a, b, b+na], [a, b+na, a+na]]
    return np.array(pts), np.array(faces), np.tile([1., .5, 0.], (len(pts), 1))


def racines(cote):
    """Deux pans bombés, sous les mèches, séparés par un sillon très fin."""
    t,z = np.meshgrid(np.linspace(0,1,16)**1.35,np.linspace(-.082,.113,23))
    raie = -.020-.018*np.sin((z+.035)*14)
    x = raie+(cote*.106-raie)*t
    r = (x/RAYONS[0])**2+((z-CENTRE[2])/RAYONS[2])**2
    rayon = 1.122+.016*np.sin(np.pi*t)-.024*t**4
    y = CENTRE[1]+RAYONS[1]*np.sqrt(np.maximum(.01,rayon**2-r))
    pts = np.stack((x,y,z),axis=-1).reshape(-1,3)
    i = np.arange(t.size).reshape(t.shape)[:-1,:-1].ravel()
    f = np.vstack([np.column_stack([i,i+1,i+16]),np.column_stack([i+1,i+17,i+16])])
    f = f[np.all(r.ravel()[f]<1.19,axis=1)]
    flux = 126*z+6*t*t+2*np.sin(34*z+4*t)
    ton = .47+.07*np.sin(flux)
    ton[:,0] = 0.
    teinte = np.stack([ton,.5+.43*np.sin(flux),.05+.14*t],axis=2)
    utiles, indices = np.unique(f.ravel(), return_inverse=True)
    return pts[utiles], indices.reshape(-1,3), teinte.reshape(-1,3)[utiles]


def coiffure():
    pieces = [calotte()]

    # Décalage en mm des onze pointes, de gauche à droite.
    pointes = (0,4,0,2,7,-2,4,0,6,1,0)
    for k,u in enumerate(np.linspace(-.92,.92,11)):
        pieces.append(nappe(u,.034 if abs(u)<.9 else .028,
            k*1.17,.32+.33*(k%4)/3,.008*np.cos(k*2)+.004*np.sin(k*4), decalage=pointes[k]))
    pieces.append(nappe(-1.,.008,0.,.42,joue=True))
    pieces.append(nappe(.96,.021,.22,.52,joue=2))
    for cote in [-1,1]:
        pieces.append(nappe(cote,.045,0.,.43,joue=3))
    pieces.extend([racines(-1),racines(1)])
    pieces.extend(boucles())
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


couleur, indices = corps()
points, faces, teintes = coiffure()
pos = charger("pos","<f2").astype(float)
nor = charger("nor","u1")
p, normals = animer(pos,points,faces)
positions = np.concatenate([pos[:,garder],p],axis=1)
normales = np.concatenate([nor[:,garder],normals],axis=1)
triangles = np.vstack([indices,faces+len(couleur)])
assert len(triangles) <= 25000
with (sortie / "fille.meshbin").open("wb") as f:
    np.array([positions.shape[1],triangles.size],"<i4").tofile(f)
    np.vstack([couleur,teintes]).astype("<f4").tofile(f)
    triangles.astype("<i4").tofile(f)
ecrire(sortie / "fille",positions[:31],normales[:31])
ecrire(sortie / "fille_course",positions[31:],normales[31:])
print("Fille",positions.shape[1],"sommets,",len(triangles),"triangles")
