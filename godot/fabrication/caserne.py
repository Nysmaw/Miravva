# La caserne : Sentinelles au centre, éclaireurs dans la haute tour, forces spéciales dans la tour crénelée.
from atelier import *
import atelier
atelier.FIN=.075
GRIS=hx(0xd3c8ba);MUR_=hx(0xe6d6bf);NUIT=hx(0x1b2c4e);OR=hx(0xe9b75c);TURQ=hx(0x35b5bd);CHENE=hx(0x7d4a2b);SOMBRE=hx(0x4a5064)
BX,Z0,Z1,HM=6.5,-3.5,2.5,5.7;ZF,YF=-.5,8.1     # corps : demi-largeur, arrière, avant, haut des murs, faîte
X0,X1,T0,T1=4.8,8.,0.,3.2;HG,HD=9.4,8.2     # tours : côtés, arrière, avant, hauteurs gauche et droite
def pierre_(m,u,y,l,h,d,c,e=.03):
    """Pierre vue de face : pas de dos, bien plus légère qu'une boîte."""
    p=lambda x,z,k:m.P(u+x,y+z,k);S=((-1,-1),(1,-1),(1,1),(-1,1));A=[p(x*(l-e),z*(h-e),d) for x,z in S];B_=[p(x*l,z*h,d-e) for x,z in S]
    P.face(A,c,m.N);n=[(0,-1),(1,0),(0,1),(-1,0)]
    for i in range(4):
        j=(i+1)%4;q=m.U*n[i][0]+np.array([0,n[i][1],0]);w=q+m.N;P.face([B_[i],B_[j],A[j],A[i]],c*1.1,w/np.linalg.norm(w))
        if not LITE:P.face([p(S[i][0]*l,S[i][1]*h,-.02),p(S[j][0]*l,S[j][1]*h,-.02),B_[j],B_[i]],c*.8,q)
def blocs(m,a,b,y0,y1,trous=(),h=.4,larg=(.5,.95),c=GRIS):
    """Rangs de pierres de taille, qui s'arrêtent au bord des ouvertures (u, largeur, bas, hauteur)."""
    n=max(1,round((y1-y0)/h));h=(y1-y0)/n
    for j in range(n):
        y=y0+(j+.5)*h;R=[]
        for u,w,v,t in trous:
            r=w/2;yc=v+t-r
            if y+h/2<v or y-h/2>v+t:continue
            q=r if y-h/2<yc else np.sqrt(max(0,r*r-(y-h/2-yc)**2));R.append((u-q-.13,u+q+.13))
        R.sort();u=a;S=[]
        for p,q in R:S.append((u,p));u=q
        S.append((u,b))
        for p,q in S:
            if q-p<.08:continue
            k=max(1,round((q-p)/rng.uniform(*larg)/(2 if LITE else 1)));e=np.cumsum(np.r_[0,rng.uniform(.8,1.25,k)]);e=p+(q-p)*e/e[-1]
            for i in range(k):pierre_(m,(e[i]+e[i+1])/2,y,(e[i+1]-e[i])/2-.012,h/2-.012,rng.uniform(.08,.115),c*rng.uniform(.8,1.04))
def porte(m,u,w,v,h,c,clous=True,poignee=True,E=.4):
    """Porte pleine en arc : planches, ferrures et clous."""
    a=arche(u,w,v,h);m.t.append(a);m.tranche(B['murs'],a,0,-E,MUR_*.8);m.plaque(B['bois'],a,[],c*.55,-E);r=w/2;n=max(4,round(w/.26))
    for i in range(n):
        x=u-r+(i+.5)*w/n;d=min(abs(x-u)+w/n/2,r-.01);t=h-r+np.sqrt(r*r-d*d);boite(B['bois'],c*rng.uniform(.86,1.1),m.P(x,v+t/2,-E+.05),m.U*(w/n/2-.008),(0,t/2-.01,0),m.N*.05,.012)
    if w>1.6:boite(B['bois'],c*.6,m.P(u,v+h/2,-E+.09),m.U*.035,(0,h/2-.02,0),m.N*.05,.01)
    for y in(.2,.5,.76) if clous else(.24,.7):
        boite(B['bois'],FER,m.P(u,v+(h-r*.5)*y,-E+.115),m.U*(r-.05),(0,.055 if w<1.6 else .075,0),m.N*.018,.008)
        for i in range(n if clous else 0):boite(P,hx(0xd7a550),m.P(u-r+(i+.5)*w/n,v+(h-r*.5)*y,-E+.145),m.U*.032,(0,.032,0),m.N*.025,.02)
    if poignee:
        for s in((-1,1) if w>1.6 else(1,)):tour(P,m.P(u+s*(.2 if w>1.6 else w*.3),v+h*.38,-E+.16),[(.0,-.07),(.055,-.05),(.07,0),(.055,.05),(0,.07)],hx(0xe0ac4e),10)
    m.cadre(P,a,.24,0,.13,CLAIR*.97,bas=False)
def ecu(m,u,v,s,sentinelles=False,d=.12):
    """Écusson bordé d'or, comme sur la manche des Sentinelles. Sans motif tant que les autres emblèmes ne sont pas connus."""
    f=[(-.42,.46),(-.2,.52),(.2,.52),(.42,.46),(.4,-.2),(0,-.55),(-.4,-.2)][::-1]
    q=[(u+x*s*1.2,v+y*s*1.17) for x,y in f];i=[(u+x*s,v+y*s) for x,y in f]
    m.plaque(B['bois'],q,[],OR,d);m.tranche(B['bois'],q,0,d,OR*.8,1);m.plaque(B['bois'],i,[],NUIT if sentinelles else hx(0x35425f),d+.012)
    if sentinelles:
        g=[(-.16+x*.13,-.03+y*.27) for x,y in [(0,1.05)]+[(np.sin(t)*1.,-.35-.62*np.cos(t)) for t in np.linspace(2.2,-2.2,15)]]
        m.plaque(B['bois'],[(u+x*s,v+y*s) for x,y in g][::-1],[],TURQ,d+.03);m.tranche(B['bois'],[(u+x*s,v+y*s) for x,y in g],d,d+.03,TURQ*.8,1)
        t=np.array([.17,.42])*s;l=np.hypot(*t);boite(B['bois'],OR*1.05,m.P(u+.13*s,v,d+.025),(m.U*t[0]+np.array([0,t[1],0]))*.52,(m.U*-t[1]+np.array([0,t[0],0]))/l*.034*s,m.N*.02,.008)
def meurtriere(m,u,v,h=.95,w=.2):
    q=[(u-w/2,v),(u+w/2,v),(u+w/2,v+h),(u-w/2,v+h)];m.t.append(q);m.tranche(B['murs'],q,0,-.25,MUR_*.55);m.plaque(B['bois'],q,[],hx(0x1c2130),-.25);m.cadre(P,q,.12,0,.07,CLAIR*.92)
def barreaux(m,u,w,v,h):
    for k in(-.3,0,.3):boite(B['bois'],FER,m.P(u+k*w,v+h/2-.03,-.06),m.U*.018,(0,h/2-.08*abs(k)*3,0),m.N*.018,.006)
    boite(B['bois'],FER,m.P(u,v+h*.45,-.06),m.U*w/2,(0,.02,0),m.N*.02,.006)
rect=lambda a,b,c,d:[(a,c),(b,c),(b,d),(a,d)]
def banniere(m,x,y,l,h,entiere=True):
    boite(B['bois'],CHENE,m.P(x,y+.06,.2),m.U*(l/2+.14),(0,.035,0),m.N*.035,.012)
    for s in(-1,1):boite(P,OR,m.P(x+s*(l/2+.16),y+.06,.2),m.U*.05,(0,.055,0),m.N*.055,.02);boite(B['bois'],FER,m.P(x+s*l*.4,y+.06,.1),m.U*.02,(0,.02,0),m.N*.1,.006)
    if not entiere:return
    n=4 if LITE else 14;k=5 if LITE else 10;e=lambda i,j:m.P(x-l/2+l*i/k,y-h*j/n-(.32*(1-abs(2*i/k-1)) if j==n else 0),.2+.045*np.sin(i/k*7+j*.25)*j/n)
    for i in range(k):
        for j in range(n):c=OR if i in(0,k-1) or j==n-1 else hx(0x2f6fc0);T.face([e(i,j),e(i+1,j),e(i+1,j+1),e(i,j+1)],c*(.95+.08*np.sin(i/k*7)),m.N);T.face([e(i,j)-m.N*.02,e(i+1,j)-m.N*.02,e(i+1,j+1)-m.N*.02,e(i,j+1)-m.N*.02],c*.7,-m.N)
# ---- corps central
av=Mur((0,0,Z1),(1,0,0),(0,0,1));PW,PH=2.5,3.1;tr=[(0,PW,.03,PH)]
porte(av,0,PW,.03,PH,CHENE)
for x in(-3.3,3.3):av.fenetre(x,.8,1.25,1.15);barreaux(av,x,.8,1.25,1.15);tr.append((x,.8,1.25,1.15))
for x in(-3.45,3.45):av.fenetre(x,.85,3.85,1.3,False)
av.fin(rect(-X0,X0,0,HM),c=MUR_);blocs(av,-X0,X0,0,3.4,tr)
boite(P,CLAIR,(0,3.47,Z1+.08),(X0,0,0),(0,.09,0),(0,0,.12),.03)
ar=Mur((0,0,Z0),(-1,0,0),(0,0,-1));tr=[]
for x in(-4.6,-1.6,1.6,4.6):
    ar.fenetre(x,.8,1.3,1.1);barreaux(ar,x,.8,1.3,1.1);ar.fenetre(x,.85,3.85,1.3,False);tr.append((x,.8,1.3,1.1))
ar.fin(rect(-BX,BX,0,HM),c=MUR_);blocs(ar,-BX,BX,0,1.2,tr);boite(P,CLAIR,(0,3.47,Z0-.05),(BX+.05,0,0),(0,.08,0),(0,0,.08),.03)
for s in(-1,1):
    m=Mur((s*BX,0,(Z0+Z1)/2),(0,0,-s),(s,0,0));u0=s*1.75;m.fenetre(u0,.85,3.75,1.3,False)
    zf=s*((Z0+Z1)/2-ZF);m.fin([(-3,0),(3,0),(3,HM),(zf,YF-.1),(-3,HM)],c=MUR_);a,b=sorted((s*-.6,s*3.));blocs(m,a,b,0,1.2)
    for k in range(14):l,w=(.42,.22) if k%2 else(.22,.42);boite(P,CLAIR*rng.uniform(.84,1.),(s*(BX-l+.07),.2+k*.4,Z0+w-.07),(l,0,0),(0,.19,0),(0,0,w),.035)
# ---- toit du corps
O=.5
for s,zb in((1,Z1),(-1,Z0)):
    p=(YF-HM)/abs(zb-ZF);z=zb+s*O;y=HM-O*p+.12;versant((-BX-.4,YF+.12,ZF),(BX+.4,YF+.12,ZF),(BX+.4,y,z),(-BX-.4,y,z),9,.44,.06)
    for q in(-1,1):
        a=np.array([q*(BX+.42),YF+.06,ZF]);b=np.array([q*(BX+.42),y-.06,z]);d=(b-a)/np.linalg.norm(b-a);w=np.cross([1,0,0],d);w=w if w[1]>0 else -w;boite(B['bois'],CHENE,(a+b)/2,(b-a)/2,w*.13,(.045,0,0),.02)
arete((-BX-.42,YF+.17,ZF),(BX+.42,YF+.17,ZF),26,l=.14)
for x in np.linspace(-X0+.3,X0-.3,13):boite(B['bois'],CHENE*rng.uniform(.9,1.1),(x,HM-.12,Z1+.2),(.06,0,0),(0,.07,0),(0,0,.24),.015)
# cheminée
for k in range(9):boite(P,GRIS*rng.uniform(.8,1.),(2.6,6.7+k*.3,-1.9),(.42,0,0),(0,.142,0),(0,0,.36),.04)
boite(P,CLAIR,(2.6,9.32,-1.9),(.5,0,0),(0,.08,0),(0,0,.44),.03)
# ---- tours
def fut(s,H,quoi):
    cx=s*(X0+X1)/2;cz=(T0+T1)/2;l=(X1-X0)/2;F={}
    for n,(o,U,N) in dict(av=((cx,0,T1),(1,0,0),(0,0,1)),ar=((cx,0,T0),(-1,0,0),(0,0,-1)),d=((cx+l,0,cz),(0,0,-1),(1,0,0)),g=((cx-l,0,cz),(0,0,1),(-1,0,0))).items():
        m=Mur(o,U,N);F[n]=m;tr=[]
        dehors=(n=='d')==(s>0) and n in'dg'
        if n=='av':
            w,h=(1.05,2.1);tr=[(0,w,.03,h)]
            if quoi=='eclaireurs':porte(m,0,w,.03,h,hx(0x8a5a34),clous=False);m.fenetre(0,.7,4.7,1.25);tr.append((0,.7,4.7,1.25));m.fenetre(0,.7,7.15,1.25);tr.append((0,.7,7.15,1.25))
            else:porte(m,0,w,.03,h,SOMBRE,poignee=False);meurtriere(m,-.6,4.9);meurtriere(m,.6,4.9);tr+=[(x,.3,4.8,1.15) for x in(-.6,.6)]
        elif dehors:
            if quoi=='eclaireurs':
                for v in(2.6,5.9):m.fenetre(0,.7,v,1.25);tr.append((0,.7,v,1.25))
            else:
                for v in(2.4,5.4):meurtriere(m,0,v);tr.append((0,.3,v-.1,1.15))
        elif n=='ar' and quoi=='eclaireurs':m.fenetre(-s*.0,.7,7.4,1.1);tr.append((0,.7,7.4,1.1))
        m.fin(rect(-l,l,0,H),c=MUR_*.95);y0=0 if n=='av' or dehors else(0 if n=='ar' else 6.)
        blocs(m,-l+.02,l-.02,0 if n!='g' and n!='d' or dehors else 5.4,H,tr,.44,(.6,1.1),GRIS if quoi=='eclaireurs' else GRIS*.86)
    for x in(-1,1):
        for z in(-1,1):
            for k in range(int(H/.44)):a,b=(.36,.2) if k%2 else(.2,.36);boite(P,CLAIR*rng.uniform(.84,1.)*(1 if quoi=='eclaireurs' else .88),(cx+x*(l+.1-a),.22+k*.44,cz+z*(l+.1-b)),(a,0,0),(0,.21,0),(0,0,b),.035)
    for y in(3.47,):boite(P,CLAIR,(cx,y,cz),(l+.14,0,0),(0,.09,0),(0,0,l+.14),.03)
    for k in range(4):     # corbeaux sous la plate-forme
        t=-l+.35+k*(2*l-.7)/3
        for o in((t,l+.14),(t,-l-.14),(l+.14,t),(-l-.14,t)):boite(P,CLAIR*.92,(cx+o[0],H-.2,cz+o[1]),(.13,0,0),(0,.2,0),(0,0,.13),.03)
    boite(P,CLAIR,(cx,H+.1,cz),(l+.3,0,0),(0,.12,0),(0,0,l+.3),.04)
    return cx,cz,l,F
cx,cz,l,F=fut(-1,HG,'eclaireurs');ecu(F['av'],0,3.0,.72);H=HG+.22
# belvédère ouvert, longue-vue et pigeonnier
for x in(-1,1):
    for z in(-1,1):boite(B['bois'],CHENE,(cx+x*(l+.05),H+.95,cz+z*(l+.05)),(.11,0,0),(0,.95,0),(0,0,.11),.025)
    for y in(.42,.86):boite(B['bois'],CHENE,(cx+x*(l+.05),H+y,cz),(.05,0,0),(0,.045,0),(0,0,l),.015);boite(B['bois'],CHENE,(cx,H+y,cz+x*(l+.05)),(l,0,0),(0,.045,0),(0,0,.05),.015)
    boite(B['bois'],CHENE,(cx+x*(l+.05),H+1.86,cz),(.1,0,0),(0,.1,0),(0,0,l+.2),.02);boite(B['bois'],CHENE,(cx,H+1.86,cz+x*(l+.05)),(l+.2,0,0),(0,.1,0),(0,0,.1),.02)
q=l+.6;y=H+1.86;so=np.array([cx,H+4.1,cz]);C_=[np.array([cx+a*q,y,cz+b*q]) for a,b in((-1,1),(1,1),(1,-1),(-1,-1))]
for i in range(4):versant(so,so,C_[(i+1)%4],C_[i],8,.44,.06);arete(so-[0,.02,0],C_[i]+[0,.06,0],9,l=.09)
tour(P,so-[0,.1,0],[(.14,0),(.1,.15),(.05,.3),(.1,.42),(.05,.55),(0,1.)],OR,10)
o=np.array([cx+.55,H+1.05,cz+l-.15]);d=np.array([.35,.12,1.]);d/=np.linalg.norm(d);u=np.cross(d,[0,1,0]);u/=np.linalg.norm(u);w=np.cross(u,d)
for t,r in((-.3,.05),(.1,.065),(.5,.085)):boite(P,hx(0xd9a146),o+d*t,d*.23,u*r,w*r,.03)
boite(B['bois'],CHENE,o-[0,.5,0],(.035,0,0),(0,.5,0),(0,0,.035),.01)
boite(B['lueur'],hx(0xffd98a),(cx,H+1.42,cz),(.11,0,0),(0,.15,0),(0,0,.11),.02);boite(B['bois'],FER,(cx,H+1.6,cz),(.15,0,0),(0,.03,0),(0,0,.15),.01)
cx,cz,l,F=fut(1,HD,'speciales');ecu(F['av'],0,3.0,.72);H=HD+.22
for k in range(4):
    t=-l-.14+k*(2*l+.28)/3
    for x,z in((t,l+.14),(t,-l-.14),(l+.14,t),(-l-.14,t)):
        boite(P,GRIS*rng.uniform(.8,.95),(cx+x,H+.55,cz+z),(.3,0,0) if abs(z)>l and k in(1,2) and abs(x)<l else(.17,0,0),(0,.55,0),(0,0,.3) if abs(x)>l and k in(1,2) and abs(z)<l else(0,0,.17),.04)
for s in(-1,1):boite(P,GRIS*.85,(cx+s*(l+.14),H+.22,cz),(.14,0,0),(0,.22,0),(0,0,l+.1),.03);boite(P,GRIS*.85,(cx,H+.22,cz+s*(l+.14)),(l+.1,0,0),(0,.22,0),(0,0,.14),.03)
# ---- façade : grand écusson, bannières, et la bannière qui manque
ecu(av,0,4.62,1.35,True);banniere(av,-1.95,5.35,.95,2.5);banniere(av,1.95,5.35,.95,2.5,False)
f=[(1.95+x*.475,5.32+y) for x,y in((-1,-2.45),(0,-2.75),(1,-2.45),(1,0),(-1,0))];f=[(x,max(y,3.57)) for x,y in f if y>0];f=[(1.475,3.57),(2.425,3.57),(2.425,5.32),(1.475,5.32)]
av.plaque(B['toit'],f,[],hx(0xf1e2c8),.012)     # le mur est resté clair dessous
g=[(1.475,5.36),(1.475,5.02),(1.58,5.13),(1.66,4.94),(1.76,5.2),(1.83,5.36)][::1];av.plaque(T,g,[],hx(0x2f6fc0),.2)     # lambeau resté accroché
for s in(-1,1):lanterne((s*1.72,2.35,Z1+.1),(0,0,1))
boite(P,CLAIR*.95,(0,.07,Z1+.45),(1.6,0,0),(0,.07,0),(0,0,.42),.04)
for s in(-1,1):boite(P,CLAIR*.9,(s*6.4,.06,T1+.3),(.75,0,0),(0,.06,0),(0,0,.28),.04)
# ---- cour d'entraînement
def mannequin(x,z,a):
    U=np.array([np.cos(a),0,np.sin(a)]);o=np.array([x,0,z]);tour(P,(x,0,z),[(.3,0),(.3,.1),(.0,.12)],GRIS,10);boite(B['bois'],CHENE,o+[0,.55,0],(.05,0,0),(0,.55,0),(0,0,.05),.015)
    tour(B['bois'],(x,.72,z),[(.0,0),(.17,.03),(.24,.3),(.25,.52),(.14,.66),(0,.68)],hx(0xd9b274),12);boite(B['bois'],CHENE,o+[0,1.17,0],U*.55,(0,.045,0),(0,0,.045),.015)
    tour(B['bois'],(x,1.37,z),[(0,0),(.12,.04),(.16,.17),(.11,.31),(0,.34)],hx(0xe2c088),12);tour(B['bois'],(x,.98,z),[(.24,0),(.262,.02),(.262,.09),(.25,.11)],hx(0x2f6fc0),12)
mannequin(-3.9,5.9,.3);mannequin(-2.35,6.25,-.2)
def cible(x,z):
    m=Mur((x,0,z),(1,0,0),(0,0,1))
    for s in(-1,1):boite(B['bois'],CHENE,(x+s*.42,.75,z-.12),(.04+s*.0,0,0),(s*-.12,.78,0),(0,0,.04),.012)
    boite(B['bois'],CHENE,(x,.7,z-.45),(.035,0,0),(0,.72,.3),(0,.02,-.03),.01)
    for k,(r,c) in enumerate(((.55,0xf3e6cc),(.41,0x2f6fc0),(.27,0xf3e6cc),(.13,0xd9a146))):
        q=rond(0,1.05,r,24);m.plaque(B['bois'],q,[],hx(c),.02+.012*k)
        if not k:m.tranche(B['bois'],q,-.1,.02,hx(0xc79a5e),1);m.plaque(B['bois'],q,[],hx(0xc79a5e),-.1)
cible(3.1,6.1)
# râtelier contre le mur : bâtons et boucliers
for s in(-1,1):boite(B['bois'],CHENE,(-3.3+s*.95,.6,Z1+.42),(.05,0,0),(0,.6,0),(0,0,.05),.015)
for y in(.42,1.05):boite(B['bois'],CHENE,(-3.3,y,Z1+.42),(1.,0,0),(0,.04,0),(0,0,.05),.012)
for k in range(5):x=-3.95+k*.32;boite(B['bois'],hx(0xb98350),(x,.95,Z1+.5-.05),(.022,0,0),(0,.95,-.12),(0,0,.022),.008);boite(P,TURQ if k%2 else OR,(x,1.95,Z1+.32),(.04,0,0),(0,.1,0),(0,0,.04),.03)
caisse(4.1,3.2,.34,.15);caisse(4.15,3.95,.28,-.2);tonneau(3.4,3.15,.95)
for x,q in((-1.95,'boule'),(1.95,'boule')):pot(x,3.35,.9,q)
# muret bas de part et d'autre, ouvert au milieu
for s in(-1,1):
    m=Mur((s*7.9,0,5.1),(0,0,-s),(s,0,0));blocs(m,-1.8,1.8,0,.75,(),.37,(.5,.8));boite(P,CLAIR,(s*7.92,.8,5.1),(.2,0,0),(0,.06,0),(0,0,1.9),.03);boite(P,GRIS*.8,(s*7.84,.37,5.1),(.1,0,0),(0,.37,0),(0,0,1.8),.02)
    for z in(3.45,6.95):boite(P,CLAIR*.95,(s*7.9,.5,z),(.24,0,0),(0,.5,0),(0,0,.24),.05);tour(P,(s*7.9,1.,z),[(.2,0),(.22,.12),(.12,.28),(0,.32)],CLAIR,12)
finir('caserne',[[-BX,Z0,2*BX,Z1-Z0,6.5],[-X1,T0,X1-X0,T1-T0,9.4],[X0,T0,X1-X0,T1-T0,8.2],[-8.1,3.2,.4,4.,1.],[7.7,3.2,.4,4.,1.],[-4.2,5.6,.6,.6,1.7],[-2.65,5.95,.6,.6,1.7],[2.55,5.6,1.1,.6,1.5],[-4.3,2.5,2.,.7,1.2],[3.1,2.8,1.4,1.5,.8]],[-8.6,-.2,-4.3,17.2,15.2,11.8],4.1,seuil=30)
