# La maison-tour : carrée, haute, toit en pointe, grande porte en arche.
from atelier import *
X,H,F,O=1.85,5.5,7.75,.42
# devant (+Z) : une seule grande arche, la porte en bas et la verrière au-dessus
av=Mur((0,0,X),(1,0,0),(0,0,1));av.fenetre(0,1.5,.12,3.55,False,porte=True);av.oculus(0,4.72,.23);av.fin([(-X,0),(X,0),(X,H),(-X,H)])
def cote(m,bas):
    for u in(-.44,.44):m.fenetre(u,.64,3.0,1.6,False)
    m.oculus(0,5.02,.13);m.fenetre(bas,.8,.85,1.35);m.fin([(-X,0),(X,0),(X,H),(-X,H)])
d=Mur((X,0,0),(0,0,-1),(1,0,0));cote(d,.55);g=Mur((-X,0,0),(0,0,1),(-1,0,0));cote(g,-.5)
r=Mur((0,0,-X),(-1,0,0),(0,0,-1));r.fenetre(.0,.9,3.0,1.55);r.fenetre(-.6,.75,.85,1.35);r.fin([(-X,0),(X,0),(X,H),(-X,H)])
# soubassement, angles et corniche
for m,trou in((av,(-1.02,1.02)),(d,None),(g,None),(r,None)):
    y=0
    for k,h in enumerate((.3,.26)):
        u=-X-.05
        while u<X+.04:
            l=min(rng.uniform(.4,.62),X+.05-u);l=X+.05-u if X+.05-u-l<.2 else l;c=u+l/2
            if not(trou and trou[0]<c<trou[1]):boite(P,CLAIR*rng.uniform(.9,1.02),m.P(c,y+h/2,.03),m.U*(l/2-.008),(0,h/2-.006,0),m.N*.07,.03)
            u+=l
        y+=h
for x in(-1,1):
    for z in(-1,1):
        y=.56
        for k in range(9):
            if k in(0,1,2,6,7,8):l,m=(.2,.13) if k%2 else (.13,.2);boite(P,CLAIR*rng.uniform(.94,1.02),(x*(X-l+.045),y+.26,z*(X-m+.045)),(l,0,0),(0,.25,0),(0,0,m),.03)
            y+=.545
for m in(av,d,g,r):boite(P,CLAIR,m.P(0,H-.1,.05),m.U*(X+.12),(0,.1,0),m.N*.09,.03);boite(P,CLAIR,m.P(0,2.72,.02),m.U*(.0+X+.03),(0,.055,0),m.N*.05,.02) if m is not av else None
# piédroits de la grande arche
for s in(-1,1):
    boite(P,CLAIR,av.P(s*.98,.22,.12),av.U*.2,(0,.22,0),av.N*.15,.03);boite(P,CLAIR,av.P(s*.98,1.65,.07),av.U*.14,(0,1.25,0),av.N*.1,.03);boite(P,CLAIR,av.P(s*.98,2.96,.1),av.U*.2,(0,.08,0),av.N*.14,.03)
boite(P,OCRE,av.P(0,3.82,.1),av.U*.1,(0,.17,0),av.N*.1,.03)
boite(P,CLAIR,(0,.05,X+.5),(1.15,0,0),(0,.05,0),(0,0,.5),.03);boite(P,CLAIR,(0,.11,X+.25),(.8,0,0),(0,.07,0),(0,0,.3),.03)
# balcons de bois sous les fenêtres jumelles
for m in(d,g):
    boite(B['bois'],BRIQUE,m.P(0,2.86,.2),m.U*.95,(0,.045,0),m.N*.24,.02);boite(B['bois'],hx(0xc87842),m.P(0,3.28,.42),m.U*.97,(0,.04,0),m.N*.035,.015)
    for k in range(9):boite(B['bois'],hx(0xc87842)*rng.uniform(.92,1.06),m.P(-.88+k*.22,3.06,.42),m.U*.075,(0,.19,0),m.N*.018,.01)
    for s in(-1,1):boite(B['bois'],hx(0xc87842),m.P(s*.93,3.06,.21),m.U*.02,(0,.2,0),m.N*.2,.01);boite(P,CLAIR,m.P(s*.7,2.66,.13),m.U*.07,(0,.15,0),m.N*.15,.03)
    p0=m.P(0,3.34,.3);touffe(p0,np.abs(m.U)*.85+np.abs(m.N)*.17+np.array([0,.17,0]),150,ROSE,.28)
    for u in(-.65,-.1,.5):touffe(m.P(u,3.08,.47),np.abs(m.U)*.24+np.abs(m.N)*.08+np.array([0,.2,0]),26,ROSE,.45)
# toit en pointe
E_=X+O;yb=H-.02;pt=np.array([0,F,0]);co=[np.array([x*E_,yb,z*E_]) for x,z in((-1,1),(1,1),(1,-1),(-1,-1))]
for i in range(4):
    a,b=co[i],co[(i+1)%4];versant(pt,pt,b,a,9);arete(b+(pt-b)*.01,pt,12);n=(a+b)/2-[0,yb,0];n/=np.linalg.norm(n);t=(b-a)/np.linalg.norm(b-a)
    boite(B['bois'],hx(0xa86a3e),(a+b)/2-[0,.06,0],(b-a)/2,(0,.07,0),n*.035,.015)
    for k in range(7):q=a+(b-a)*(k+.5)/7;boite(B['bois'],hx(0x9a5f38),q-n*.26+[0,-.06+.1,0],n*.24+np.array([0,-.1,0]),(0,.05,0),t*.045,.012)
tour(P,pt+[0,.0,0],[(.16,0),(.17,.1),(.07,.16),(.06,.26),(.13,.36),(.13,.46),(0,.58)],hx(0xf0b23f),12)
# cheminée ronde
tour(B['murs'],(-.95,6.0,-.75),[(.24,0),(.24,1.25)],CREME,14);tour(P,(-.95,7.2,-.75),[(.24,0),(.32,.04),(.32,.17),(.2,.17),(.2,.02),(0,.02)],CLAIR,14)
lanterne((1.42,2.5,X+.03),(0,0,1))
pot(-1.55,X+.45,.95,'boule');pot(1.55,X+.45,.9,'rouge');pot(1.98,X+.82,.62,'rose')
# banc contre le mur de droite
for z in(-1.15,-.35):boite(P,CLAIR,(X+.42,.2,z),(.17,0,0),(0,.2,0),(0,0,.07),.02)
for k in range(3):boite(B['bois'],hx(0xc58450)*rng.uniform(.94,1.05),(X+.29+k*.13,.43,-.75),(.055,0,0),(0,.03,0),(0,0,.62),.012)
# lierre à l'angle arrière gauche
for y in np.arange(.1,4.9,.2):touffe((-X-.05+rng.normal(0,.04),y,-X+.25+rng.normal(0,.1)),(.13,.2,.42*(1-y/7)),30,[0x5b9433],1.);touffe((-X+.25+rng.normal(0,.08),y,-X-.05),(.36*(1-y/6.5),.2,.12),24,[0x5b9433],1.)
finir('maison_tour',[[-X,-X,2*X,2*X,7.],[-1.8,X+.2,.5,.5,1.2],[1.3,X+.2,.5,.5,1.2],[1.8,X+.65,.35,.35,1.],[X,-1.4,.6,1.3,.6]],[-2.8,-.2,-2.8,5.6,8.8,5.9],7.3)
