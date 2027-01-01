# La caserne en triangle : trois ailes autour d'une cour, une entrée semblable par corps.
# Forces spéciales côté rue, éclaireurs à droite, Sentinelles à gauche. Vus du ciel, les trois côtés sont les trois traits des emblèmes.
from atelier import *
import atelier
from shapely.geometry import Polygon,box
atelier.FIN=.085;atelier.GRAIN=2.4
GRIS=hx(0xd9cebd);MUR_=hx(0xf3e6cf)*1.14;NUIT=hx(0x1b2c4e);OR=hx(0xe9b75c);TURQ=hx(0x35b5bd);CHENE=hx(0x7d4a2b)
R,I=6.5,3.4;M=(R+I)/2;H=4.7;HF=6.25;C3=np.sqrt(3);PL,PD=2.2,.6     # rayons dehors, dedans, faîte ; murs, faîte ; pavillon
def pierre_(m,u,y,l,h,d,c,e=.03):
    """Pierre vue de face : pas de dos, bien plus légère qu'une boîte."""
    p=lambda x,z,k:m.P(u+x,y+z,k);S=((-1,-1),(1,-1),(1,1),(-1,1));A=[p(x*(l-e),z*(h-e),d) for x,z in S];B_=[p(x*l,z*h,d-e) for x,z in S]
    P.face(A,c,m.N);n=[(0,-1),(1,0),(0,1),(-1,0)]
    for i in range(4):
        j=(i+1)%4;q=m.U*n[i][0]+np.array([0,n[i][1],0]);w=q+m.N;P.face([B_[i],B_[j],A[j],A[i]],c*1.1,w/np.linalg.norm(w))
        if not LITE:P.face([p(S[i][0]*l,S[i][1]*h,-.02),p(S[j][0]*l,S[j][1]*h,-.02),B_[j],B_[i]],c*.8,q)
def blocs(m,a,b,y0,y1,trous=(),h=.4,larg=(.5,.95),c=GRIS):
    """Rangs de pierres de taille, qui s'arrêtent au bord des ouvertures (u, largeur, bas, hauteur)."""
    if LITE:pierre_(m,(a+b)/2,(y0+y1)/2,(b-a)/2,(y1-y0)/2,.09,c*.92);return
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
EMB=__import__('json').load(open(ICI+'emblemes.json'));IVOIRE=hx(0xfdf7ea);ENCRE=hx(0x00125a);EAU=hx(0x04bbb9)
def embleme(quoi,place,n,b,e=0.):
    """Emblème dessiné par Pierre, calqué sur son image. place(x,y,hauteur) donne le point dans le décor."""
    for k,c in(('goutte',EAU),('trait',ENCRE)):
        L=[r['p'] for r in EMB[quoi][k]];ext=[r['p'] for r in EMB[quoi][k] if not r['trou']];tr=[r['p'] for r in EMB[quoi][k] if r['trou']]
        for x in ext:
            R_=[x]+(tr if len(ext)==1 else []);p=np.concatenate([np.array(r) for r in R_]);F_=ec.triangulate_float64(p,np.cumsum([len(r) for r in R_]).astype(np.uint32)).reshape(-1,3);b.face([place(x_,y_) for x_,y_ in p],c,n,F_)
def ecu(m,u,v,s,quoi,d=.2):
    """Écusson ivoire bordé de bleu nuit et d'or."""
    f=[(-.58,.56),(-.3,.62),(.3,.62),(.58,.56),(.56,-.28),(0,-.74),(-.56,-.28)][::-1]
    q=[(u+x*s*1.16,v+y*s*1.14) for x,y in f];i=[(u+x*s,v+y*s) for x,y in f];B_=T
    m.plaque(B_,q,[],OR,d);m.tranche(B_,q,0,d,OR*.8,1);m.plaque(B_,i,[],IVOIRE,d+.012)
    embleme(quoi,lambda x,y:m.P(u+x*s*1.02,v+.02*s+y*s*1.02,d+.03),m.N,B_)
def banniere(m,x,y,l,h,entiere=True):
    boite(B['bois'],CHENE,m.P(x,y+.06,.2),m.U*(l/2+.14),(0,.035,0),m.N*.035,.012)
    for s in(-1,1):boite(P,OR,m.P(x+s*(l/2+.16),y+.06,.2),m.U*.05,(0,.055,0),m.N*.055,.02);boite(B['bois'],FER,m.P(x+s*l*.4,y+.06,.1),m.U*.02,(0,.02,0),m.N*.1,.006)
    if not entiere:return
    n=4 if LITE else 14;k=5 if LITE else 10;e=lambda i,j:m.P(x-l/2+l*i/k,y-h*j/n-(.32*(1-abs(2*i/k-1)) if j==n else 0),.2+.045*np.sin(i/k*7+j*.25)*j/n)
    for i in range(k):
        for j in range(n):c=OR if i in(0,k-1) or j==n-1 else hx(0x2f6fc0);T.face([e(i,j),e(i+1,j),e(i+1,j+1),e(i,j+1)],c*(.95+.08*np.sin(i/k*7)),m.N);T.face([e(i,j)-m.N*.02,e(i+1,j)-m.N*.02,e(i+1,j+1)-m.N*.02,e(i,j+1)-m.N*.02],c*.7,-m.N)

def fenetre_(m,u,v,w=.62,h=1.12):
    """Petite fenêtre rectangulaire, toutes pareilles."""
    q=[(u-w/2,v),(u+w/2,v),(u+w/2,v+h),(u-w/2,v+h)]
    if LITE:P.face([m.P(u+a*(w/2+.12),v+h/2+b*(h/2+.12),.03) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))],CLAIR,m.N);B['verre'].face([m.P(*x,.05) for x in q],[hx(0x35606e)]*2+[hx(0x8fc4c6)]*2,m.N);return
    m.t.append(q);m.tranche(B['murs'],q,0,-.18,MUR_*.75);r=[(u,v+h*.45)]+q+[q[0]];B['verre'].face([m.P(*x,-.18) for x in r],[w/2,h/4,1.],m.N,[[0,i,i+1] for i in range(1,5)],u=[(x[0]-u,x[1]-v) for x in r])
    m.cadre(P,q,.1,0,.05,CLAIR);boite(P,CLAIR*.95,m.P(u,v-.06,.07),m.U*(w/2+.14),(0,.05,0),m.N*.1,.015)
    boite(B['bois'],NUIT*1.3,m.P(u,v+h/2,-.14),m.U*.022,(0,h/2,0),m.N*.025,.006);boite(B['bois'],NUIT*1.3,m.P(u,v+h*.58,-.14),m.U*w/2,(0,.02,0),m.N*.025,.006)
rect=lambda a,b,c,d:[(a,c),(b,c),(b,d),(a,d)]
def pan_mur(m,a,b,pas,vide=0.):
    g,d=(a,b-vide) if a<0 else (a+vide,b);n=max(1,int((d-g-.5)/pas));x0=(g+d)/2-(n-1)*pas/2;tr=[]
    for i in range(n):
        for v in(1.15,3.05):fenetre_(m,x0+i*pas,v)
    m.fin(rect(a,b,0,H),c=MUR_);blocs(m,a,b,0,.85,h=.42)
    c=(a+b)/2;l=(b-a)/2;pierre_(m,c,2.62,l,.085,.12,CLAIR,.02);pierre_(m,c,H-.2,l,.17,.12,NUIT,.02);pierre_(m,c,H-.42,l,.05,.14,CLAIR,.015)
def guerite(o,U,N):
    o=np.array(o,float);l=.46
    for i in range(5):
        c=NUIT*1.15 if i%2 else hx(0xf6ecd8);y=.22+i*.42
        for a,b,t in((U*l,N*.04,-N*l),(N*l,U*.04,U*l),(N*l,U*.04,-U*l)):boite(B['bois'],c,o+t+[0,y,0],a,(0,.21,0),b,.008)
        for s in(-1,1):boite(B['bois'],c,o+N*l+U*s*.36+[0,y,0],U*.1,(0,.21,0),N*.04,.008)
    boite(B['bois'],NUIT,o+N*l+[0,2.02,0],U*.3,(0,.12,0),N*.04,.01);boite(P,GRIS,o+[0,.03,0],U*.56,(0,.03,0),N*.56,.02)
    t=o+[0,2.85,0];q=[o+U*a*.62+N*b*.62+[0,2.14,0] for a,b in((-1,1),(1,1),(1,-1),(-1,-1))]
    for i in range(4):
        n=np.cross(q[(i+1)%4]-q[i],t-q[i]);n/=np.linalg.norm(n);T.face([q[i],q[(i+1)%4],t],BLEU[i]*(.9+.05*i),n if n[1]>0 else -n);B['bois'].face([q[i]-[0,.0,0],q[(i+1)%4],o+[0,2.2,0]],CHENE,(0,-1,0))
    tour(P,t-[0,.06,0],[(.09,0),(.1,.08),(0,.2)],OR,8)
def cote(k,th,quoi,manque):
    N=np.array([np.sin(th),0,np.cos(th)]);U=np.array([np.cos(th),0,-np.sin(th)]);W=lambda u,y,d:U*u+N*d+np.array([0,y,0])
    Le,Li=C3*R,C3*I
    for s in(-1,1):pan_mur(Mur(N*R,U,N),*sorted((s*PL,s*Le)),1.5,2.1);pan_mur(Mur(N*I,-U,-N),*sorted((s*PL,s*Li)),1.35)
    # toit
    yh=HF;ye=H-.05;sg=lambda d:C3*d
    for d,n in((R+.45,5),(I-.38,5)):
        versant(W(-sg(M),yh,M),W(sg(M),yh,M),W(sg(d),ye,d),W(-sg(d),ye,d),n,.56,.06)
        boite(B['bois'],NUIT*1.1,W(0,ye-.04,d),U*sg(d),(0,.07,0),N*.03,.01)
    arete(W(-sg(M),yh+.05,M),W(sg(M),yh+.05,M),26,l=.13);a=W(sg(M),yh+.04,M)
    arete(a,W(sg(R+.45),ye+.06,R+.45),9,l=.11)
    # pavillon d'entrée, traversé par le passage
    d0,d1,hp=I-.25,R+PD,6.0;AW,AH=2.5,3.25
    for o,u_,n_,dehors in((N*d1,U,N,1),(N*d0,-U,-N,0)):
        m=Mur(o,u_,n_);a=arche(0,AW,.0,AH);m.t.append(a);m.fin([(-PL,0),(PL,0),(PL,hp),(0,hp+1.45),(-PL,hp)],c=CREME);m.cadre(P,a,.3,0,.14,CLAIR,bas=False);boite(P,CLAIR,m.P(0,AH+.17,.12),m.U*.17,(0,.3,0),m.N*.1,.03)
        for s in(-1,1):
            blocs(m,*sorted((s*(AW/2+.3),s*PL)),0,.85,h=.42)
            for j in range(12):w=.34 if j%2 else .24;boite(P,CLAIR*rng.uniform(.9,1.02),m.P(s*(PL-w+.04),1.08+j*.41,.03),m.U*w,(0,.195,0),m.N*.07,.025)
        boite(B['bois'],NUIT,m.P(0,hp-.12,.06),m.U*(PL+.12),(0,.15,0),m.N*.1,.02);boite(P,CLAIR,m.P(0,hp-.31,.06),m.U*(PL+.08),(0,.05,0),m.N*.12,.015)
        ecu(m,0,4.84,1.42 if dehors else 1.15,quoi)
        for s in(-1,1):
            p,q=m.P(s*(PL+.35),hp-.02,.3),m.P(0,hp+1.68,.3);e=(q-p)/np.linalg.norm(q-p);boite(B['bois'],NUIT,(p+q)/2,(q-p)/2,np.cross(e,m.N)*.13,m.N*.06,.02)
            lanterne(m.P(s*(AW/2+.52),2.35,.03),m.N)
    for s in(-1,1):
        for c,y0,y1,x,n in((CREME,0,hp,PL,s),(MUR_*.9,0,AH-AW/2,AW/2,-s)):
            m=Mur(N*(d0+d1)/2+U*s*x,N*(-n),U*n);m.fin(rect(-(d1-d0)/2,(d1-d0)/2,y0,y1),c=c)
        versant(W(0,hp+1.72,d1+.38),W(0,hp+1.72,d0-.35),W(s*(PL+.42),hp+.02,d0-.35),W(s*(PL+.42),hp+.02,d1+.38),5,.5,.06)
    arete(W(0,hp+1.78,d1+.4),W(0,hp+1.78,d0-.37),9,l=.13)
    an=np.linspace(0,np.pi,9);r=AW/2
    for i in range(8):
        f=lambda t,d:W(r*np.cos(t),AH-r+r*np.sin(t),d);g=lambda t:-(U*np.cos(t)+np.array([0,np.sin(t),0]));B['murs'].face([f(an[i],d0),f(an[i+1],d0),f(an[i+1],d1),f(an[i],d1)],MUR_*.85,[g(an[i]),g(an[i+1]),g(an[i+1]),g(an[i])])
    for u in np.linspace(-1.05,1.05,8):     # herse relevée
        y=AH-r+np.sqrt(r*r-u*u);boite(B['bois'],FER,W(u,(2.3+y)/2,d1-.45),U*.03,(0,(y-2.3)/2,0),N*.03,.008);boite(B['bois'],FER,W(u,2.24,d1-.45),U*.018,(0,.07,0),N*.018,.005)
    boite(B['bois'],FER,W(0,2.45,d1-.45),U*(r-.03),(0,.04,0),N*.04,.01)
    m=Mur(N*R,U,N)
    for s in(-1,1):
        if manque and s>0:
            m.plaque(T,rect(s*3.55-.45,s*3.55+.45,2.72,4.2),[],hx(0xf4e7cf),.018);banniere(m,s*3.55,4.22,.9,2.1,False);m.plaque(T,[(s*3.55-.45,4.24),(s*3.55-.45,3.9),(s*3.55-.34,4.0),(s*3.55-.26,3.82),(s*3.55-.16,4.08),(s*3.55-.1,4.24)],[],hx(0x2f6fc0),.2)
        else:banniere(m,s*3.55,4.22,.9,2.1)
        guerite(W(s*2.95,0,R+1.35),U,N)
        g=(s*(Le-.0+AW/2)/2+0,);a_=k
        L_=8.4-AW/2;solides.append([*(U*s*(AW/2+L_/2)+N*M)[[0,2]]-np.array([L_/2,(R-I)/2]),L_,R-I,H+1.,0,th])
        L_=Le-8.4;solides.append([*(U*s*(8.4+L_/2)+N*(R-.3))[[0,2]]-np.array([L_/2,.3]),L_,.6,H,0,th])
        L_=PL-AW/2;solides.append([*(U*s*(AW/2+L_/2)+N*(d0+d1)/2)[[0,2]]-np.array([L_/2,(d1-d0)/2]),L_,d1-d0,hp,0,th])
        solides.append([*W(s*2.95,0,R+1.35)[[0,2]]-np.array([.5,.5]),1.,1.,2.6,0,th])
    for i in range(7):     # dallage du passage
        for s in(-1,0,1):boite(P,hx(0xd8c8a8)*rng.uniform(.88,1.05),W(s*.84,.0,I-.1+i*.84),U*.405,(0,.04,0),N*.405,.02)
    o=U*C3*R+N*R;o=o*(1-.3/np.linalg.norm(o))     # pilier d'angle
    tour(P,o,[(.5,0),(.5,.8),(.38,.9),(.38,H-.45),(.48,H-.35),(.48,H-.05)],CLAIR*.97,12)
    o=U*C3*I+N*I;tour(P,o*.97,[(.3,0),(.3,.8),(.22,.9),(.22,H-.3)],CLAIR*.95,8)
solides=[]
for k,(th,e,q) in enumerate(((0,'speciales',True),(2*np.pi/3,'eclaireurs',False),(-2*np.pi/3,'sentinelles',False))):cote(k,th,e,q)
# ---- cour pavée, mât et drapeau
c=Polygon([(-C3*I,I),(C3*I,I),(0,-2*I)]).buffer(-.05);S_=.95
for j in range(-8,5):
    for i in range(-8,8):
        g=box((i+.5*(j%2))*S_+.02,j*S_+.02,(i+1+.5*(j%2))*S_-.02,(j+1)*S_-.02).intersection(c)
        if g.area>.02:q=list(g.exterior.coords)[:-1];P.face([(x,.035,z) for x,z in q],hx(0xd8c8a8)*rng.uniform(.86,1.05),(0,1,0))
P.face([(x,.012,z) for x,z in list(c.exterior.coords)[:-1]],hx(0x8d7c62),(0,1,0))
tour(P,(0,0,0),[(.95,0),(.95,.2),(.6,.2),(.6,.42),(.3,.46),(0,.46)],CLAIR,18)
tour(B['bois'],(0,.4,0),[(.1,0),(.075,4),(.05,8.2)],hx(0xe9dcc4),10);tour(P,(0,8.55,0),[(0,0),(.12,.05),(.15,.17),(.1,.28),(0,.32)],OR,12)
DL,DH=2.5,1.9;dr=lambda t,v:np.array([.07+DL*t,8.35-v*DH-.1*np.sin(t*5),.16*np.sin(t*7)*(t+.2)]);n=5 if LITE else 16     # drapeau des commandants
for i in range(n):
    for v0,v1,c_ in((0,.08,hx(0x2f6fc0)),(.08,.92,IVOIRE),(.92,1,hx(0x2f6fc0))):
        q=np.array([dr(i/n,v0),dr((i+1)/n,v0),dr((i+1)/n,v1),dr(i/n,v1)]);f=np.cross(q[1]-q[0],q[3]-q[0]);f/=np.linalg.norm(f);f=f if f[2]>0 else -f;T.face(q,c_,f);T.face(q-f*.012,c_*.96,-f)
for s in(1,-1):embleme('commandants',lambda x,y:dr(.5+s*x*1.5/DL,.47-y*1.5/DH)+[0,0,.03 if s>0 else -.045],(0,0,s),T)
solides.append([-.8,-.8,1.6,1.6,1.,0])
solides=[[float(x) for x in s] for s in solides]
finir('caserne',solides,[-12.4,-.2,-14.6,24.8,9.3,23.2],4.1,seuil=30,usure=.3,neuf=1.)
