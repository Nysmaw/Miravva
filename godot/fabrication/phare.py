# Le phare de Port-Écume : tour ronde, deux bandes bleues, galerie, lanterne et toit en pointe.
from atelier import *
R=lambda y:1.95-.62*np.clip(y/9.2,0,1)**.85
BL=hx(0x2f77cf)
def bague(y0,y1,c,b,e=0.,n=5,k=30):tour(b,(0,0,0),[(R(y)+e,y) for y in np.linspace(y0,y1,n)],c,k)
for y0,y1,c in((.5,2.9,CREME),(2.9,4.2,BL),(4.2,6.0,CREME),(6.0,7.3,BL),(7.3,8.9,CREME)):bague(y0,y1,c,B['murs'])
for y in(2.9,4.2,6.0,7.3):tour(P,(0,y-.05,0),[(R(y)-.02,0),(R(y)+.05,.015),(R(y)+.05,.085),(R(y)-.02,.1)],CLAIR,30)
# soubassement de gros blocs
for j,(h,e) in enumerate(((.32,.24),(.28,.12))):
    y=sum(q[0] for q in((.32,.24),(.28,.12))[:j]);n=15
    for i in range(n):
        a=6.2832*(i+.5*(j%2))/n;d=np.array([np.cos(a),0,np.sin(a)]);t=np.array([-d[2],0,d[0]]);boite(P,CLAIR*rng.uniform(.86,1.),d*(R(0)-.12+e)+np.array([0,y+h/2,0]),t*(np.pi*(R(0)+e)/n-.012),(0,h/2-.008,0),d*.2,.04)
# porte et fenêtres en saillie
def saillie(a,y,w,h,porte=False,E=.24):
    N=np.array([np.sin(a),0,np.cos(a)]);U=np.array([N[2],0,-N[0]]);m=Mur(N*(R(y)*np.cos(w/2/R(y))+E-.02+(.12 if porte else 0)),U,N);m.fenetre(0,w,y,h,not porte,porte=porte)
    m.tranche(P,arche(0,w+.3,y-.0,h+.15),-E-.3,0.,CLAIR,1);return m
saillie(0,.12,1.0,2.15,True);boite(P,CLAIR,(0,.06,2.45),(.85,0,0),(0,.07,0),(0,0,.42),.03)
for a,y in((.55,3.1),(-.75,4.75),(.1,6.15),(2.4,2.2),(3.6,5.0),(1.9,6.6),(-2.2,3.2)):saillie(a,y,.52,.88)
# galerie
tour(P,(0,8.75,0),[(R(9),0),(1.5,.1),(1.62,.16),(1.95,.42),(2.12,.5),(2.12,.66),(2.0,.7),(0,.7)],CLAIR,30)
for i in range(15):
    a=6.2832*i/15;d=np.array([np.cos(a),0,np.sin(a)]);t=np.array([-d[2],0,d[0]]);boite(P,CLAIR,d*1.62+np.array([0,8.98,0]),d*.26,(0,.16,0),t*.075,.03)
    boite(B['bois'],hx(0xf6ead2),d*2.0+np.array([0,9.86,0]),d*.03,(0,.42,0),t*.03,.01)
for y in(9.72,9.98,10.28):tour(B['bois'],(0,y,0),[(1.97,0),(1.97,.045),(2.03,.045),(2.03,0),(1.97,0)],hx(0xf6ead2),30)
bouee((np.sin(.35)*2.07,9.9,np.cos(.35)*2.07),(np.sin(.35),0,np.cos(.35)),.27,.07)
# lanterne : la lampe, ses montants, son toit
tour(P,(0,9.42,0),[(1.12,0),(1.12,.42),(1.2,.46),(1.2,.56),(1.0,.58)],CLAIR,20)
tour(B['lueur'],(0,9.95,0),[(.0,0),(.34,.05),(.46,.45),(.46,.85),(.34,1.25),(0,1.3)],hx(0xffd98a),16)
for i in range(10):a=6.2832*(i+.5)/10;d=np.array([np.cos(a),0,np.sin(a)]);boite(B['bois'],FER,d*1.03+np.array([0,10.75,0]),d*.035,(0,.78,0),np.array([-d[2],0,d[0]])*.035,.01)
for y in(10.7,):tour(B['bois'],(0,y,0),[(1.0,0),(1.0,.05),(1.06,.05),(1.06,0),(1.0,0)],FER,20)
tour(P,(0,11.5,0),[(.95,0),(1.18,.02),(1.2,.16),(.9,.2)],CLAIR,20)
pt=np.array([0,13.25,0]);co=[np.array([1.45*np.cos(6.2832*i/10),11.6,1.45*np.sin(6.2832*i/10)]) for i in range(10)]
for i in range(10):versant(pt,pt,co[(i+1)%10],co[i],6,.3,.045);arete(co[i],pt,8,l=.055)
tour(P,pt-[0,.06,0],[(.15,0),(.16,.1),(.06,.16),(.05,.36),(.13,.46),(.13,.58),(0,.7)],hx(0xf0b23f),12)
for s in(-1,1):boite(B['bois'],FER,pt+[s*.27,.78,0],(.27,0,0),(0,.02,0),(0,0,.015),.004)
boite(B['bois'],hx(0xf0b23f),pt+[.52,.78,0],(.13,0,0),(0,.1,0),(0,0,.014),.004)
# rochers du pied, sous le niveau du quai
for i in range(11):a=6.2832*i/11+rng.uniform(-.2,.2);d=rng.uniform(1.9,2.9);r=rng.uniform(.75,1.15);rocher(d*np.cos(a),-.35-r*.7,d*np.sin(a),r)
lanterne((.95,2.0,1.78),(.35,0,.94))
finir('phare',[[-1.75,-1.75,3.5,3.5,9.]],[-4,-2,-4,8,16.2,8],11.4,seuil=34.)
