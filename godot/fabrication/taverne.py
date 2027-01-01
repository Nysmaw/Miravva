# La taverne « Au Bateau en retard » : colombages, toit affaissé, barque en guise d'auvent, vieille voile sur la terrasse.
from atelier import *
import atelier
atelier.VITRE[:]=[0xd98a35,0xffd27a];atelier.FIN=.058
XL,XR,Z,H1,ZH=-4.3,2.4,2.8,3.0,3.1     # rez-de-chaussée, puis étage en avancée vers la rue
POUTRE=hx(0x8a5230);MARINE=hx(0x1d4470);OR=hx(0xf6c65a);n_=8
creux=lambda x:np.sin(np.pi*np.clip((x-XL+.4)/(XR-XL+.8),0,1))
haut=lambda x:5.5-.26*creux(x)                  # haut des murs, qui suit l'affaissement
faite=lambda x:8.0-.5*creux(x)+.05*(x-XL)/(XR-XL)
def poutre(m,u0,v0,u1,v1,l=.085,d=.05,c=POUTRE):
    a,b=m.P(u0,v0,d),m.P(u1,v1,d);t=(b-a)/np.linalg.norm(b-a);w=np.cross(t,m.N);boite(B['bois'],c*rng.uniform(.9,1.1),(a+b)/2,(b-a)/2,w*l,m.N*.06,.018)
# ---- rez-de-chaussée
cx=(XL+XR)/2;L=(XR-XL)/2
av=Mur((cx,0,Z),(1,0,0),(0,0,1));PX=1.2
for x in(-3.1,-1.15):av.fenetre(x-cx,1.45,.85,1.55)
av.fenetre(PX-cx,1.5,.03,2.4,False,porte=True);av.fin([(-L,0),(L,0),(L,H1),(-L,H1)])
ar=Mur((cx,0,-Z),(-1,0,0),(0,0,-1))
for u in(-1.9,1.5):ar.fenetre(u,1.05,.95,1.4)
ar.fin([(-L,0),(L,0),(L,H1),(-L,H1)])
ga=Mur((XL,0,0),(0,0,1),(-1,0,0));ga.fenetre(1.45,1.05,.95,1.4);ga.fin([(-Z,0),(Z,0),(Z,H1),(-Z,H1)])
dr=Mur((XR,0,0),(0,0,-1),(1,0,0));dr.fin([(-Z,0),(Z,0),(Z,H1),(-Z,H1)])
# soubassement de grosses pierres
for m,l,trou in((av,L,(PX-cx-1.,PX-cx+1.)),(ar,L,None),(ga,Z,None)):
    y=0
    for h in(.3,.26,.2):
        u=-l-.05
        while u<l+.04:
            w=min(rng.uniform(.42,.8),l+.05-u);w=l+.05-u if l+.05-u-w<.2 else w;c=u+w/2
            if not(trou and trou[0]<c<trou[1]):boite(P,CLAIR*rng.uniform(.8,1.0),m.P(c,y+h/2,.04),m.U*(w/2-.01),(0,h/2-.008,0),m.N*rng.uniform(.07,.1),.035)
            u+=w
        y+=h
for x in(XL,XR):
    y=.76
    for k in range(5):l,m=(.3,.2) if k%2 else (.2,.3);boite(P,CLAIR*rng.uniform(.88,1.02),(x+(l-.06 if x<0 else -l+.06),y+.22,Z-m+.06),(l,0,0),(0,.21,0),(0,0,m),.035);y+=.445
# ---- étage en avancée
top=lambda m,s:[(u,haut(cx+s*u)) for u in np.linspace(L,-L,n_+1)]
ev=Mur((cx,0,ZH),(1,0,0),(0,0,1));FX=(-3.3,-.95,1.4)
for x in FX:ev.fenetre(x-cx,1.0,3.78,1.3,False)
ev.fin([(-L,H1),(L,H1)]+top(ev,1))
er=Mur((cx,0,-Z),(-1,0,0),(0,0,-1))
for x in(-2,.2,2):er.fenetre(x,.9,3.7,1.3,False)
er.fin([(-L,H1),(L,H1)]+top(er,-1))
def pignon(m,x,s):
    a,b=(-Z,ZH) if s>0 else (-ZH,Z);y0=haut(x);m.fin([(a,H1),(b,H1),(b,y0),(0,faite(x)-.12),(a,y0)])
    poutre(m,a+.06,3.12,b-.06,3.12,.11);poutre(m,a+.06,y0-.02,b-.06,y0-.02,.1)
    for u in(a+.08,b-.08,-.75,.75):poutre(m,u,3.1,u,y0,.085)
    poutre(m,a+.2,3.2,-.85,y0-.1,.07);poutre(m,b-.2,3.2,.85,y0-.1,.07);poutre(m,0,y0+.7,0,faite(x)-.3,.08);poutre(m,-1.35,6.3,1.35,6.3,.075)
pg=Mur((XL,0,0),(0,0,1),(-1,0,0));pg.fenetre(0,1.0,3.75,1.35,False);pignon(pg,XL,1)
pd=Mur((XR,0,0),(0,0,-1),(1,0,0));pd.fenetre(0,.95,3.95,1.2,False);pignon(pd,XR,-1)
boite(B['murs'],CREME*.8,(cx,H1+.03,(Z+ZH)/2),(L,0,0),(0,.03,0),(0,0,.2),.01)
for m,s in((ev,1),(er,-1)):
    poutre(m,-L,3.1,L,3.1,.13,.06)
    for i in range(n_):a,b=[-L+2*L*k/n_ for k in(i,i+1)];poutre(m,a,haut(cx+s*a)-.03,b,haut(cx+s*b)-.03,.1)
xs=[-L+.08,L-.08]+[x-cx+q*.66 for x in FX for q in(-1,1)]
for u in xs:poutre(ev,u,3.2,u,haut(cx+u),.08)
for x in FX:poutre(ev,x-cx-.6,3.68,x-cx+.6,3.68,.075,.08)
for a,b in((-2.55,-1.7),(-.2,.65)):poutre(ev,a-cx,3.3,b-cx,5.1,.07,.045);poutre(ev,b-cx,3.3,a-cx,5.1,.07,.045)
for u in np.linspace(-L+.1,L-.1,5):poutre(er,u,3.2,u,haut(cx-u),.08)
for x in np.linspace(XL+.15,XR-.15,9):boite(B['bois'],POUTRE*rng.uniform(.9,1.1),(x,2.9,ZH-.08),(.075,0,0),(0,.09,0),(0,0,.24),.02)     # bouts de solives
# ---- toit affaissé
O=.55;X0,X1=XL-.42,XR+.42;S=np.linspace(X0,X1,n_+1);N8=[]
def coins(x,s):
    zc=ZH if s>0 else Z;y0,y1=faite(x)+.1,haut(x)+.12;p=(y0-y1)/zc;return np.array([x,y0,0]),np.array([x,y1-O*p,s*(zc+O)])
for s in(-1,1):
    for i in range(n_):
        (a,d),(b,c)=coins(S[i],s),coins(S[i+1],s);versant(a,b,c,d,10,.42,.06)
    for x,q in((X0,-1),(X1,1)):
        a,b=coins(x,s);d=(b-a)/np.linalg.norm(b-a);w=np.cross([1,0,0],d);w=w if w[1]>0 else -w;boite(B['bois'],POUTRE,(a+b)/2+[q*.02,-.07,0],(b-a)/2,w*.13,(.04,0,0),.02)
        for k in range(10):boite(T,BLEU[rng.integers(6)]*rng.uniform(.85,1.08),a+(b-a)*(k+.5)/10+w*.09,(b-a)/10*.55,w*.035,(.11,0,0),.03)
    for x in np.linspace(X0+.25,X1-.25,15):a,b=coins(x,s);d=(b-a)/np.linalg.norm(b-a);w=np.cross([1,0,0],d);w=w if w[1]>0 else -w;boite(B['bois'],hx(0x9a5f38),b-d*.3-w*.13,d*.27,w*.055,(.05,0,0),.012)
for i in range(n_):arete((S[i],faite(S[i])+.17,0),(S[i+1],faite(S[i+1])+.17,0),2,l=.13)
# ---- lucarne
lx=-.95;zl=2.35;yl=5.55;lu=Mur((lx,0,zl),(1,0,0),(0,0,1));lu.fenetre(0,.78,5.98,.88,False);w=.68;lu.fin([(-w,yl),(w,yl),(w,6.75),(0,7.32),(-w,6.75)])
for s in(-1,1):
    B['murs'].face([(lx+s*w,yl,zl),(lx+s*w,6.75,zl),(lx+s*w,6.75,1.0),(lx+s*w,yl+.6,1.0)],CREME,(s,0,0));poutre(lu,s*(w-.05),yl+.1,s*(w-.05),6.75,.07)
    versant((lx,7.42,.0),(lx,7.42,zl+.3),(lx+s*(w+.3),6.58,zl+.3),(lx+s*(w+.3),6.58,.75),5,.4)
    a=np.array([lx,7.36,zl+.31]);b=np.array([lx+s*(w+.3),6.52,zl+.31]);boite(B['bois'],POUTRE,(a+b)/2,(b-a)/2,np.array([.84*s,.98,0])/1.29*.08,(0,0,.035),.015)
arete((lx,7.46,.1),(lx,7.46,zl+.32),5,l=.1)
# ---- cuisine à droite, plus basse
WX,W0,W1=5.4,-2.4,2.0;l=(WX-XR)/2;wc=(WX+XR)/2
q=Mur((wc,0,W1),(1,0,0),(0,0,1));q.fenetre(.1,1.0,.95,1.25);q.fin([(-l,0),(l,0),(l,2.55),(-l,3.75)])
q=Mur((wc,0,W0),(-1,0,0),(0,0,-1));q.fenetre(0,.95,.03,2.0,False,porte=True);q.fin([(-l,0),(l,0),(l,3.75),(-l,2.55)])
q=Mur((WX,0,(W0+W1)/2),(0,0,-1),(1,0,0));k=(W1-W0)/2;q.fenetre(-.9,.85,.95,1.15);q.fenetre(1.0,.85,.95,1.15);q.fin([(-k,0),(k,0),(k,2.55),(-k,2.55)])
g=1.2/(2*l);versant((XR,3.95,W0-.35),(XR,3.95,W1+.4),(WX+.45,3.95-(WX+.45-XR)*g,W1+.4),(WX+.45,3.95-(WX+.45-XR)*g,W0-.35),8,.42,.06)
for z,q in((W0-.35,-1),(W1+.4,1)):a=np.array([XR,3.88,z+q*.02]);b=np.array([WX+.45,3.88-(WX+.45-XR)*g,z+q*.02]);boite(B['bois'],POUTRE,(a+b)/2,(b-a)/2,np.array([g,1,0])/np.hypot(g,1)*.11,(0,0,.04),.02)
for z in(W1-.14,W0+.14):
    y=0
    for k in range(6):l_,m=(.26,.17) if k%2 else (.17,.26);boite(P,CLAIR*rng.uniform(.86,1.0),(WX-l_+.06,y+.205,z),(l_,0,0),(0,.195,0),(0,0,.2),.03);y+=.41
# ---- cheminée de pierre, un peu de guingois
def pile(x,z,y0,y1,l0,l1,p0,p1,pen):
    y=y0
    while y<y1-.05:
        h=min(rng.uniform(.26,.36),y1-y);t=(y-y0)/(y1-y0);a=l0+(l1-l0)*t;b=p0+(p1-p0)*t;c=np.array([x+pen*(t*t),y+h/2,z])
        for sx,wd in(((-.5,.5),(.5,.5)) if int(y*10)%2 else ((-.3,.7),(.7,.3))):boite(P,CLAIR*rng.uniform(.74,.98),c+[a*sx,0,0],(a*wd-.008,0,0),(0,h/2-.008,0),(0,0,b*rng.uniform(.96,1.05)),.05)
        y+=h
pile(XL-.42,-.9,0,3.4,.5,.46,.85,.75,0);pile(XL-.42,-.9,3.4,8.7,.42,.34,.52,.42,.16)
boite(P,CLAIR,(XL-.26,8.78,-.9),(.5,0,0),(0,.09,0),(0,0,.56),.04)
for z in(-1.15,-.66):tour(P,(XL-.26,8.85,z),[(.17,0),(.15,.38),(.1,.38),(.1,.1)],hx(0xc9744a),12)
# ---- la barque retournée, au-dessus de la porte
N=9 if LITE else 17;bo=np.array([PX+.14,2.66,ZH+.42]);co=[]     # quille en l'air, étrave à droite
for i in range(N):
    t=i/(N-1)*2-1;w=.74*(1-max(0,t)**2.6*.96)*(1-.22*max(0,-t)**2);y=-.20*t*t;h=.62-.10*t*t;x=t*1.4
    co.append([(x,y,-w),(x*.985,y+h*.42,-w*.93),(x*.95,y+h*.78,-w*.68),(x*.92,y+h,0),(x*.95,y+h*.78,w*.68),(x*.985,y+h*.42,w*.93),(x,y,w)])
co=np.array(co)+bo;TE=[hx(0xfff8ea),hx(0x4b95ee),hx(0xe8674a),hx(0xe8674a),hx(0x4b95ee),hx(0xfff8ea)]
for i in range(N-1):
    for j in range(6):
        q=np.array([co[i,j],co[i+1,j],co[i+1,j+1],co[i,j+1]]);m=np.mean(q,0)-(bo+[0,-.1,0]);m[0]*=.25;f=np.cross(q[1]-q[0],q[3]-q[0]);f=f/(np.linalg.norm(f)+1e-9);f=f if f@m>0 else -f
        B['bois'].face(q,TE[j]*rng.uniform(.95,1.03),f);B['bois'].face(q-f*.05,hx(0xb87c4a),-f)
    for j,e in((0,.05),(1,.022),(2,.022),(4,.022),(5,.022),(6,.05)):a,b=co[i,j],co[i+1,j];boite(B['bois'],hx(0xf2c98c) if e>.03 else hx(0xb06a3c),(a+b)/2,(b-a)/2*1.05,(0,e,0),(0,0,e),.012)
    a,b=co[i,3],co[i+1,3];boite(B['bois'],hx(0xf2c98c),(a+b)/2+[0,.05,0],(b-a)/2*1.05,(0,.07,0),(0,0,.04),.015)
q=co[0];B['bois'].face(list(q),hx(0xb06a3c),(-1,0,0))     # tableau arrière
a,b=co[-1,0]*[1,1,0]+[.04,-.03,bo[2]],co[-1,3]+[.05,.1,0];boite(B['bois'],hx(0xf2c98c),(a+b)/2,(b-a)/2,(.05,0,0),(0,0,.05),.015)     # étrave
for s in(-1,1):     # consoles
    a=np.array([PX+s*1.05,1.9,Z+.08]);b=np.array([PX+s*1.05,2.62,Z+.95]);boite(B['bois'],POUTRE,(a+b)/2,(b-a)/2,(.06,0,0),np.cross((b-a)/np.linalg.norm(b-a),[1,0,0])*.07,.02);boite(B['bois'],POUTRE,(PX+s*1.05,2.25,Z+.07),(.075,0,0),(0,.5,0),(0,0,.06),.02)
boite(P,CLAIR*.95,(PX,.06,Z+.45),(1.0,0,0),(0,.06,0),(0,0,.42),.04)
for s in(-1,1):lanterne((PX+s*1.36,1.98,Z+.04),(0,0,1))
# ---- grande enseigne peinte
from matplotlib.textpath import TextPath
from matplotlib.font_manager import FontProperties
def ecrit(t,o,U,N_,larg,c,b):
    """Lettres plates, centrées en o, de largeur totale larg."""
    from shapely.geometry import Polygon
    from shapely.ops import unary_union
    tp=TextPath((0,0),t,size=10,prop=FontProperties(family='DejaVu Serif',weight='bold'));R=[Polygon(p) for p in tp.to_polygons(closed_only=True) if len(p)>3];f=Polygon()
    for p in sorted(R,key=lambda p:-p.area):f=f.symmetric_difference(p.buffer(0))
    f=f.simplify(.22 if LITE else .05);x0,y0,x1,y1=f.bounds;e=larg/(x1-x0);o=np.array(o,float);U=np.array(U,float)
    for g in(f.geoms if hasattr(f,'geoms') else [f]):
        R=[list(g.exterior.coords)[:-1]]+[list(r.coords)[:-1] for r in g.interiors];p=np.concatenate([np.array(r) for r in R]);F=ec.triangulate_float64(p,np.cumsum([len(r) for r in R]).astype(np.uint32)).reshape(-1,3)
        if len(F):b.face([o+U*(x-(x0+x1)/2)*e+np.array([0,(y-(y0+y1)/2)*e,0]) for x,y in p],c,N_,F)
ex=-2.12
boite(B['bois'],MARINE,(ex,3.33,ZH+.16),(1.98,0,0),(0,.25,0),(0,0,.04),.02)
for y in(3.08,3.58):boite(B['bois'],hx(0xd9983f),(ex,y,ZH+.18),(2.03,0,0),(0,.035,0),(0,0,.055),.015)
for s in(-1,1):boite(B['bois'],hx(0xd9983f),(ex+s*2.0,3.33,ZH+.18),(.035,0,0),(0,.28,0),(0,0,.055),.015)
ecrit('AU BATEAU EN RETARD',(ex,3.33,ZH+.215),(1,0,0),(0,0,1),3.7,OR*1.05,B['toit'])
# potence de l'enseigne qui se balance (l'enseigne est à part)
SX=XR+.12;boite(B['bois'],FER,(SX,5.0,ZH+.55),(.03,0,0),(0,.03,0),(0,0,.62),.01)
a=np.array([SX,4.55,ZH+.02]);b=np.array([SX,4.98,ZH+.62]);boite(B['bois'],FER,(a+b)/2,(b-a)/2,(.022,0,0),np.cross((b-a)/np.linalg.norm(b-a),[1,0,0])*.022,.008);boite(B['bois'],FER,(SX,4.8,ZH-.02),(.05,0,0),(0,.34,0),(0,0,.04),.01)
# ---- terrasse : plancher, vieille voile, tables
tx0,tx1,tz=-4.5,-.25,5.95
for i in range(11):z=Z+.42+i*.262;boite(B['bois'],hx(0xc08a58)*rng.uniform(.82,1.04),((tx0+tx1)/2,.025,z),((tx1-tx0)/2,0,0),(0,.03,0),(0,0,.122),.012)
nu,nv=(6,5) if LITE else (16,10)
def voile(u,v):x=tx0-.05+(tx1-tx0+.1)*u;return np.array([x,2.86-.42*v-.30*np.sin(np.pi*v)-.10*np.sin(np.pi*v)*np.cos(u*6.28)+.10*(2*u-1)**2*v,Z+.05+(tz-Z)*v])
for i in range(nu):
    for j in range(nv):
        u0,u1,v0,v1=i/nu,(i+1)/nu,j/nv,(j+1)/nv;q=np.array([voile(u0,v0),voile(u1,v0),voile(u1,v1),voile(u0,v1)]);f=np.cross(q[1]-q[0],q[3]-q[0]);f/=np.linalg.norm(f);f=f if f[1]>0 else -f
        c=(hx(0xfaeed6) if (i*8//nu)%2 else hx(0xdd6a48))*(.93+.07*np.sin(u0*40));
        if not LITE and i in(9,10) and j in(5,6):c=hx(0x5d94c9)
        T.face(q,c,f);T.face(q-f*.02,c*.72,-f)
for i in range(nu):     # bord tombant
    a,b=voile(i/nu,1),voile((i+1)/nu,1);T.face([a,b,b-[0,.2,0],(a+b)/2-[0,.27,0],a-[0,.2,0]],(hx(0xfaeed6) if (i*8//nu)%2 else hx(0xdd6a48)),(0,0,1))
for x in(tx0,tx1):
    tour(B['bois'],(x,0,tz),[(.085,0),(.075,1.2),(.065,2.56)],POUTRE,10);tour(P,(x,0,tz),[(.2,0),(.2,.14),(.12,.2),(.0,.2)],CLAIR,12);tour(P,(x,2.54,tz),[(.0,0),(.1,.03),(.1,.13),(0,.18)],OR,10)
boite(B['bois'],POUTRE,((tx0+tx1)/2,2.47,tz),((tx1-tx0)/2+.1,0,0),(0,.045,0),(0,0,.045),.015)
for k in range(4):     # petites lampes
    x=tx0+.65+k*1.0;boite(B['bois'],FER,(x,2.33,tz+.01),(.008,0,0),(0,.1,0),(0,0,.008),.002);boite(B['lueur'],hx(0xffd98a),(x,2.14,tz+.01),(.06,0,0),(0,.085,0),(0,0,.06),.02);boite(B['bois'],FER,(x,2.24,tz+.01),(.08,0,0),(0,.02,0),(0,0,.08),.01)
def table(x,z,chaises):
    tonneau(x,z,.86);tour(B['bois'],(x,.68,z),[(0,0),(.5,0),(.53,.03),(.53,.07),(.5,.09),(0,.09)],hx(0xcf955c),20)
    for a in chaises:
        cx_,cz=x+.86*np.cos(a),z+.86*np.sin(a);tour(B['bois'],(cx_,.40,cz),[(0,0),(.19,0),(.2,.05),(.18,.07),(0,.07)],hx(0xb97b45),12)
        for k in range(0 if LITE else 3):t=a+k*2.094;p=np.array([cx_+.15*np.cos(t),0,cz+.15*np.sin(t)]);b=np.array([cx_+.09*np.cos(t),.41,cz+.09*np.sin(t)]);boite(B['bois'],POUTRE,(p+b)/2,(b-p)/2,(.024,0,0),(0,0,.024),.008)
def chope(x,y,z,c=0xe9e2d4):
    if LITE:return
    tour(P,(x,y,z),[(.05,0),(.058,.13),(.045,.13),(.04,.06),(0,.06)],hx(c),10);boite(P,hx(c),(x+.075,y+.07,z),(.012,0,0),(0,.04,0),(0,0,.014),.005)
table(-3.45,4.75,(.6,2.6,4.4));table(-1.45,4.9,(-.3,3.4))
chope(-3.3,.77,4.65);chope(-3.62,.77,4.9,0xb7793f);chope(-1.2,.77,4.95);tour(P,(-1.62,.77,4.8),[(.07,0),(.09,.08),(.05,.2),(.035,.3),(.045,.31)],hx(0x2f6f63),12)
# ---- tonneaux, caisses, plantes, ancre
tonneau(3.1,2.62,1.05);tonneau(3.9,2.55,.95);tonneau(4.75,2.6,1.05);caisse(5.95,.9,.34,.2);caisse(5.98,.05,.3,-.15);caisse(5.95,.75,.24,.5,.68)
bouee((4.95,2.1,W1+.12),(0,0,1),.3,.08)
pot(-.02,3.55,.8,'rouge');pot(2.3,3.55,.95,'boule');pot(-4.95,3.3,.95,'rouge');pot(5.75,2.55,.8,'rose')
for x in FX:
    boite(B['bois'],POUTRE,(x,3.62,ZH+.24),(.56,0,0),(0,.085,0),(0,0,.12),.02) if x>0 else None
    if x>0:
        for k in np.linspace(-.45,.45,6):touffe((x+k,3.78,ZH+.25),(.17,.14,.14),24,ROUGE,.35)
for s in(-1,1):
    for x in FX:
        o=np.array([x+s*.74,4.42,ZH+.08]);boite(B['bois'],hx(0x2f77cf),o,(.17,0,0),(0,.6,0),(0,0,.03),.02)
        for k in range(7):boite(B['bois'],hx(0x4b8fe0),o+[0,-.46+k*.153,.035],(.13,0,0),(0,.045,0),(0,-.02,.012),.006)
finir('taverne',[[XL,-Z,XR-XL,Z+ZH,6.],[XR,W0,WX-XR,W1-W0,3.4],[XL-.95,-1.8,1.,1.8,3.5],[2.7,2.1,2.5,.95,1.],[5.4,-.3,.95,1.6,1.],[-3.95,4.25,1.,1.,1.2],[-1.95,4.4,1.,1.,1.2],[tx0-.12,tz-.12,.24,.24,2.5],[tx1-.12,tz-.12,.24,.24,2.5]],[-5.4,-.2,-3.6,12.,9.6,9.8],2.3,seuil=27,chaud=1.)
if not LITE:     # l'enseigne qui se balance : pivot en (0,0,0), planche en dessous
    B['e']=Bloc();E=B['e']
    for s in(-1,1):boite(E,FER,(0,-.12,s*.3),(.012,0,0),(0,.13,0),(0,0,.012),.004)
    boite(E,MARINE,(0,-.68,0),(.035,0,0),(0,.42,0),(0,0,.46),.02)
    for s in(-1,1):boite(E,hx(0xd9983f),(0,-.68+s*.43,0),(.05,0,0),(0,.035,0),(0,0,.5),.015);boite(E,hx(0xd9983f),(0,-.68,s*.47),(.05,0,0),(0,.45,0),(0,0,.035),.015)
    for s in(-1,1):
        # chope mousseuse en relief, des deux côtés
        def pave(z,y,lz,ly,c,ep=.02,x=.045):boite(E,hx(c),(s*x,-.68+y,z),(ep,0,0),(0,ly,0),(0,0,lz),.012)
        pave(-.05,-.06,.19,.25,0xf2a32c,.03);pave(-.05,-.31,.215,.03,0xf4ead6,.036)
        for z in(-.16,-.05,.06):pave(z,-.08,.022,.19,0xffcf6a,.012,.07)
        for z,y,l,h in((.2,.06,.05,.028),(.2,-.2,.05,.028),(.255,-.07,.028,.155)):pave(z,y,l,h,0xf4ead6,.026)
        for z,y,r in((-.21,.19,.085),(-.09,.235,.105),(.04,.225,.1),(.13,.175,.075),(-.05,.16,.1),(-.19,.08,.05)):
            k=16;c=np.array([s*.082,-.68+y,z]);R=[c+[0,r*np.sin(t),r*np.cos(t)] for t in np.linspace(0,2*np.pi,k,endpoint=False)];E.face(R,hx(0xfffaf0),(s,0,0))
            for i in range(k):q=[R[i],R[(i+1)%k],R[(i+1)%k]-np.array([s*.045,0,0]),R[i]-np.array([s*.045,0,0])];n=np.mean(q,0)-c;n[0]=0;E.face(q,hx(0xe8dcc6),n/np.linalg.norm(n))
    glb('enseigne_taverne.glb',{'enseigne':E.out()})
