# Menuiseries et feuillage à la même échelle que la maison A.
import numpy as np, math
from PIL import Image
A=np.array
R=np.random.default_rng(1402)
unit=lambda v:v/np.linalg.norm(v)
hx=lambda h:A([int(h[i:i+2],16)/255 for i in(0,2,4)])
def box(a,b,c,d):return A([[a,b],[c,b],[c,d],[a,d]])
S=dict(p=[],n=[],c=[],u=[])           # triangles à plat, alpha = matière/10
BOIS,TUILE,TERRE,VERRE,METAL=0,1,2,3,4
def tri(a,b,c_,col,mat,uv=None,ns=None):
    n=np.cross(b-a,c_-a);l=np.linalg.norm(n)
    if l<1e-9:return
    S['p']+=[a,b,c_];S['n']+=ns or [n/l]*3;S['c']+=[[*col,mat/10]]*3;S['u']+=uv or [[0,0]]*3
def quad(a,b,c_,d,col,mat,uv=None,ns=None):
    uv=uv or [[0,0],[np.linalg.norm(b-a),0],[np.linalg.norm(b-a),np.linalg.norm(d-a)],[0,np.linalg.norm(d-a)]]
    tri(a,b,c_,col,mat,uv[:3],ns and ns[:3]);tri(a,c_,d,col,mat,[uv[0],uv[2],uv[3]],ns and [ns[0],ns[2],ns[3]])
def prisme(poly,o,ux,uy,uz,ep,col,mat=BOIS,ch=.008,fil=True):
    # polygone convexe du plan (ux,uy), épaisseur ep vers uz, arêtes cassées
    pts=poly
    c0=pts.mean(0);r=A([p+(c0-p)*min(.45,ch*1.4/max(.001,np.linalg.norm(c0-p))) for p in pts])
    W=lambda p,z:o+ux*p[0]+uy*p[1]+uz*z
    t=R.uniform(0,9);U=(lambda p:[p[0]+t,p[1]+t*.7]) if fil else (lambda p:[p[1]+t,p[0]+t])
    for i in range(len(pts)):
        j=(i+1)%len(pts)
        quad(W(pts[i],0),W(pts[j],0),W(pts[j],ep-ch),W(pts[i],ep-ch),col*.92,mat,[U(pts[i]),U(pts[j]),U(pts[j]),U(pts[i])])
        quad(W(pts[i],ep-ch),W(pts[j],ep-ch),W(r[j],ep),W(r[i],ep),np.minimum(1,col*1.17),mat,[U(pts[i]),U(pts[j]),U(r[j]),U(r[i])])
        tri(W(c0,ep),W(r[i],ep),W(r[j],ep),col,mat,[U(c0),U(r[i]),U(r[j])])
def tube(pts,rs,col,mat=BOIS,n=8,noeud=.0,bouts=True):
    pts=[A(p,float) for p in pts];rs=rs if np.ndim(rs) else [rs]*len(pts);an=[];l=0
    ref=None
    for i,p in enumerate(pts):
        d=unit(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)])
        ref=unit(np.cross(d,[0,0,1] if abs(d[2])<.8 else [1,0,0])) if ref is None else unit(ref-d*ref.dot(d))
        e=np.cross(d,ref);l+=np.linalg.norm(p-pts[i-1]) if i else 0
        an.append([(p+(ref*math.cos(t)+e*math.sin(t))*rs[i]*(1+noeud*R.normal()),ref*math.cos(t)+e*math.sin(t),[t/7*max(rs),l]) for t in np.linspace(0,math.tau,n+1)[:-1]])
        t=an[-1][0];an[-1].append((t[0],t[1],[1.0*max(rs),l]))
    for a,b in zip(an,an[1:]):
        for k in range(n):
            q=[a[k],a[k+1],b[k+1],b[k]];quad(*[w[0] for w in q],col,mat,[w[2] for w in q],[w[1] for w in q])
    if bouts:
        for a,p,sg in((an[0],pts[0],-1),(an[-1],pts[-1],1)):
            for k in range(n):
                q=(p,a[k][0],a[k+1][0]) if sg>0 else (p,a[k+1][0],a[k][0]);tri(*q,np.minimum(1,col*1.25),mat)
X,Y,Z=np.eye(3)
BLEUS=[hx(h) for h in('2054d0','255fde','3170ea','1e4ec2','2a64dc','3a7cf0')]
bleu=lambda:BLEUS[R.integers(6)]*R.uniform(.93,1.07)
def fenetre(o,ux,uz,a,b,volets=0,pv=.55,prof=.2):
    o=A(o,float)-uz*prof
    prisme(box(-a-.02,-b-.02,a+.02,b+.02),o-uz*.03,ux,Y,uz,.02,hx('2c4270'),VERRE,.001)
    for l in((-a-.02,-b-.02,-a+.055,b+.02),(a-.055,-b-.02,a+.02,b+.02),(-a,-b-.02,a,-b+.06),(-a,b-.055,a,b+.02)):prisme(box(*l),o,ux,Y,uz,.06,BLEUS[1],BOIS,.01,l[2]-l[0]<l[3]-l[1])
    prisme(box(-.022,-b,.022,b),o+uz*.002,ux,Y,uz,.042,BLEUS[2],BOIS,.008)
    for y in((-b/3,b/3) if b>.4 else(0,)):prisme(box(-a,y-.018,a,y+.018),o+uz*.004,ux,Y,uz,.034,BLEUS[2],BOIS,.007,False)
    for sg in((-1,) if volets else()):
        t=pv*.35;ox=o+uz*(prof+.045)+ux*sg*(a+.13);u=unit(ux*sg+uz*t*.35);z=unit(np.cross(u,Y))*sg
        uu=u*sg
        for i in range(4):
            l=.105;x0=(i*l if sg>0 else -(i+1)*l);prisme(box(x0+.004,-b-.07,x0+l-.004,b+.09),ox,uu,Y,z,.04,BLEUS[(i+1)%3]*R.uniform(.95,1.06),BOIS,.009)
        for y in(-b*.66,b*.7):
            x0,x1=sorted((.015*sg,.405*sg));prisme(box(x0,y-.04,x1,y+.04),ox+z*.04,uu,Y,z,.026,BLEUS[2],BOIS,.009,False)
        for y in(-b*.66,b*.7):tube([ox+Y*y-uu*sg*.035-z*.03,ox+Y*y+uu*sg*.06+z*.072],.012,hx('20264a'),METAL,6)
fenetre((-1.855,4.665,0),X,Z,.295,.435,1,prof=.257)
fenetre((1.335,1.845,2.75),X,Z,.345,.525,prof=.295)
fenetre((3.08,1.895,-.805),-Z,X,.245,.455,prof=.28)
o=A([.65,3.126,.40])
prisme(box(-.65,0,.65,2.18),o-Z*.056,X,Y,Z,.04,hx('0c1a42'),METAL)
for i in range(7):
    p=-.634+i*.181
    prisme(box(p+.005,.012,p+.176,2.18),o+Z*R.uniform(-.003,.003),X,Y,Z,.048,bleu(),ch=.01)
for y in (.35,1.79):
    prisme(box(-.623,y-.028,.09,y+.028),o+Z*.048,X,Y,Z,.015,hx('252b50'),METAL)
    for x in (-.54,-.27,.0):tube([o+[x,y,.06],o+[x,y,.075]],.014,hx('8d826c'),METAL,6)
tube([o+[.39+.068*math.sin(t),1+.068*math.cos(t),.082] for t in np.linspace(0,math.tau,21)],.012,hx('dfa93e'),METAL)
# Peau de la voûte, ourlets transversaux.
def arc(t,z,r=1.374):return A([-1.93+r*math.cos(t),5.88+r*math.sin(t),z])
def norm(t):return A([math.cos(t),math.sin(t),0])
for j in range(11):
    z=-2.658+j*.237
    c=hx('2153be')*R.uniform(.91,1.04)
    for i in range(64):
        t=i*math.pi/64; u=t+math.pi/64
        quad(arc(t,z),arc(u,z),arc(u,z+.238),arc(t,z+.238),c,TUILE,
             [[i/64,0],[(i+1)/64,0],[(i+1)/64,1],[i/64,1]],[norm(t),norm(u),norm(u),norm(t)])
    tube([arc(t,z) for t in np.linspace(0,math.pi,65)],.014,hx('2146a2'),TUILE,6)
for z in (-2.658,-.051):
    tube([arc(t,z,1.35) for t in np.linspace(0,math.pi,65)],.036,hx('244caf'),TUILE,8)
# Feuilles veinées et bractées peintes dans un seul atlas, sur des plans découpés.
def atlas(path):
    y,x=np.mgrid[-1:1:256j,-1:1:256j]
    bruit=R.normal(0,.026,x.shape)
    def couleur(d,c,l):
        a=np.clip(.5-d*90,0,1)
        return np.dstack((np.clip((l+bruit-.36*np.exp(-abs(d)*35))[...,None]*hx(c),0,1),a))
    d=abs(x)-.54*np.maximum(0,1-(y/.91)**2)**.78
    vert=couleur(np.maximum(d,abs(y)-.91),'83ac33',.79-.19*y+.10*np.sign(x)+.24*np.exp(-abs(x)*75)+.10*np.cos((y+abs(x)*.89)*30))
    r=np.hypot(x,y);t=np.arctan2(y,x)
    rose=couleur(r-.65-.22*np.cos(t*3)-.045*np.sin(6*t),'ff2686',.81+.34*r+.13*np.sin(3*t)+.06*np.cos(23*t))
    rose[r<.105]=[1,.89,.53,1]
    Image.fromarray((np.hstack((vert,rose))*255).astype('uint8')).save(path)
feuillage=dict(p=[],n=[],c=[],u=[])
bois=S
for k in range(23):
    theta=k*2.4
    depart=A([2.31,3.20,2.07])
    haut=A([2.43+.58*math.cos(theta),4.45+R.uniform(-.2,.43),2.31+.51*math.sin(theta)])
    if k<10:fin=A([3.23,3.88-R.uniform(0,.78),1.85+1.*math.cos(theta)])
    else:fin=A([2.22+.92*math.cos(theta),4.08+R.uniform(-.29,.21),2.93])
    if k==1:fin=A([3.29,1.86,1.52])
    points=[]
    for t in np.linspace(0,1,30 if k==1 else 17):
        b=1-t
        virage=fin+Y*(1.9 if k==1 else .59)+(.44*X if k<10 else .26*Z)
        p=haut*b**2+2*b*t*virage+fin*t*t
        p+=.045*np.sin(t*13)*Z
        points.append(p)
        S=feuillage
        for j in range(5):
            n=unit(R.normal(size=3))
            axe=unit(np.cross(n,Y))
            lon=np.cross(n,axe)
            h=R.uniform(0,6.28)
            a=math.cos(h)*axe+math.sin(h)*lon
            d=np.cross(n,a)
            fleur=R.random()<.54
            taille=R.uniform(.06,.126) if fleur else R.uniform(.084,.16)
            if k==1:taille*=1-.47*t
            centre=p+a*taille*.64+n*R.uniform(-.085,.085)
            gauche=.505 if fleur else .005
            teinte=A([1,.83,.94] if fleur else [.82,.96,.78])*R.uniform(.65,1.12)
            quad(*[centre+taille*(a*u+d*v) for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]],teinte,0,[[gauche,.99],[gauche+.49,.99],[gauche+.49,.01],[gauche,.01]],[n]*4)
    S=bois
    tube([depart]+points,np.linspace(.026,.005,len(points)+1),hx('724122'),BOIS,5)
