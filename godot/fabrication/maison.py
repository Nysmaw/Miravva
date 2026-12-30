import numpy as np,json,struct,re,mapbox_earcut as ec
# Fabrique la maison de Port-Écume. Lancer ./maison.sh, qui fait les deux versions (de près et de loin).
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
LITE='loin' in sys.argv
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
        if sorted(np.linalg.norm(a) for a in A)[1]<.03:return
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
            t=triangle.triangulate(dd,'pq20a0.12' if LITE else 'pq28a0.014');b.face([s.P(*q,d) for q in t['vertices']],c,s.N,t['triangles']);return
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
        gl=np.outer(1-np.clip(vv_,0,1),hx(0x3f8c98))+np.outer(np.clip(vv_,0,1),hx(0xa6dcd6))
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
# ---------- corps de la maison : 4,6 x 5,8 m, pignon vers +z
X,Z,H,F=2.3,2.9,5.7,7.35
av=Mur((0,0,Z),(1,0,0),(0,0,1))
av.fenetre(-.95,1.15,3.42,1.85,False);av.fenetre(.95,1.15,3.42,1.85,False);av.fenetre(-.98,1.3,.95,1.52);av.fenetre(.98,1.3,.02,2.45,False,porte=True);av.oculus(0,6.2,.26)
av.fin([(-X,0),(X,0),(X,H),(0,F),(-X,H)])
g=Mur((-X,0,0),(0,0,1),(-1,0,0))
for z in(-1.85,0,1.85):g.fenetre(z,.85,3.65,1.5)
for z in(-1.85,0,1.85):g.fenetre(z,1.05,.02 if z==0 else .9,2.2 if z==0 else 1.32,z!=0,porte=z==0)
g.fin([(-Z,0),(Z,0),(Z,H),(-Z,H)])
d=Mur((X,0,0),(0,0,-1),(1,0,0))
for z in(-1.5,1.5):d.fenetre(z,.9,3.95,1.35)
d.fenetre(1.9,.9,1.0,1.4);d.fin([(-Z,0),(Z,0),(Z,H),(-Z,H)])
r=Mur((0,0,-Z),(-1,0,0),(0,0,-1))
for x in(-1.1,1.1):r.fenetre(x,.9,3.65,1.5)
r.fenetre(0,1.2,.02,2.3,False,porte=True);r.oculus(0,6.2,.22);r.fin([(-X,0),(X,0),(X,H),(0,F),(-X,H)])
P=B['pierre']
for x in(-1,1):       # socle et chaînes d'angle
    for z in(-1,1):
        y=.0
        for k in range(12):
            l=.30 if k%2 else .21;m=.21 if k%2 else .30;h=.232;boite(P,CLAIR*rng.uniform(.95,1.02),(x*(X-l+.05),y+h,z*(Z-m+.05)),(l,0,0),(0,h-.012,0),(0,0,m),.035);y+=2*h
for (x0,x1,z0,z1) in [(-X,X,-Z,-Z),(X,X,-Z,.1),(-X,-X,-Z,Z)]:
    pass
boite(P,CLAIR,(0,H-.02,Z+.02),(X+.1,0,0),(0,.07,0),(0,0,.07));boite(P,CLAIR,(0,H-.02,-Z-.02),(X+.1,0,0),(0,.07,0),(0,0,.07))
boite(P,CLAIR,(-X-.03,H-.09,0),(.09,0,0),(0,.11,0),(0,0,Z+.1));boite(P,CLAIR,(X+.03,H-.09,0),(.09,0,0),(0,.11,0),(0,0,Z+.1))
boite(P,CLAIR,(0,.16,Z+.1),(.25,0,0),(0,.16,0),(0,0,.15),.03);boite(P,CLAIR,(0,1.0,Z+.07),(.18,0,0),(0,.72,0),(0,0,.1),.03);boite(P,CLAIR,(0,1.78,Z+.1),(.25,0,0),(0,.08,0),(0,0,.15),.03)
# ---------- toits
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
O=.5;p=(F-H)/X;zt=Z+.42
for s in(-1,1):
    pan((0,F+.14,-zt),(0,0,2*zt),(s*(X+O),-(X+O)*p,0),17,9)
    N_=np.array([p*s,1,0]);N_/=np.linalg.norm(N_)
    a0=np.array([0,F+.1,0]);b0=np.array([s*(X+O),F+.1-(X+O)*p,0])
    for z in(-zt,zt):
        q=np.sign(z);boite(B['bois'],hx(0xa86a3e),(a0+b0)/2+[0,-.02,z+q*.03],(b0-a0)/2,N_*.1,(0,0,.03),.015)
        for k in range(9):
            c=a0+(b0-a0)*(k+.5)/9.;boite(T,BLEU[rng.integers(6)]*rng.uniform(.88,1.1),c+N_*.125+[0,0,z+q*.0],(b0-a0)/9*.55,N_*.035,(0,0,.1),.03)
    for k in range(13):     # bouts de chevrons sous l'avant-toit
        z=-zt+.2+k*(2*zt-.4)/12;d=(b0-a0)/np.linalg.norm(b0-a0);boite(B['bois'],hx(0x9a5f38),b0-d*.3-N_*.13+[0,0,z],d*.27,N_*.055,(0,0,.05),.012)
    boite(B['bois'],hx(0xa86a3e),b0+[s*.02,-.0,0],(.03,0,0),(0,.075,0),(0,0,zt),.012)
for i in range(15):
    z=-zt+(i+.5)*2*zt/15;boite(T,BLEU[rng.integers(6)]*rng.uniform(.88,1.05),(0,F+.25+.015*(i%2),z),(.12,0,0),(0,.05,0),(0,0,zt/15+.02),.06)
# ---------- annexe à droite
xa,za0,za1,ha=2.05,.35,2.55,2.75
q=Mur((X+xa/2,0,za1),(1,0,0),(0,0,1));q.fenetre(-.05,.95,.95,1.02);q.fin([(-xa/2,0),(xa/2,0),(xa/2,ha),(-xa/2,ha+.95)])
q=Mur((X+xa,0,(za0+za1)/2),(0,0,-1),(1,0,0));q.fenetre(0,.62,1.0,1.1);l=(za1-za0)/2;q.fin([(-l,0),(l,0),(l,ha),(-l,ha)])
q=Mur((X+xa/2,0,za0),(-1,0,0),(0,0,-1));q.fin([(-xa/2,0),(xa/2,0),(xa/2,ha+.95),(-xa/2,ha)])
pan((X+.02,ha+1.09,za0-.25),(0,0,za1-za0+.5),(xa+.33,-(xa+.33)*.95/xa,0),7,6)
for z in(za0-.25,za1+.25):
    a=np.array([X+.02,ha+1.05,z]);b=np.array([X+xa+.35,ha+1.05-(xa+.33)*.95/xa,z]);n=np.array([.46,1,0]);n/=np.linalg.norm(n);q=np.sign(z-1.4);boite(B['bois'],hx(0xa86a3e),(a+b)/2+[0,-.02,q*.03],(b-a)/2,n*.09,(0,0,.03),.015)
    for k in range(6):boite(T,BLEU[rng.integers(6)]*rng.uniform(.88,1.1),a+(b-a)*(k+.5)/6+n*.115,(b-a)/6*.55,n*.032,(0,0,.09),.03)
for z in(za1-.12,):
    y=0
    for k in range(6):l=.2 if k%2 else .14;boite(P,CLAIR*rng.uniform(.95,1.02),(X+xa-l+.05,y+.225,z),(l,0,0),(0,.213,0),(0,0,.17),.03);y+=.45
# ---------- balcon
boite(P,CLAIR,(0,2.98,Z+.42),(2.05,0,0),(0,.1,0),(0,0,.46),.04);boite(P,CREME,(0,3.2,Z+.82),(2.0,0,0),(0,.16,0),(0,0,.07),.03)
for s in(-1,1):boite(P,CREME,(s*1.96,3.2,Z+.44),(.07,0,0),(0,.16,0),(0,0,.42),.03)
for x in(-1.85,0,1.85):boite(P,CLAIR,(x,2.77,Z+.22),(.11,0,0),(0,.14,0),(0,0,.24),.05)
# ---------- galerie à colonnes, à gauche
xg=-X-1.15;m=Mur((xg-.17,0,0),(0,0,1),(-1,0,0));S=[-1.87,0,1.87]
def pol(w,h0,h1):   # façade découpée en trois arches
    p=[(-2.98,h1),(-2.98,h0)]
    for u in S:p+=[(u-w/2,h0)]+[(u+w/2*np.cos(t),h0+w/2*.82*np.sin(t)) for t in np.linspace(np.pi,0,14)][1:]
    return p+[(2.98,h0),(2.98,h1)]
A=pol(1.42,1.95,2.85)
for dd,sg in((0,1),(-.34,-1)):
    M2=Mur(m.o+m.N*dd,(0,0,1),(-sg,0,0));M2.plaque(B['murs'],A,[],CREME)
for i in range(1,len(A)-2):
    a,b=A[i],A[i+1];n=np.array([b[1]-a[1],-(b[0]-a[0])]);n=n/(np.hypot(*n)+1e-9);n=n if n[1]<0 else -n
    B['murs'].face([m.P(*a,0),m.P(*b,0),m.P(*b,-.34),m.P(*a,-.34)],CREME*.86,m.U*n[0]+np.array([0,n[1],0]))
for z in(-2.98,2.98):
    s=np.sign(z);B['murs'].face([(xg-.17,1.95,z),(xg+.17,1.95,z),(xg+.17,2.85,z),(xg-.17,2.85,z)],CREME,(0,0,s));boite(B['murs'],CREME,((xg-X)/2-.0,2.62,z-s*.17),(.6,0,0),(0,.23,0),(0,0,.16),.02)
boite(P,CLAIR,((xg-X)/2-.12,2.93,0),(.82,0,0),(0,.09,0),(0,0,3.12),.04)
for z in(-2.8,-.935,.935,2.8):
    boite(P,CLAIR,(xg,.16,z),(.27,0,0),(0,.16,0),(0,0,.27),.05);boite(P,CLAIR,(xg,1.86,z),(.25,0,0),(0,.1,0),(0,0,.25),.04)
    k=12;c=np.array([xg,0,z]);w=[]
    for yy,rr in((.32,.175),(1.0,.185),(1.76,.155)):w.append([c+[rr*np.cos(t),yy,rr*np.sin(t)] for t in np.linspace(0,2*np.pi,k,endpoint=False)])
    for e in range(2):
        for i in range(k):
            j=(i+1)%k;t=[2*np.pi*i/k,2*np.pi*(i+1)/k];n=[[np.cos(q),0,np.sin(q)] for q in(t[0],t[1],t[1],t[0])];f=[w[e][i],w[e][j],w[e+1][j],w[e+1][i]];P.face(f,CLAIR,n)
boite(P,CLAIR*.95,((xg-X)/2-.05,.03,0),(.95,0,0),(0,.05,0),(0,0,3.2),.03);boite(P,CLAIR*.95,(0,.03,Z+.35),(X+.1,0,0),(0,.05,0),(0,0,.4),.03)
boite(P,CLAIR,(.98,.1,Z+.42),(.8,0,0),(0,.07,0),(0,0,.36),.04)
# cheminée
boite(B['murs'],CREME,(1.15,7.05,-1.5),(.28,0,0),(0,.75,0),(0,0,.28),.03);boite(P,CLAIR,(1.15,7.82,-1.5),(.37,0,0),(0,.08,0),(0,0,.37),.04)

# ---------- lanterne, volets, pots
FER=hx(0x3a3f4a);B['lueur']=Bloc()
def lanterne(o,n):
    o=np.array(o,float);n=np.array(n,float);t=np.cross([0,1,0],n);boite(B['bois'],FER,o,t*.05,(0,.16,0),n*.03,.01);boite(B['bois'],FER,o+n*.17+[0,.1,0],n*.17,(0,.02,0),t*.02,.005)
    c=o+n*.32;boite(B['lueur'],hx(0xffd98a),c-[0,.1,0],t*.075,(0,.12,0),n*.075,.01)
    for a in(-1,1):
        for d in(-1,1):boite(B['bois'],FER,c-[0,.1,0]+t*.085*a+n*.085*d,t*.012,(0,.14,0),n*.012,.003)
    boite(B['bois'],FER,c+[0,.05,0],t*.12,(0,.025,0),n*.12,.012);boite(B['bois'],FER,c+[0,.1,0],t*.06,(0,.03,0),n*.06,.012);boite(B['bois'],FER,c-[0,.25,0],t*.1,(0,.015,0),n*.1,.008)
lanterne((0,2.3,Z+.03),(0,0,1));lanterne((X+1.62,2.05,2.56),(0,0,1))
for x in(-1.1,1.1):
    for q in(-1,1):
        o=np.array([x+q*.86,3.65+.75,-Z-.07]);boite(B['bois'],hx(0x4b93a8),o,(.21,0,0),(0,.72,0),(0,0,.03),.02)
        for k in range(9):boite(B['bois'],hx(0x5ea7ba),o+[0,-.58+k*.145,-.035],(.16,0,0),(0,.045,0),(0,.02,.012),.006)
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
pot(-1.98,3.62,1.0,'rouge');pot(.0,3.66,.85,'rose');pot(1.98,3.62,1.05,'boule');pot(4.55,2.95,.9,'rouge');pot(4.1,3.3,.65,'rose');pot(-4.35,3.3,1.15,'boule')
# ---------- bord du quai : margelle, pieux rayés, barque rouge
QX0,QX1,QZ0,QZ1=-8,9.2,-7.6,9.6
def margelle(a,b):
    a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;y=0
    n=np.array([-d[2],0,d[0]])
    while y<L-.1:
        l=min(rng.uniform(.8,1.3),L-y);boite(P,CLAIR*rng.uniform(.84,.97),a+d*(y+l/2)+[0,.04+rng.uniform(-.012,.012),0],d*(l/2-.012),(0,.11,0),n*.27,.05);y+=l
BM=B;B={k:Bloc() for k in('pierre','bois')};P=B['pierre']
margelle((QX0,0,QZ1),(QX1,0,QZ1));margelle((QX1,0,QZ1),(QX1,0,QZ0));margelle((QX0,0,QZ0),(QX0,0,QZ1));margelle((QX1,0,QZ0),(QX0,0,QZ0))
for x,z in [(-5.6,10.35),(-2.2,10.35),(9.95,3.0),(9.95,6.4)]:
    for k in range(9):tour(P,(x,0,z),[(.105,-1.6+k*.36),(.105,-1.24+k*.36)],hx(0xe2523c) if k%2 else hx(0xfff1df),12)
    tour(P,(x,1.64,z),[(.105,0),(.15,.02),(.16,.1),(.11,.2),(0,.25)],hx(0xf0b23f),12)
bo=np.array([-3.9,-1.02,10.95]);N=13;co=[]
for i in range(N):
    t=i/(N-1)*2-1;w=.62*(1-abs(t)**2.6)+.02;y=.42+.52*abs(t)**2.4;co.append([(t*2.25,y,-w),(t*2.2,y*.45,-w*.86),(t*2.05,-.08+.5*abs(t)**4,0),(t*2.2,y*.45,w*.86),(t*2.25,y,w)])
co=np.array(co)+bo
for i in range(N-1):
    for j in range(4):
        B['bois'].face([co[i,j],co[i+1,j],co[i+1,j+1],co[i,j+1]],hx(0xd8452f) if j in(0,3) else hx(0xa8301f));q=np.array([co[i,j],co[i+1,j],co[i+1,j+1],co[i,j+1]]);q=bo+(q-bo)*[.97,1,.9]+[0,.05,0];B['bois'].face(q[::-1],hx(0xc98a52))
    for j in(0,4):a=co[i,j];b2=co[i+1,j];boite(B['bois'],hx(0xf2c98c),(a+b2)/2+[0,.02,0],(b2-a)/2*1.04,(0,.035,0),(0,0,.05),.015)
for x in(-1.0,0,1.0):boite(B['bois'],hx(0xf0d3a0),bo+[x,.36,0],(.16,0,0),(0,.025,0),(0,0,.52*(1-abs(x)/4)),.015)
for s in(-1,1):tour(P,bo+[s*2.27,.93,0],[(.06,0),(.1,.07),(.09,.16),(0,.2)],hx(0xf4d28c),10)
# ---------- troncs
def tronc(P_,R,c=hx(0x7d5638),k=9):
    P_=np.array(P_,float)
    for i in range(len(P_)-1):
        an=np.linspace(0,2*np.pi,k,endpoint=False)
        for j in range(k):
            p,q=an[j],an[(j+1)%k];d=lambda a:np.array([np.cos(a),0,np.sin(a)]);B['bois'].face([P_[i]+d(p)*R[i],P_[i]+d(q)*R[i],P_[i+1]+d(q)*R[i+1],P_[i+1]+d(p)*R[i+1]],c*rng.uniform(.85,1.1),[d(p),d(q),d(q),d(p)],[[0,1,2],[0,2,3]])
AR=[(-6.0,-2.4),(-6.7,-.1)];ORANGER=(6.4,-1.2);BOUG=(-4.6,-5.6)
for x,z in AR:tronc([(x,0,z),(x,.8,z)],[.16,.12])
for x,z in [ORANGER,BOUG]:tronc([(x,0,z),(x+.12,.8,z+.05),(x-.05,1.7,z-.05)],[.2,.14,.11]);tronc([(x,1.5,z),(x+.6,2.4,z+.3)],[.09,.05]);tronc([(x,1.5,z),(x-.6,2.4,z-.2)],[.09,.05])
for x,z,r in [(*AR[0],.5),(*AR[1],.5),(*ORANGER,.62),(*BOUG,.62)]:
    for k in range(10):a=k*.628;boite(P,CLAIR*rng.uniform(.82,.97),(x+r*np.cos(a),.07,z+r*np.sin(a)),(-np.sin(a)*r*.3,0,np.cos(a)*r*.3),(0,.11,0),(np.cos(a)*.09,0,np.sin(a)*.09),.03)
M={k:b.out() for k,b in BM.items()};M.update({'q'+k:b.out() for k,b in B.items()})
# ---------- fleurs : petites formes répétées, 12 flottants + couleur + (normale, hasard)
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
M['petale']=fleur();M['feuille']=feuille()

# ---------- découpage fin + ombres douces calculées par lancer de rayons
import trimesh
from trimesh.ray.ray_pyembree import RayMeshIntersector
def finesse(v,n,u,c,f,L):
    for _ in range(9):
        E=np.stack([np.linalg.norm(v[f[:,i]]-v[f[:,(i+1)%3]],axis=1) for i in range(3)],1);k=E.argmax(1);g=E.max(1)>L
        if not g.any():break
        r=np.arange(len(f));a=f[r,k];b=f[r,(k+1)%3];d=f[r,(k+2)%3];e=np.sort(np.stack([a[g],b[g]],1),1);U,inv=np.unique(e,axis=0,return_inverse=True);inv=inv.ravel();m=len(v)+inv
        md=lambda q:np.concatenate([q,(q[U[:,0]]+q[U[:,1]])/2]);v,n,u,c=map(md,(v,n,u,c));f=np.concatenate([f[~g],np.stack([a[g],m,d[g]],1),np.stack([m,b[g],d[g]],1)])
    return v,n/np.maximum(1e-9,np.linalg.norm(n,axis=1,keepdims=True)),u,c,f
for k,L in(('murs',.4),('pierre',.6),('verre',9),('toit',9),('bois',.6),('qpierre',.6),('qbois',.6)):M[k]=finesse(*M[k],L*(3 if LITE else 1))
vv=[];ff=[];o=0
for k in('murs','pierre','bois','toit','verre','qpierre','qbois'):vv.append(M[k][0]);ff.append(M[k][4]+o);o+=len(M[k][0])
s_=60;vv.append(np.array([[-s_,0,-s_],[s_,0,-s_],[s_,0,s_],[-s_,0,s_]]));ff.append(np.array([[0,1,2],[0,2,3]])+o)
RT=RayMeshIntersector(trimesh.Trimesh(np.concatenate(vv),np.concatenate(ff),process=False))
def ao(p,n,K=56,R=2.6,dec=.015):
    out=np.zeros(len(p));t=np.cross(n,np.where(np.abs(n[:,1:2])>.9,[[1.,0,0]],[[0,1.,0]]));t/=np.linalg.norm(t,axis=1,keepdims=True);b=np.cross(n,t)
    for i in range(K):
        r=np.sqrt((i+.5)/K);a=i*2.39996+rng.random(len(p))*.9;d=t*(r*np.cos(a))[:,None]+b*(r*np.sin(a))[:,None]+n*np.sqrt(1-r*r)
        h,ir,_=RT.intersects_location(p+n*dec,d,multiple_hits=False);w=np.ones(len(p));w[ir]=np.clip(np.linalg.norm(h-p[ir],axis=1)/R,0,1)**.7;out+=w
    return out/K
for k in('murs','pierre','bois','toit','verre','qpierre','qbois'):
    v,n,u,c,f=M[k];c=c.copy();c[:,3]=ao(v,n,dec=.1 if k=='murs' else .015);M[k]=(v,n,u,c,f);print(k,len(f),c[:,3].mean().round(2))
import cv2
def ombre_sol(ks,x,z,l,pr,n,nom):     # ombre au pied d'un groupe d'objets, posée sur le sol
    global RT
    a=[M[k][0] for k in ks];o=np.cumsum([0]+[len(q) for q in a]);RT=RayMeshIntersector(trimesh.Trimesh(np.concatenate(a+[vv[-1]]),np.concatenate([M[k][4]+o[i] for i,k in enumerate(ks)]+[np.array([[0,1,2],[0,2,3]])+o[-1]]),process=False))
    gx,gz=np.meshgrid(np.linspace(x,x+l,n),np.linspace(z,z+pr,n));q=np.stack([gx.ravel(),0*gx.ravel()+.002,gz.ravel()],1);g=ao(q,np.tile([0.,1,0],(len(q),1)),48,2.2).reshape(n,n)
    if nom!='sol_ombre':t=np.linspace(0,1,n);e=np.clip(np.minimum(t,1-t)*8,0,1);g=1-(1-g)*np.minimum.outer(e,e)
    cv2.imwrite(PROJET+'assets/'+nom+'.png',cv2.GaussianBlur((g*255).clip(0,255).astype(np.uint8),(0,0),.8))
if not LITE:ombre_sol(('qpierre','qbois'),QX0,QZ0,QX1-QX0,QZ1-QZ0,220,'sol_ombre');ombre_sol(('murs','pierre','bois','toit','verre'),-6,-5,12.6,10.4,180,'ombre_maison')
# légère irrégularité de l'ensemble
for k in('murs','pierre','bois','toit','verre','lueur','qpierre','qbois'):
    v,n,u,c,f=M[k];x,y,z=v.T;w=np.where((abs(x)<5.2)&(z<4),1,0)*np.clip(y/1.5,0,1);v=v+np.stack([w*.028*np.sin(y*1.3+z*.9),w*.022*np.sin(x*1.4+z*1.1),w*.028*np.sin(y*1.1+x*1.2)],1);M[k]=(v,n,u,c,f)
if not LITE:glb('maison.glb',M)
IM={'petale':[],'feuille':[]};IQ={'petale':[],'feuille':[]};I=IM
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
for _ in range(17):     # bougainvillier : il déborde de la galerie et retombe
    z=rng.uniform(-2.6,2.7);h=rng.uniform(.28,.52);touffe((xg+rng.uniform(-.25,.35),3.05+h*.55,z),(h*1.15,h*.85,h*1.2),int(270*h),ROSE,.2)
for z,y,h in [(-2.5,2.62,.32),(-1.0,2.55,.36),(-.8,2.2,.24),(.9,2.5,.38),(1.05,2.1,.27),(2.75,2.6,.36),(2.8,2.2,.26),(2.0,2.8,.3),(-1.8,2.8,.3),(0,2.82,.3)]:touffe((xg-.22,y,z),(h*.8,h,h),int(260*h),ROSE,.24)
for z,y,h in [(-.935,.55,.2),(-.935,1.0,.17),(-.935,1.5,.2)]:touffe((xg-.12,y,z),(h,h*1.4,h),int(150*h),ROSE,.72)
for x in np.linspace(-1.8,1.8,11):touffe((x,3.44+rng.uniform(-.03,.05),Z+.8),(.24,.2,.2),46,ROUGE,.25);touffe((x+.1,3.2,Z+.92),(.17,.17,.08),14,ROUGE,.6)
for z in(-1.85,0,1.85):touffe((-X-.2,3.72,z),(.14,.13,.42),26,ROUGE,.35)
touffe((X+xa+.15,1.0,1.45),(.13,.13,.36),26,ROUGE,.35)
for x in np.linspace(-1.45,-.5,5):touffe((x,1.03,Z+.17),(.17,.15,.14),24,ROUGE,.3)
for x in(2.98,3.27,3.56):touffe((x,1.03,za1+.17),(.17,.14,.13),24,ROSE,.3)

# plantes autour
for x,z,sz,q in pots:
    y=.5*sz
    if q=='boule':touffe((x,y+.42*sz,z),(.36*sz,.42*sz,.36*sz),int(420*sz),[0x4f8f2c],1.)
    else:touffe((x,y+.16*sz,z),(.34*sz,.24*sz,.34*sz),int(190*sz),ROUGE if q=='rouge' else ROSE,.4)
I=IQ
def cypres(x,z,h,r):
    for i in range(2300):
        t=rng.random()**1.25;a=rng.uniform(0,6.28);R=r*np.sin(np.pi*min(1,.16+.84*t))**.75*(1-.25*t);k=rng.uniform(.6,1.05);p=np.array([x+R*k*np.cos(a),.45+h*t,z+R*k*np.sin(a)]);n=np.array([np.cos(a),.35,np.sin(a)])
        pose('feuille',p,n,rng.uniform(.75,1.2),hx([0x2f6b2c,0x3f7f2f,0x56933a,0x285a2a][rng.integers(4)])*(.45+.62*(k-.6)/.45))
for (x,z),h in zip(AR,(6.2,5.0)):cypres(x,z,h,.78)
x,z=ORANGER
for dx,dy,dz,r in [(0,3.0,0,.95),(.7,2.6,.3,.7),(-.7,2.65,-.2,.72),(.1,2.5,.7,.62),(-.1,2.5,-.7,.62)]:touffe((x+dx,dy,z+dz),(r,r*.8,r),int(620*r),[0xff9a2e,0xffb04a],.95)
x,z=BOUG
for dx,dy,dz,r in [(0,3.0,0,.95),(.8,2.6,.3,.7),(-.7,2.65,-.2,.72),(.1,2.5,.7,.66),(-.1,2.4,-.7,.62)]:touffe((x+dx,dy,z+dz),(r,r*.75,r),int(560*r),ROSE,.22)
I=IM
for y in np.arange(.1,4.6,.22):touffe((X+.02+rng.normal(0,.05),y,-Z+.1+rng.normal(0,.12)),(.16,.2,.36*(1-y/7)),34,[0x5b9433],1.);touffe((X-.3+rng.normal(0,.1),y,-Z-.03),(.34*(1-y/6),.2,.12),26,[0x5b9433],1.)
I=IQ
for (x,z),r in [(AR[0],.45),(AR[1],.45),(ORANGER,.55),(BOUG,.55)]:touffe((x,.14,z),(r,.13,r),130,[0xfff3d0,0xffd84a],.8)
if LITE:     # tout en un seul morceau : une seule consigne de dessin par maison
    V=[];Nn=[];C=[];U=[];Fa=[];o=0
    def aj(v,n,c,f,t):
        global o
        V.append(v);Nn.append(n);C.append(c);U.append(np.tile([t,0.],(len(v),1)));Fa.append(np.array(f)+o);o+=len(v)
    for t,k in enumerate(('murs','pierre','bois','verre','toit','lueur')):v,n,u,c,f=M[k];aj(v,n,c,f,t)
    for k,pas,gr in(('petale',1,.92),('feuille',2,1.25)):
        for q in np.array(IM[k])[::pas]:
            m=np.array([q[0:3],q[4:7],q[8:11]])*gr*.105;p=q[[3,7,11]];n=m[:,1]/np.linalg.norm(m[:,1])
            v=np.array([p+m@np.array(d,float) for d in((-1,.0,-.75),(1,.0,-.75),(1,.0,.75),(-1,.0,.75))]) if k=='petale' else np.array([p+m@np.array(d,float) for d in((-1.3,0,0),(0,.0,-.75),(1.3,0,0),(0,0,.75))])
            aj(v,np.tile(n,(4,1)),np.tile(np.r_[q[12:15],1],(4,1)),[[0,1,2],[0,2,3]],6)
    glb('maison_loin.glb',{'loin':tuple(np.concatenate(x) for x in(V,Nn,U,C,Fa))})
else:
    for b_,I_ in(('',IM),('q',IQ)):
        for k,v in I_.items():np.array(v,'<f4').tofile(ICI+'pieces/i_'+('decor_' if b_ else 'maison_')+k+'.bin');print(b_+k,len(v))
