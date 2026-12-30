# La maison du gardien du phare : basse, un seul étage, porte face au sud, du matériel de mer partout.
from atelier import *
X,Z,H,F,O=2.5,1.9,2.75,4.25,.42
av=Mur((0,0,Z),(1,0,0),(0,0,1));av.fenetre(.95,1.05,.02,2.1,False,porte=True);av.fenetre(-1.05,1.15,.95,1.2);av.fin([(-X,0),(X,0),(X,H),(-X,H)])
r=Mur((0,0,-Z),(-1,0,0),(0,0,-1));r.fenetre(0,.9,.95,1.15);r.fin([(-X,0),(X,0),(X,H),(-X,H)])
for s in(-1,1):m=Mur((s*X,0,0),(0,0,-s),(s,0,0));m.fenetre(0,.85,.95,1.2);m.oculus(0,3.25,.2);m.fin([(-Z,0),(Z,0),(Z,H),(0,F),(-Z,H)])
for x in(-1,1):
    for z in(-1,1):
        y=0
        for k in range(6):l,m=(.27,.18) if k%2 else (.18,.27);boite(P,CLAIR*rng.uniform(.93,1.02),(x*(X-l+.05),y+.225,z*(Z-m+.05)),(l,0,0),(0,.215,0),(0,0,m),.035);y+=.45
boite(P,CLAIR,(.95,.07,Z+.38),(.85,0,0),(0,.07,0),(0,0,.36),.04)
# toit, faîte est-ouest
p=(F-H)/Z;xt=X+.38
for s in(-1,1):
    pan((-xt,F+.13,0),(2*xt,0,0),(0,-(Z+O)*p,s*(Z+O)),17,7);N_=np.array([0,1,p*s]);N_/=np.linalg.norm(N_)
    a0=np.array([0,F+.09,0]);b0=np.array([0,F+.09-(Z+O)*p,s*(Z+O)])
    for x in(-xt,xt):
        q=np.sign(x);boite(B['bois'],hx(0xa86a3e),(a0+b0)/2+[x+q*.03,-.02,0],(b0-a0)/2,N_*.1,(.03,0,0),.015)
        for k in range(7):boite(T,BLEU[rng.integers(6)]*rng.uniform(.88,1.1),a0+(b0-a0)*(k+.5)/7+N_*.125+[x,0,0],(b0-a0)/7*.55,N_*.035,(.1,0,0),.03)
    for k in range(12):x=-xt+.2+k*(2*xt-.4)/11;d=(b0-a0)/np.linalg.norm(b0-a0);boite(B['bois'],hx(0x9a5f38),b0-d*.28-N_*.13+[x,0,0],d*.25,N_*.05,(.045,0,0),.012)
for i in range(14):x=-xt+(i+.5)*2*xt/14;boite(T,BLEU[rng.integers(6)]*rng.uniform(.9,1.06),(x,F+.24+.015*(i%2),0),(xt/14+.02,0,0),(0,.05,0),(0,0,.12),.05)
boite(B['murs'],CREME,(-1.55,4.35,-.55),(.3,0,0),(0,.85,0),(0,0,.3),.03);boite(P,CLAIR,(-1.55,5.22,-.55),(.4,0,0),(0,.08,0),(0,0,.4),.04);tour(P,(-1.55,5.28,-.55),[(.17,0),(.15,.32),(.1,.32),(.1,.1)],hx(0xc9744a),12)
# volets bleus, bouée, lanterne
for s in(-1,1):
    o=np.array([-1.05+s*.86,1.5,Z+.07]);boite(B['bois'],hx(0x2f77cf),o,(.2,0,0),(0,.56,0),(0,0,.03),.02)
    for k in range(7):boite(B['bois'],hx(0x4b8fe0),o+[0,-.44+k*.147,.035],(.155,0,0),(0,.045,0),(0,-.02,.012),.006)
bouee((2.02,1.75,Z+.13),(0,0,1),.3,.08);lanterne((.2,2.2,Z+.03),(0,0,1))
# banc, rames, tonneaux, caisses, un peu de vert
for x in(-1.75,-.4):boite(P,CLAIR,(x,.2,Z+.5),(.07,0,0),(0,.2,0),(0,0,.17),.02)
for k in range(3):boite(B['bois'],hx(0xc58450)*rng.uniform(.94,1.05),(-1.07,.43,Z+.37+k*.13),(.95,0,0),(0,.03,0),(0,0,.055),.012)
for z,t in((.95,.04),(1.3,-.05)):
    a=np.array([X+.42,.02,z]);b=np.array([X+.06,2.35,z+t]);d=(b-a)/np.linalg.norm(b-a);w=np.array([0,0,1.]);u=np.cross(d,w);boite(B['bois'],hx(0xd39a5e),(a+b)/2,(b-a)/2,w*.028,u*.028,.01);boite(B['bois'],hx(0xe2523c),b-d*.3,d*.36,w*.1,u*.016,.008)
tonneau(X+.55,-.35);tonneau(X+.62,-1.05,.85);caisse(-X-.55,.85,.3,.25);caisse(-X-.5,.15,.26,-.2);caisse(-X-.53,.8,.2,.6,.6)
pot(1.95,Z+.62,.85,'boule');pot(-2.25,Z+.5,.75,'rouge')
for x in np.linspace(-1.5,-.6,5):touffe((x,1.02,Z+.17),(.16,.14,.13),22,ROUGE,.35)
finir('maison_gardien',[[-X,-Z,2*X,2*Z,4.],[X+.2,-1.4,.7,1.4,1.],[-X-.85,-.2,.7,1.4,.9],[-2.05,Z+.25,1.95,.45,.6],[1.72,Z+.4,.45,.45,1.2],[-2.5,Z+.3,.45,.45,1.]],[-3.6,-.2,-2.6,7.2,6.,5.8],5.1)
