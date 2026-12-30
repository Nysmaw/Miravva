# Le rocher du phare et sa digue : bordures, enrochement, passerelle de bois. Origine : centre de l'îlot.
from atelier import *
R,XD,Z0,Z1,LD=7.6,3.5,6.6,15.,1.8     # rayon, axe de la digue, début et fin, demi-largeur
def bordure(a,b):
    a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([-d[2],0,d[0]]);k=max(1,round(L/1.0))
    for i in range(k):boite(P,CLAIR*rng.uniform(.84,.98),a+(b-a)*(i+.5)/k+[0,.05+rng.uniform(-.012,.012),0],d*(L/k/2-.012),(0,.12,0),n*.25,.05)
A=[t for t in np.linspace(0,2*np.pi,49)]
for a,b in zip(A[:-1],A[1:]):
    m=(a+b)/2
    if not(np.sin(m)>0 and abs(R*np.cos(m)-XD)<LD+.1):bordure((R*np.cos(a),0,R*np.sin(a)),(R*np.cos(b),0,R*np.sin(b)))
for s in(-1,1):
    x=XD+s*LD;z=np.sqrt(R*R-x*x);bordure((x,0,z),(x,0,Z1))
    for zz in np.arange(z+1.2,Z1,2.6):
        boite(P,CLAIR,(x,.36,zz),(.17,0,0),(0,.32,0),(0,0,.17),.04);boite(P,BLEU[2],(x,.6,zz),(.18,0,0),(0,.035,0),(0,0,.18),.01);boite(P,CLAIR,(x,.72,zz),(.22,0,0),(0,.06,0),(0,0,.22),.04)
    for zz in np.arange(z+.6,Z1-.3,1.15):r=rng.uniform(.6,1.05);rocher(x+s*rng.uniform(.5,1.0),-1.25+rng.uniform(-.1,.25),zz,r)
bordure((XD-LD,0,Z1),(XD-1.55,0,Z1));bordure((XD+1.55,0,Z1),(XD+LD,0,Z1))
for i in range(38):
    a=6.2832*i/38+rng.uniform(-.06,.06)
    if np.sin(a)>0 and abs(R*np.cos(a)-XD)<LD+.7:continue
    r=rng.uniform(.7,1.35);d=R+rng.uniform(.2,.9);rocher(d*np.cos(a),-1.2+rng.uniform(-.1,.35),d*np.sin(a),r)
    if i%3==0:rocher((d+1.5)*np.cos(a+.07),-1.3,(d+1.5)*np.sin(a+.07),rng.uniform(.5,.85),0x927e6b)
# passerelle jusqu'au ponton ouest
for i in range(19):boite(B['bois'],hx([0xc07a45,0xcf8c50,0xb36f3e][i%3])*rng.uniform(.93,1.06),(XD,-.09,Z1+.18+i*.36),(1.6,0,0),(0,.09,0),(0,0,.172),.02)
for s in(-1,1):
    boite(B['bois'],hx(0x9a5f38),(XD+s*1.26,-.3,Z1+3.4),(.12,0,0),(0,.15,0),(0,0,3.5),.02)
    for z in(Z1+.3,Z1+2.5,Z1+4.7):
        tour(B['bois'],(XD+s*1.56,-1.9,z),[(.15,0),(.15,2.9),(.17,2.9),(.17,3.02),(0,3.06)],hx(0xb76232),10)
        if z<Z1+4:
            for y in(.62,.95):
                for k in range(4):   # corde qui pend un peu
                    f=lambda t:np.array([XD+s*1.56,y-.14*np.sin(np.pi*t),z+2.2*t]);a,b=f(k/4),f((k+1)/4);boite(B['bois'],hx(0xe6cf9f),(a+b)/2,(b-a)/2*1.03,(.022,0,0),(0,.022,0),.006)
# bittes d'amarrage, matériel, réverbère
for a in(2.5,3.3,-.35):tour(B['bois'],(R*.9*np.cos(a),0,R*.9*np.sin(a)),[(.17,0),(.13,.08),(.11,.3),(.2,.36),(.2,.46),(0,.5)],FER,12)
tonneau(-5.2,2.7);tonneau(-5.75,2.1,.9);caisse(-4.5,3.4,.32,.4)
pot(1.3,6.6,.9,'rose');pot(5.7,4.4,.9,'rouge')
for k in range(3):tour(B['bois'],(-3.6,.0+k*.085,4.5),[(.42-.05*k,0),(.47-.05*k,.045),(.42-.05*k,.09),(.25,.09),(.25,0)],hx(0xe0c48c),18)
finir('ilot',[[-5.6,1.7,.9,1.4,.9],[-4.85,3.05,.7,.7,.7],[1.05,6.35,.5,.5,1.],[5.45,4.15,.5,.5,1.]],[-10,-2.4,-10,20,3.6,32],2.7,seuil=60.)
