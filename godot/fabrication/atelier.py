import numpy as np,json,struct,re,mapbox_earcut as ec
# Outils communs aux maisons : murs, fenêtres, tuiles, fleurs, ombres douces, version de loin.
# Une nouvelle maison = un fichier maison_xxx.py qui commence par « from atelier import * » et finit par finir().
import os
ICI=os.path.dirname(os.path.abspath(__file__))+'/';PROJET=ICI+'../projet/'
def glb(nom,M):
    bv=[];ac=[];ms=[];bb=b''
    def add(a,ct,ty,tgt):
        nonlocal bb
        b=a.tobytes();bb+=b'\0'*(-len(bb)%4);bv.append(dict(buffer=0,byteOffset=len(bb),byteLength=len(b),target=tgt));bb+=b
        q=dict(bufferView=len(bv)-1,componentType=ct,count=len(a) if ty!='SCALAR' else a.size,type=ty)
        if ty=='VEC3' and ct==5126:q.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        ac.append(q);return len(ac)-1
    for n,(v,nm,uv,c,f) in M.items():
        at=dict(POSITION=add(v.astype('<f4'),5126,'VEC3',34962),NORMAL=add(nm.astype('<f4'),5126,'VEC3',34962))
        if uv is not None:at['TEXCOORD_0']=add(uv.astype('<f4'),5126,'VEC2',34962)
        if c is not None:at['COLOR_0']=add(c.astype('<f4'),5126,'VEC4',34962)
        ms.append(dict(name=n,primitives=[dict(attributes=at,indices=add(f.astype('<u4').ravel(),5125,'SCALAR',34963))]));print(n,len(v),len(f))
    bb+=b'\0'*(-len(bb)%4)
    j=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=list(range(len(ms))))],nodes=[dict(name=m['name'],mesh=i) for i,m in enumerate(ms)],meshes=ms,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(bb))])).encode();j+=b' '*(-len(j)%4)
    open(PROJET+'assets/'+nom,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(j)+len(bb))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(bb),b'BIN\0')+bb)
import sys
LITE='loin' in sys.argv;GRAIN=1.;FIN=.03     # vue de loin : on oublie les pièces plus fines que ça
rng=np.random.default_rng(4);hx=lambda c:np.array([c>>16,c>>8&255,c&255])/255
class Bloc:
    def __init__(s):s.v=[];s.n=[];s.c=[];s.f=[];s.u=[]
    def face(s,P,c,n=None,F=None,u=None):   # polygone plat ; c = couleur, ou une par point
        P=np.array(P,float);
        if F is None:F=[[0,i,i+1] for i in range(1,len(P)-1)]
        F=np.array(F);m=np.cross(P[F[0][1]]-P[F[0][0]],P[F[0][2]]-P[F[0][0]]);m/=np.linalg.norm(m)+1e-12
        if n is None:n=np.tile(m,(len(P),1))
        else:
            n=np.array(n,float);n=np.tile(n,(len(P),1)) if n.ndim==1 else n
            if m@n[0]<0:F=F[:,::-1]
        c=np.array(c,float);c=np.tile(c,(len(P),1)) if c.ndim==1 else c;k=sum(map(len,s.v))
        s.v.append(P);s.n.append(n);s.c.append(np.c_[c,np.ones(len(P))]);s.f.append(F+k);s.u.append(np.zeros((len(P),2)) if u is None else np.array(u,float))
    def out(s):return tuple(np.concatenate(x) for x in(s.v,s.n,s.u,s.c,s.f))
B={k:Bloc() for k in('murs','pierre','bois','verre','toit')}
HU=np.random.default_rng(9)
def boite(b,c,o,U,V,W,e=.03):
    if LITE:
        o,U,V,W=(np.array(q,float) for q in(o,U,V,W));A=[U,V,W]
        if sorted(np.linalg.norm(a) for a in A)[1]<FIN:return
        for i in range(3):
            j,k=(i+1)%3,(i+2)%3
            for a in(-1,1):b.face([o+A[i]*a+A[j]*x+A[k]*y for x,y in((-1,-1),(1,-1),(1,1),(-1,1))],c,A[i]/np.linalg.norm(A[i])*a)
        return
    # boîte aux arêtes adoucies, axes U V W en demi-longueurs
    o,U,V,W=(np.array(q,float) for q in(o,U,V,W));A=[U,V,W];L=[np.linalg.norm(a) for a in A];D=[a/l for a,l in zip(A,L)];e=min(e,min(L)*.6)
    g_=int(np.argmax(L));du,dv=(HU.integers(8)+.5)/8+10,HU.random()+10     # sens des veines : la plus grande longueur
    def uv(q,i):
        t=[(np.array(x)-o)@D[m] for x in q for m in range(3)];t=np.array(t).reshape(-1,3);a,c_=[m for m in range(3) if m!=i]
        if a==g_:a,c_=c_,a
        return np.stack([t[:,a]+du,t[:,c_]+dv],1)
    P=lambda s,k:o+sum(D[i]*s[i]*(L[i]-(0 if i==k else e)) for i in range(3))
    for i in range(3):
        j,k=(i+1)%3,(i+2)%3
        for a in(-1,1):
            q=[]
            for x,y in((-1,-1),(1,-1),(1,1),(-1,1)):
                s=[0]*3;s[i]=a;s[j]=x;s[k]=y;q.append(P(s,i))
            b.face(q,c,D[i]*a,u=uv(q,i))
            for t in(-1,1):   # chanfreins entre la face i et la face j
                q=[]
                for m,l in((i,-1),(i,1),(j,1),(j,-1)):
                    s=[0]*3;s[i]=a;s[j]=t;s[k]=l;q.append(P(s,m))
                n=D[i]*a+D[j]*t;b.face(q,np.array(c)*1.1,n/np.linalg.norm(n),u=uv(q,i))
    for x in(-1,1):
        for y in(-1,1):
            for z in(-1,1):n=D[0]*x+D[1]*y+D[2]*z;b.face([P((x,y,z),i) for i in range(3)],c,n/np.linalg.norm(n))
def arche(u,w,v,h,n=7 if LITE else 14):
    r=w/2;a=np.linspace(0,np.pi,n);return [(u-r,v),(u+r,v)]+[(u+r*np.cos(t),v+h-r+r*np.sin(t)) for t in a]
def rond(u,v,r,n=20):return [(u+r*np.cos(t),v+r*np.sin(t)) for t in np.linspace(0,2*np.pi,n,endpoint=False)]
CREME=hx(0xf0d6b0);CLAIR=hx(0xf1dfc3);BRIQUE=hx(0xc27a48);BOIS=hx(0xb06a3c);OCRE=hx(0xdfa765);ENC=hx(0x7a4524)
VITRE=[0x3f8c98,0xa6dcd6]     # vitres vues de loin, du bas vers le haut
class Mur:
    def __init__(s,o,U,N):s.o=np.array(o,float);s.U=np.array(U,float);s.N=np.array(N,float);s.t=[]
    def P(s,u,v,d=0):return s.o+s.U*u+np.array([0,v,0])+s.N*d
    def plaque(s,b,ext,trous,c,d=0):
        if b is B['murs']:
            import triangle
            V=[];G=[];H_=[]
            for r in [ext]+trous:
                r=[q for i,q in enumerate(r) if np.hypot(q[0]-r[i-1][0],q[1]-r[i-1][1])>1e-6];k=len(V);V+=[tuple(map(float,q)) for q in r];G+=[(k+i,k+(i+1)%len(r)) for i in range(len(r))]
            for r in trous:H_.append(tuple(np.mean(r,0)))
            dd=dict(vertices=np.array(V),segments=np.array(G))
            if H_:dd['holes']=np.array(H_)
            t=triangle.triangulate(dd,'pq20a0.12' if LITE else 'pq28a%.4f'%(.014*GRAIN));b.face([s.P(*q,d) for q in t['vertices']],c,s.N,t['triangles']);return
        R=[ext]+trous;p=np.concatenate([np.array(r,float) for r in R]);T=ec.triangulate_float64(p,np.cumsum([len(r) for r in R]).astype(np.uint32)).reshape(-1,3)
        b.face([s.P(*q,d) for q in p],c,s.N,T)
    def tranche(s,b,poly,d0,d1,c,sens=-1,lisse=False):   # bord d'une ouverture (sens -1) ou d'un relief (+1)
        m=np.mean(poly,0)
        for i in range(len(poly)):
            p,q=poly[i],poly[(i+1)%len(poly)];n=np.array([q[1]-p[1],p[0]-q[0]]);l=np.hypot(*n)
            if l<1e-6:continue
            n=n/l
            if n@(np.mean([p,q],0)-m)<0:n=-n
            c2=np.array(c);b.face([s.P(*p,d0),s.P(*q,d0),s.P(*q,d1),s.P(*p,d1)],[c2,c2,c2*.8 if sens<0 else c2,c2*.8 if sens<0 else c2],(s.U*n[0]+np.array([0,n[1],0]))*sens)
    def cadre(s,b,poly,l,d0,d1,c,bas=True):  # encadrement en relief
        m=np.mean(poly,0);n=len(poly);ex=[]
        for i in range(n):
            a,p,q=(np.array(poly[k%n]) for k in(i-1,i,i+1));e1=p-a;e2=q-p;f=lambda e:np.array([e[1],-e[0]])/(np.hypot(*e)+1e-9)
            t=f(e1)+f(e2) if np.hypot(*e1)>1e-6 and np.hypot(*e2)>1e-6 else (f(e2) if np.hypot(*e1)<=1e-6 else f(e1));t/=np.hypot(*t)+1e-9;co=max(.6,t@(f(e2) if np.hypot(*e2)>1e-6 else f(e1)));ex.append(p+t*l/co)
        for i in range(n):
            j=(i+1)%n
            if not bas and i==0:continue
            p,q,r,t=poly[i],poly[j],ex[j],ex[i]
            if np.hypot(*(np.array(p)-q))<1e-6:continue
            b.face([s.P(*p,d1),s.P(*q,d1),s.P(*r,d1),s.P(*t,d1)],c,s.N)
        s.tranche(b,[tuple(q) for q in ex],d0,d1,c,1);s.tranche(b,poly,d1,d0,c,-1)
    def fenetre(s,u,w,v,h,appui=True,relief=True,porte=False):
        a=arche(u,w,v,h);s.t.append(a);E=.24;s.tranche(B['murs'],a,0,-E,CREME*.93)
        gl=[hx(0x2c6c78)*(1-t)+hx(0x8fd0cd)*t for t in [np.clip((q[1]-v)/h+.25*(q[0]-u)/w,0,1) for q in a]]
        import triangle
        t=triangle.triangulate(dict(vertices=np.array([q for i_,q in enumerate(a) if np.hypot(q[0]-a[i_-1][0],q[1]-a[i_-1][1])>1e-6])),'q20a0.02' if LITE else 'q25a0.0025');k=t['vertices'];uu=(k[:,0]-u)/w*2;vv_=(k[:,1]-v)/h
        gl=np.outer(1-np.clip(vv_,0,1),hx(VITRE[0]))+np.outer(np.clip(vv_,0,1),hx(VITRE[1]))
        rid=np.abs(uu)>.52+.2*np.clip(vv_-.25,0,1)*(vv_>.25)-.10*(vv_<.25);pl=(.84+.16*np.sin(uu*42))[:,None]
        if not porte:gl=np.where(rid[:,None],hx(0xffeccd)*pl,gl)
        if LITE:B['verre'].face([s.P(*q,-E) for q in k],gl,s.N,t['triangles'])
        else:
            q=[x for i_,x in enumerate(a) if np.hypot(x[0]-a[i_-1][0],x[1]-a[i_-1][1])>1e-6];q=[((a[0][0]+a[1][0])/2,v+h*.45)]+q+[q[0]];B['verre'].face([s.P(*x,-E) for x in q],[w/2,h/4,1. if porte else 0.],s.N,[[0,i,i+1] for i in range(1,len(q)-1)],u=[(x[0]-u,x[1]-v) for x in q])
        i=[(u+(x-u)*(1-.12/w*1.0),v+.05+(y-v-.05)*(1-.06/h)) for x,y in a];s.cadre(B['bois'],i,.075,-E,-E+.07,BRIQUE if not porte else BOIS)
        boite(B['bois'],BRIQUE if not porte else BOIS,s.P(u,v+h/2,-E+.035),s.U*.03,(0,h/2-.03,0),s.N*.035,.01)
        for k in((.36,.66) if not porte else(.72,)):boite(B['bois'],BRIQUE if not porte else BOIS,s.P(u,v+h*k,-E+.03),s.U*(w/2-.05),(0,.022,0),s.N*.026,.008)
        if porte:
            for q in(-1,1):
                hh=h*.5;boite(B['bois'],hx(0xbd7644),s.P(u+q*w*.235,v+hh/2+.02,-E+.05),s.U*(w*.215),(0,hh/2,0),s.N*.045,.02)
                for k in(.27,.73):boite(B['bois'],hx(0xd08e58),s.P(u+q*w*.235,v+hh*k+.02,-E+.1),s.U*(w*.14),(0,hh*.17,0),s.N*.02,.015)
                boite(B['pierre'],hx(0xf4c04a),s.P(u+q*.07,v+hh+.02,-E+.11),s.U*.022,(0,.05,0),s.N*.03,.01)
        if relief:s.cadre(B['pierre'],a,.15,0,.075,CLAIR,bas=False)
        if appui:boite(B['pierre'],OCRE,s.P(u,v-.07,.09),s.U*(w/2+.2),(0,.075,0),s.N*.16)
    def oculus(s,u,v,r):
        a=rond(u,v,r);s.t.append(a);s.tranche(B['murs'],a,0,-.2,CREME*.85);s.plaque(B['verre'],a,[],hx(0x4d2c1c),-.2);s.cadre(B['pierre'],a,.09,0,.06,OCRE)
    def fin(s,ext,b='murs',c=CREME):s.plaque(B[b],ext,s.t,c)
T=B['toit'];BLEU=[hx(q) for q in(0x4d8fdc,0x5a9ae4,0x4585d2,0x6aa8ea,0x5f9fe6,0x7db6ef)]
def pan(o,L,D,nl,nd,ep=.055):    # o coin haut, L le long du faîte, D vers le bas
    o,L,D=(np.array(q,float) for q in(o,L,D));N=np.cross(L,D);N/=np.linalg.norm(N);N=N if N[1]>0 else -N
    boite(T,hx(0x2a5fb0),o+L/2+D/2-N*.05,L/2,N*.05,D/2,.02);u=L/nl;w=D/nd;ul=u/np.linalg.norm(u)
    for j in range(nd):
        for i in range(nl):
            c=BLEU[rng.integers(6)]*rng.uniform(.84,1.12);a=o+u*(i+rng.normal(0,.035))+w*(j+rng.normal(0,.035))+N*rng.uniform(0,.02);u_=u;q=[];nn=[];tw=rng.normal(0,.04)
            for v,k in((.0,.35),(.93,1.),(1.1,1.0)):
                for t in range(5):
                    s=t/4;z=np.sin(np.pi*s);q.append(a+u*(.03+.94*s+tw*v)+w*v+N*(ep*(.25+.95*z)*k+.028*v));m=N-ul*np.cos(np.pi*s)*.75;nn.append(m/np.linalg.norm(m))
            for t in range(5):q[10+t]=q[5+t]-N*(ep*1.05)-w*.02;nn[10+t]=(D/np.linalg.norm(D))
            q+=[x.copy() for x in q[5:10]];nn+=[D/np.linalg.norm(D)]*5
            if LITE:
                I3=[5,7,9];T.face([q[t]-w*(v/1.0) if 0 else q[t]-(w*.93 if t<5 else 0) for t in(5,7,9)]+[q[t] for t in(10+0,12,14)] if 0 else [q[0],q[2],q[4],q[5],q[7],q[9]],[c*.82]*3+[c*1.08]*3,[nn[0],nn[2],nn[4],nn[5],nn[7],nn[9]],(lambda F_:F_ if np.cross(q[2]-q[0],q[7]-q[0])@N>0 else [f[::-1] for f in F_])([[0,1,4],[0,4,3],[1,2,5],[1,5,4]]));continue
            col=[c*.82]*5+[c*1.12]*5+[c*.6]*5+[c*.85]*5
            fs=[]
            for t in range(4):fs+=[[t,t+1,6+t],[t,6+t,5+t]]
            T.face(q,col,nn,fs) if np.cross(q[1]-q[0],q[6]-q[0])@N>0 else T.face(q,col,nn,[f[::-1] for f in fs])
            bs=[]
            for t in range(4):bs+=[[15+t,16+t,11+t],[15+t,11+t,10+t]]
            T.face(q,col,nn,bs)
FER=hx(0x3a3f4a);B['lueur']=Bloc();P=B['pierre']
def lanterne(o,n):
    o=np.array(o,float);n=np.array(n,float);t=np.cross([0,1,0],n);boite(B['bois'],FER,o,t*.05,(0,.16,0),n*.03,.01);boite(B['bois'],FER,o+n*.17+[0,.1,0],n*.17,(0,.02,0),t*.02,.005)
    c=o+n*.32;boite(B['lueur'],hx(0xffd98a),c-[0,.1,0],t*.075,(0,.12,0),n*.075,.01)
    for a in(-1,1):
        for d in(-1,1):boite(B['bois'],FER,c-[0,.1,0]+t*.085*a+n*.085*d,t*.012,(0,.14,0),n*.012,.003)
    boite(B['bois'],FER,c+[0,.05,0],t*.12,(0,.025,0),n*.12,.012);boite(B['bois'],FER,c+[0,.1,0],t*.06,(0,.03,0),n*.06,.012);boite(B['bois'],FER,c-[0,.25,0],t*.1,(0,.015,0),n*.1,.008)
def tour(b,c,prof,col,k=14):
    if LITE:k=7;prof=prof[::3]+prof[-1:]
    c=np.array(c,float);an=np.linspace(0,2*np.pi,k,endpoint=False)
    for (r0,y0),(r1,y1) in zip(prof[:-1],prof[1:]):
        for i in range(k):
            p,q=an[i],an[(i+1)%k];nr,ny=(y1-y0),-(r1-r0);l=np.hypot(nr,ny)+1e-9
            f=lambda a,r,y:c+[r*np.cos(a),y,r*np.sin(a)];g=lambda a:np.array([nr*np.cos(a),ny,nr*np.sin(a)])/l
            b.face([f(p,r0,y0),f(q,r0,y0),f(q,r1,y1),f(p,r1,y1)],col,[g(p),g(q),g(q),g(p)],[[0,1,2],[0,2,3]])
TERRE=hx(0xc9744a);pots=[]
def pot(x,z,s,quoi):
    tour(B['pierre'],(x,0,z),[(.17*s,0),(.25*s,.18*s),(.28*s,.36*s),(.25*s,.42*s),(.31*s,.43*s),(.31*s,.5*s),(.26*s,.5*s),(.22*s,.44*s),(0,.44*s)],TERRE*rng.uniform(.9,1.05));pots.append((x,z,s,quoi))
def fleur():
    """Cinq pétales en coupe, plus clairs au bord, et un cœur jaune (repéré par une opacité nulle)."""
    b=Bloc()
    for i in range(5):
        a=i*6.283/5;d=np.array([np.cos(a),0,np.sin(a)]);t=np.array([-d[2],0,d[0]]);y=np.array([0,1,0]);R=.098
        b.face([d*.008,d*R*.68-t*R*.52+y*.030,d*R+y*.022,d*R*.68+t*R*.52+y*.034],[[.62]*3,[.92]*3,[1.]*3,[1.]*3],(0,1,0))
    R=.024;b.face([[R,.022,0],[0,.022,R],[-R,.022,0],[0,.022,-R]],[1,1,1],(0,1,0));o=list(b.out());c=o[3];c[-4:,3]=0;return(o[0],o[1],o[2],np.clip(c,0,1),o[4])
def feuille():
    """Trois feuilles pliées sur leur nervure : un côté clair, un côté sombre."""
    b=Bloc()
    for i in range(3):
        a=i*2.094;d=np.array([np.cos(a),0,np.sin(a)]);t=np.array([-d[2],0,d[0]]);y=np.array([0,1,0]);R=.135
        for q,c in((-1,1.),(1,.72)):b.face([d*.01,d*R*.45+t*R*.36*q+y*.03,d*R-y*.012],[[.6*c]*3,[c]*3,[.95*c]*3],(0,1,0))
    return b.out()
import trimesh
from trimesh.ray.ray_pyembree import RayMeshIntersector
def finesse(v,n,u,c,f,L):
    for _ in range(9):
        E=np.stack([np.linalg.norm(v[f[:,i]]-v[f[:,(i+1)%3]],axis=1) for i in range(3)],1);k=E.argmax(1);g=E.max(1)>L
        if not g.any():break
        r=np.arange(len(f));a=f[r,k];b=f[r,(k+1)%3];d=f[r,(k+2)%3];e=np.sort(np.stack([a[g],b[g]],1),1);U,inv=np.unique(e,axis=0,return_inverse=True);inv=inv.ravel();m=len(v)+inv
        md=lambda q:np.concatenate([q,(q[U[:,0]]+q[U[:,1]])/2]);v,n,u,c=map(md,(v,n,u,c));f=np.concatenate([f[~g],np.stack([a[g],m,d[g]],1),np.stack([m,b[g],d[g]],1)])
    return v,n/np.maximum(1e-9,np.linalg.norm(n,axis=1,keepdims=True)),u,c,f
def ao(p,n,K=56,R=2.6,dec=.015):
    out=np.zeros(len(p));t=np.cross(n,np.where(np.abs(n[:,1:2])>.9,[[1.,0,0]],[[0,1.,0]]));t/=np.linalg.norm(t,axis=1,keepdims=True);b=np.cross(n,t)
    for i in range(K):
        r=np.sqrt((i+.5)/K);a=i*2.39996+rng.random(len(p))*.9;d=t*(r*np.cos(a))[:,None]+b*(r*np.sin(a))[:,None]+n*np.sqrt(1-r*r)
        h,ir,_=RT.intersects_location(p+n*dec,d,multiple_hits=False);w=np.ones(len(p));w[ir]=np.clip(np.linalg.norm(h-p[ir],axis=1)/R,0,1)**.7;out+=w
    return out/K
I={'petale':[],'feuille':[]}
def pose(k,p,n,s,c):
    n=n/np.linalg.norm(n);y=n+rng.normal(0,.38,3);y/=np.linalg.norm(y);x=np.cross(y,rng.normal(size=3));x/=np.linalg.norm(x);z=np.cross(x,y);m=np.stack([x,y,z],1)*s
    I[k].append(np.r_[m[0],p[0],m[1],p[1],m[2],p[2],c,1,n,rng.random()])
def touffe(c,R,n,cols,vert=.4):
    c=np.array(c,float);R=np.array(R,float);n=int(n*(1.4 if vert<.9 else 1.15))
    for _ in range(n):
        q=rng.normal(size=3);q/=np.linalg.norm(q);r=rng.uniform(.82,1.04);r=rng.uniform(.55,1.08);b=(.50+.5*(r-.55)/.5)*(.82+.3*max(0,q[1]))
        if rng.random()<vert:pose('feuille',c+q*R*r*.95,q/R,rng.uniform(.8,1.3),hx([0x4f8f2c,0x6fae35,0x3c7a2a][rng.integers(3)])*b)
        else:pose('petale',c+q*R*r,q/R,rng.uniform(.75,1.2),hx(cols[rng.integers(len(cols))])*b)
ROSE=[0xf874b8,0xff93cb,0xf05fa8,0xffb0da,0xfb84c2];ROUGE=[0xff4f34,0xff7048,0xf53a28,0xff5c40]
def plantes():
    for x,z,sz,q in pots:
        y=.5*sz
        if q=='boule':touffe((x,y+.42*sz,z),(.36*sz,.42*sz,.36*sz),int(420*sz),[0x4f8f2c],1.)
        else:touffe((x,y+.16*sz,z),(.34*sz,.24*sz,.34*sz),int(190*sz),ROUGE if q=='rouge' else ROSE,.4)
def rocher(x,y,z,r,c=0xa8927a,plat=.7):
    """Rocher anguleux, posé dans l'eau."""
    k=9 if LITE else 13;b=B['pierre'];d=rng.uniform(0,6);f=[]
    for j in range(5):
        a=-.9+j*.62;f.append([np.array([x,y,z])+r*rng.uniform(.80,1.14)*np.array([np.cos(a)*np.cos(d+i*6.283/k),np.sin(a)*plat,np.cos(a)*np.sin(d+i*6.283/k)]) for i in range(k)])
    h=np.array([x,y+r*plat*rng.uniform(.9,1.05),z]);t=hx(c)*rng.uniform(.82,1.1)
    for j in range(4):
        for i in range(k):
            q=[f[j][i],f[j][(i+1)%k],f[j+1][(i+1)%k],f[j+1][i]];n=np.mean(q,0)-[x,y,z];co=t*(.62+.12*j)*rng.uniform(.93,1.06)
            for tri in((0,1,2),(0,2,3)):
                m=np.cross(q[tri[1]]-q[tri[0]],q[tri[2]]-q[tri[0]]);m/=np.linalg.norm(m)+1e-9;b.face([q[a] for a in tri],co,m if m@n>0 else -m)
    for i in range(k):
        q=[f[4][i],f[4][(i+1)%k],h];m=np.cross(q[1]-q[0],q[2]-q[0]);m/=np.linalg.norm(m)+1e-9;b.face(q,t*1.06,m if m[1]>0 else -m)
def tonneau(x,z,s=1.):
    tour(B['bois'],(x,0,z),[(.24*s,0),(.31*s,.22*s),(.33*s,.4*s),(.31*s,.58*s),(.25*s,.8*s),(.22*s,.8*s),(.22*s,.76*s),(0,.76*s)],hx(0xb87443)*rng.uniform(.9,1.08),14)
    for y,r in((.16,.300),(.62,.312)):tour(B['bois'],(x,y*s,z),[(r*s,0),((r+.012)*s,.01),((r+.012)*s,.06*s),(r*s,.07*s)],FER,14)
def caisse(x,z,s,a=0.,y=0.):
    U=np.array([np.cos(a),0,np.sin(a)]);W=np.array([-U[2],0,U[0]]);o=np.array([x,y+s,z])
    boite(B['bois'],hx(0xb98350)*rng.uniform(.9,1.06),o,U*s*.94,(0,s*.94,0),W*s*.94,.01)
    for h in(-1,1):
        for q in(U,W):
            t=W if q is U else U
            for g in(-1,1):boite(B['bois'],hx(0x96602f),o+q*s*.96*g+np.array([0,h*s*.86,0]),t*s,(0,s*.13,0),q*s*.05,.01)
def bouee(c,n,R=.34,r=.085):
    """Bouée de sauvetage rouge et blanche, plaquée sur un mur de normale n."""
    c=np.array(c,float);n=np.array(n,float);u=np.cross([0,1,0],n);v=np.array([0,1.,0]);K=16 if LITE else 28;J=5 if LITE else 9
    for i in range(K):
        a,b=[6.2832*(i+q)/K for q in(0,1)];co=hx(0xe2523c) if (i*8//K)%2 else hx(0xfff1df)
        for j in range(J):
            q=[];m=[]
            for x,y in((a,j),(b,j),(b,j+1),(a,j+1)):
                d=u*np.cos(x)+v*np.sin(x);e=d*np.cos(6.2832*y/J)+n*np.sin(6.2832*y/J);q.append(c+d*R+e*r);m.append(e)
            B['bois'].face(q,co,m,[[0,1,2],[0,2,3]])
def versant(A,B_,C,D_,nd,larg=.36,ep=.055,dessous=0x9a5f38):
    """Pan de toit à quatre coins : A-B_ en haut (peuvent se toucher), D_-C en bas. Les tuiles se resserrent vers le haut."""
    A,B_,C,D_=(np.array(q,float) for q in(A,B_,C,D_));N=np.cross(C-D_,A-D_);N/=np.linalg.norm(N);N=N if N[1]>0 else -N;b=T
    q=[A,C,D_] if np.linalg.norm(A-B_)<1e-6 else [A,B_,C,D_]
    b.face(q,hx(0x2a5fb0),N);B['bois'].face([x-N*.1 for x in q],hx(dessous),-N)
    bord=lambda s,v:(A+(B_-A)*s)*(1-v)+(D_+(C-D_)*s)*v
    for j in range(nd):
        v0,v1=j/nd,(j+1.1)/nd;m=np.linalg.norm(bord(1,(v0+v1)/2)-bord(0,(v0+v1)/2));n=max(1,round(m/larg))
        for i in range(n):
            c=BLEU[rng.integers(6)]*rng.uniform(.84,1.12);d=rng.uniform(0,.02);tw=rng.normal(0,.03);ts=(0,.5,1) if LITE else (0,.25,.5,.75,1);q=[];nn=[];k=len(ts)
            for v,h in((v0,.35),(v1,1.)):
                e=bord(1,v)-bord(0,v);L_=np.linalg.norm(e)/n;ul=(C-D_)/np.linalg.norm(C-D_)
                for t in ts:q.append(bord((i+.03+.94*t+tw*(v-v0)*nd)/n,v)+N*(min(ep,L_*.3)*(.25+.95*np.sin(np.pi*t))*h+.028*h+d));w=N-ul*np.cos(np.pi*t)*.75;nn.append(w/np.linalg.norm(w))
            f=[]
            for t in range(k-1):f+=[[t,t+1,k+1+t],[t,k+1+t,k+t]]
            if np.cross(q[1]-q[0],q[k+1]-q[0])@N<0:f=[x[::-1] for x in f]
            if np.linalg.norm(bord(1,v0)-bord(0,v0))<1e-6:f=[x for x in f if len({0 if y<k else y for y in x})==3]
            b.face(q,[c*.82]*k+[c*1.12]*k,nn,f)
            if not LITE:
                r=[q[k+t].copy() for t in range(k)]+[q[k+t]-N*ep*1.1 for t in range(k)];g=(C+D_-A-B_);g/=np.linalg.norm(g);f=[]
                for t in range(k-1):f+=[[t,t+1,k+1+t],[t,k+1+t,k+t]]
                b.face(r,[c*.9]*k+[c*.6]*k,np.tile(g,(2*k,1)),f)
def arete(a,b,n,c=0x8cc2f4,l=.1):
    """Tuiles faîtières claires, de a vers b."""
    a,b=(np.array(q,float) for q in(a,b));d=(b-a)/n;w=np.cross(d,[0,1,0]);w/=np.linalg.norm(w);u=np.cross(w,d);u/=np.linalg.norm(u);u=u if u[1]>0 else -u
    for i in range(n):boite(T,hx(c)*rng.uniform(.9,1.05),a+d*(i+.5)+u*(.03+.012*(i%2)),d*.54,u*.05,w*l,.035)
def finir(nom,solides,boite_,decale=0.,**autres):
    """Ombres douces, version de loin, ombre au sol, puis écriture des fichiers.
    solides : [x, z, largeur, profondeur, hauteur] ; boite_ : [x, y, z, largeur, hauteur, profondeur] ; decale : déplace les briques visibles."""
    global RT,vv,ff
    import cv2
    for b in B.values():
        if not b.v:b.face([[0,-1.5,0],[.01,-1.5,0],[0,-1.5,.01]],[0,0,0,])     # matière inutilisée : un point caché
    plantes();M={k:b.out() for k,b in B.items()}
    for k,L in(('murs',.4),('pierre',.6),('verre',9),('toit',9),('bois',.6)):M[k]=finesse(*M[k],L*(3 if LITE else 1)*(GRAIN if k in('murs','pierre','bois') else 1))
    vv=[];ff=[];o=0
    for k in('murs','pierre','bois','toit','verre'):vv.append(M[k][0]);ff.append(M[k][4]+o);o+=len(M[k][0])
    s_=60 if autres.get('sol',True) else .01;sol=(np.array([[-s_,0,-s_],[s_,0,-s_],[s_,0,s_],[-s_,0,s_]]),np.array([[0,1,2],[0,2,3]])+o)
    RT=RayMeshIntersector(trimesh.Trimesh(np.concatenate(vv+[sol[0]]),np.concatenate(ff+[sol[1]]),process=False));globals()['RT']=RT
    for k in('murs','pierre','bois','toit','verre'):v,n,u,c,f=M[k];c=c.copy();c[:,3]=ao(v,n,dec=.1 if k=='murs' else .015);M[k]=(v,n,u,c,f);print(k,len(f))
    if not LITE:
        x,y,l,p=boite_[0]-1,boite_[2]-1,boite_[3]+2,boite_[5]+2;a,b=np.meshgrid(np.linspace(x,x+l,160),np.linspace(y,y+p,160));q=np.stack([a.ravel(),0*a.ravel()+.002,b.ravel()],1);g=ao(q,np.tile([0.,1,0],(len(q),1)),48,2.2).reshape(160,160)
        t=np.linspace(0,1,160);e=np.clip(np.minimum(t,1-t)*8,0,1);g=1-(1-g)*np.minimum.outer(e,e);cv2.imwrite(PROJET+'assets/ombre_'+nom+'.png',cv2.GaussianBlur((g*255).clip(0,255).astype(np.uint8),(0,0),.8))
        json.dump(dict(solides=solides,boite=boite_,decale=decale,**autres),open(ICI+'pieces/'+nom+'.json','w'))
    for k in('murs','pierre','bois','toit','verre','lueur'):
        v,n,u,c,f=M[k];x,y,z=v.T;w=np.clip(y/1.5,0,1);v=v+np.stack([w*.028*np.sin(y*1.3+z*.9),w*.022*np.sin(x*1.4+z*1.1),w*.028*np.sin(y*1.1+x*1.2)],1);M[k]=(v,n,u,c,f)
    M['petale']=fleur();M['feuille']=feuille()
    if LITE:     # tout en un seul morceau : une seule consigne de dessin par maison
        V=[];Nn=[];C=[];U=[];Fa=[];o=0
        def aj(v,n,c,f,t):
            nonlocal o
            V.append(v);Nn.append(n);C.append(c);U.append(np.tile([t,0.],(len(v),1)));Fa.append(np.array(f)+o);o+=len(v)
        for t,k in enumerate(('murs','pierre','bois','verre','toit','lueur')):v,n,u,c,f=M[k];aj(v,n,c,f,t)
        for k,pas,gr in(('petale',1,.92),('feuille',2,1.25)):
            for q in np.array(I[k])[::pas]:
                m=np.array([q[0:3],q[4:7],q[8:11]])*gr*.105;p=q[[3,7,11]];n=m[:,1]/np.linalg.norm(m[:,1])
                v=np.array([p+m@np.array(d,float) for d in((-1,.0,-.75),(1,.0,-.75),(1,.0,.75),(-1,.0,.75))]) if k=='petale' else np.array([p+m@np.array(d,float) for d in((-1.3,0,0),(0,.0,-.75),(1.3,0,0),(0,0,.75))])
                aj(v,np.tile(n,(4,1)),np.tile(np.r_[q[12:15],1],(4,1)),[[0,1,2],[0,2,3]],6)
        glb(nom+'_loin.glb',{'loin':tuple(np.concatenate(x) for x in(V,Nn,U,C,Fa))})
    else:
        glb(nom+'.glb',M)
        for k,v in I.items():np.array(v,'<f4').tofile(ICI+'pieces/i_'+nom+'_'+k+'.bin');print(k,len(v))
