"""Produit les deux niveaux de détail directement à partir des GLB du fabricant."""
import json, struct
from pathlib import Path
import numpy as np
ICI = Path(__file__).resolve().parent
def source(nom,lot=None):
    data=(ICI/'../projet/assets'/(f'{nom}_loin.glb' if lot is None else f'{nom}.glb')).read_bytes()
    taille=struct.unpack_from('<I',data,12)[0]
    doc=json.loads(data[20:20+taille])
    def lire(i,n):
        a=doc['accessors'][i]
        buf=doc['bufferViews'][a['bufferView']]
        return np.frombuffer(data,dtype='<u4' if n==1 else '<f4',count=a['count']*n,offset=28+taille+buf['byteOffset']).reshape(-1,n).copy()
    k=0 if lot is None else next(m["primitives"][0]["attributes"]["POSITION"] for m in doc["meshes"] if m["name"]==lot)
    return lire(k,3),lire(k+1,3),lire(k+2,2),lire(k+3,4),lire(k+4,1).reshape(-1,3)

def compacter(nom,loin):
    v,n,u,c,f=source(nom)
    # Conserver les volumes de la version sans chanfreins. Remplacer les rangs
    # de tuiles par la couverture continue, striée dans la matière.
    types=u[f[:,0],0]
    f=f[types!=6] if nom=="taverne" else f[(types!=6)&(types!=4)]
    if not loin:
        f=f[u[f[:,0],0]!=3]
    def ajouter(p,indices,teinte,style,normal):
        nonlocal v,n,u,c,f
        f=np.vstack((f,np.array(indices)+len(v)))
        v=np.vstack((v,p))
        n=np.vstack((n,np.tile(normal,(len(p),1))))
        c=np.vstack((c,np.tile(teinte,(len(p),1))))
        u=np.vstack((u,np.tile([style,0],(len(p),1))))
    def pan(p):
        axe=np.cross(p[1]-p[0],p[2]-p[0])
        axe*=np.sign(axe[1])/np.linalg.norm(axe)
        ajouter(p,[[0,1,2]] if len(p)==3 else [[0,1,2],[0,2,3]],[.32,.56,.87,.82],4,axe)
    if nom=='taverne':
        # Le lot toit porte aussi le lettrage doré et la voile.
        # Garder les huit bandes et l'ourlet de la voile originale.
        toile=(u[:,0]==4)&(v[:,1]<3.05)&(v[:,2]>2.75)&(v[:,0]<0)
        u[(u[:,0]==4)&(v[:,1]<4.2),0]=7
        if not loin:
            f=f[~toile[f].all(axis=1)]
            a,b,_,d,g=source(nom,"toit")
            g=g[((a[:,1]<3.05)&(a[:,2]>2.75)&(a[:,0]<0))[g].all(axis=1)]
            f=np.vstack([f,g+len(v)])
            v=np.vstack([v,a]);n=np.vstack([n,b]);c=np.vstack([c,d])
            u=np.vstack([u,np.tile([7,0],(len(a),1))])
    elif nom=='maison':
        for s in [-1,1]:
            pan(np.array([[0,7.56,-3.36],[0,7.56,3.36],[2.83*s,5.51,3.36],[2.83*s,5.51,-3.36]]))
        pan(np.array([[2.31,3.9,.1],[2.31,3.9,2.8],[4.74,2.8,2.8],[4.74,2.8,.1]]))
    else:
        coins=[[x,5.51,z] for x,z in [(2.3,2.3),(2.3,-2.3),(-2.3,-2.3),(-2.3,2.3)]]
        for j in range(4): pan(np.array([[0,7.81,0],coins[j-1],coins[j]]))
    if loin:
        # Regrouper les sommets proches, sans jamais percer la coque.
        for pas in np.arange(.09,.5,.01):
            _,inv=np.unique(np.rint(v/pas),axis=0,return_inverse=True)
            inv=inv.ravel()
            centres=np.array([np.bincount(inv,x)/np.bincount(inv) for x in v.T]).T
            tri=np.sort(inv[f],axis=1)
            ok=(tri[:,0]!=tri[:,1])&(tri[:,1]!=tri[:,2])
            _,ids=np.unique(tri[ok],axis=0,return_index=True)
            if len(ids)<4160:break
        v=centres[inv]
        f=f[ok][np.sort(ids)]
    ids,f=np.unique(f.ravel(),return_inverse=True)
    f=f.reshape(-1,3)
    v,n,u,c=[a[ids] for a in (v,n,u,c)]
    # Feuilles en losanges et fleurs à coeur doré. Même répartition par
    # jardinière, même orientation que les instances source.
    for forme in ['petale','feuille']:
        src=np.fromfile(ICI/f'pieces/i_{nom}_{forme}.bin','<f4').reshape(-1,20)
        pas=max(1,int(np.ceil(len(src)/(195 if loin else 1050))))
        points=[];normales=[];couleurs=[];faces=[]
        for q in src[::pas]:
            centre=q[[3,7,11]]
            m=q[:12].reshape(3,4)[:,:3]
            a,b=m[:,0],m[:,2]
            taille=.106*pas**.32
            fleur=forme=='petale' and not loin
            count=6 if fleur else 4
            base=len(points)
            for i in range(count):
                t=i*2*np.pi/count
                points.append(centre+taille*(np.cos(t)*a+np.sin(t)*b*(1 if fleur else .8)))
                normales.append(m[:,1]/np.linalg.norm(m[:,1]))
                couleurs.append([*q[12:15],1])
            if fleur:
                points.append(centre+m[:,1]*.03)
                normales.append(normales[-1]);couleurs.append([1,.8,.16,0])
                faces.extend([[base+6,base+i,base+(i+1)%6] for i in range(6)])
            else: faces.extend([[base,base+1,base+2],[base,base+2,base+3]])
        f=np.vstack([f,np.array(faces)+len(v)])
        v=np.vstack([v,points]);n=np.vstack([n,normales]);c=np.vstack([c,couleurs])
        u=np.vstack([u,np.tile([6,0],(len(points),1))])
    print(nom,loin,len(f))
    assert len(f)<= ((5998 if nom=='taverne' else 4998) if loin else 24998)
    with open(ICI/'pieces'/(nom+('_distance' if loin else '_proche')+'.bin'),'wb') as out:
        out.write(struct.pack('<II',len(v),len(f)*3))
        for a in [v,n,u,c]:a.astype('<f4').tofile(out)
        f[:,::-1].astype('<i4').tofile(out)

if __name__=='__main__':
    import sys
    for nom in sys.argv[1:]:
        if nom in ('maison','maison_tour','taverne'):
            for loin in [False,True]:compacter(nom,loin)
