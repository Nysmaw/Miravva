# La maison blanche à la treille (dessin A de Pierre). Maçonnerie en volumes fondus,
# puis lumière du soleil et creux calculés une fois pour toutes.
# Usage : python3 maison.py DOSSIER_TEMPORAIRE DOSSIER_VILLE_MAISON_A [a|longue|miroir|terrasse]
# Dépendances : numpy scipy scikit-image trimesh embreex fast-simplification shapely pillow
import sys,math,numpy as np,trimesh
from scipy.ndimage import map_coordinates,gaussian_filter
from skimage.measure import marching_cubes
import fast_simplification
from shapely.geometry import Polygon,box
from PIL import Image,ImageDraw,ImageFilter
TMP,SORTIE=sys.argv[1:3];NOM=(sys.argv+['a'])[3]
# Chaque maison est calculée pour son orientation : garder les mêmes angles dans ecluses.gd.
MAISONS={
 'a':dict(angle=-88,x=(-2.75,2.5),porte=-.58,fen=[1.28],banc=1.42,treille=True,dos=[-1.45,1.2]),
 'longue':dict(angle=-150,x=(-3.45,2.95),porte=-.25,fen=[-2.05,1.55],banc=-2.05,dos=[-2.,0,2.],cheminee=(1.7,-.75),grimpant=(.62,.85),jarres=[(2.55,.42,.95),(1.72,.3,.6)]),
 'miroir':dict(angle=-146,x=(-2.45,1.85),porte=-.62,fen=[.98],treille=True,miroir=True,dos=[-.3],jarres=[(.72,.29,.56),(1.42,.36,.78)],cheminee=(.9,.8)),
 'terrasse':dict(angle=-168,x=(-2.6,2.1),porte=.85,fen=[-1.1],banc=-1.1,annexe=(3.25,1.25),dos=[-.9,.9],grimpant=(1.75,.5),jarres=[(1.9,.3,.62)])}
C=MAISONS[NOM];DECALE=sorted(MAISONS).index(NOM)
R=np.random.default_rng(1608+DECALE);A=np.array
ANGLE=math.radians(C['angle'])
s0=A([-1.,1.45,-.55]);c,s=math.cos(ANGLE),math.sin(ANGLE)  # soleil du pays de l'eau
SOLEIL=A([c*s0[0]-s*s0[2],s0[1],s*s0[0]+c*s0[2]]);SOLEIL/=np.linalg.norm(SOLEIL);SX=-1. if C.get('miroir') else 1.;SOLEIL[0]*=SX
X0,X1=C['x'];Z0=1.6
EAVE,FAITE=2.86,3.68;P=(FAITE-EAVE)/Z0
SEUIL=.32
PORTE=(C['porte'],.52,2.1);FENS=[(x,1.52,.38,.47) for x in C['fen']]   # x, demi-largeur, hauteur ; x, y, demi-l, demi-h
unit=lambda v:v/np.linalg.norm(v)
hx=lambda h:A([int(h[i:i+2],16)/255 for i in(0,2,4)])
# --- maçonnerie -------------------------------------------------------------
V=.032
ax=[np.arange(a,b,V) for a,b in((X0-.35,(C['annexe'][0]+C['annexe'][1] if 'annexe' in C else X1)+.45),(-.65,3.95 if 'cheminee' not in C else 4.75),(-2.05,2.75))]
gx,gy,gz=np.meshgrid(*ax,indexing='ij')
def bruit(ech,graine):
    n=np.random.default_rng(graine).normal(size=gx.shape).astype(np.float32);n=gaussian_filter(n,ech/V);return n/n.std()
def boite(c,d,r=.06,x=gx,y=gy,z=gz):
    q=[np.abs(v-a)-b+r for v,a,b in zip((x,y,z),c,d)]
    return np.sqrt(sum(np.maximum(k,0)**2 for k in q))+np.minimum(np.maximum.reduce(q),0)-r
def union(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def creuse(a,b,k):h=np.clip(.5-.5*(a+b)/k,0,1);return a+(-b-a)*h+k*h*(1-h)
def rect2(u,v,a,b,r=.03):
    p,q=np.abs(u)-a+r,np.abs(v)-b+r;return np.hypot(np.maximum(p,0),np.maximum(q,0))+np.minimum(np.maximum(p,q),0)-r
def arche(u,v,l,h):
    d=np.maximum(np.abs(u)-l,-v);return np.where(v>h-l,np.hypot(u,v-(h-l))-l,d)
fruit=.05*(1-np.clip(gy/2.6,0,1))**1.6
corps=boite(((X0+X1)/2,1.9,0),((X1-X0)/2,2.1,Z0),.11)-fruit
toitc=(gy-(FAITE-P*np.abs(gz)))/math.hypot(1,P)
m=creuse(corps,-toitc,.05)
# trois marches fondues dans le mur
m=union(m,boite((PORTE[0],.0,Z0+.33),(.76,.17,.36),.07),.06)
m=union(m,boite((PORTE[0],.0,Z0+.15),(.68,SEUIL,.3),.07),.05)
# banc maçonné, avec sa niche
if C.get('banc') is not None:
  B=C['banc'];banc=boite((B,.22,Z0+.27),(.98,.36,.35),.085)
  banc=creuse(banc,boite((B,.13,Z0+.62),(.68,.25,.36),.05),.06)
  m=union(m,banc,.07)
HA_=2.35
if 'annexe' in C:                         # petite pièce basse à toit plat, avec son muret
  ca,la=C['annexe'];an=boite((ca,.9,-.3),(la,HA_+.3-.9,1.12),.1);an=creuse(an,boite((ca,HA_+.6,-.3),(la-.2,.55,.92),.05),.05);m=union(m,an,.07)
if 'cheminee' in C:
  cx,cz=C['cheminee'];m=union(m,boite((cx,3.5,cz),(.27,.95,.25),.06),.05);m=union(m,boite((cx,4.42,cz),(.34,.07,.32),.05),.03)
# percements : un ébrasement large puis le tableau
def percer(m,d2,d1,zf,prof,sens,axe):
    a=(axe-zf)*sens
    return creuse(creuse(m,np.maximum(d2,-.10-a),.07),np.maximum(d1,-prof-a),.045)
pv=gy-SEUIL
m=percer(m,arche(gx-PORTE[0],pv+.0,PORTE[1]+.09,PORTE[2]+.09),arche(gx-PORTE[0],pv,PORTE[1],PORTE[2]),Z0,.3,1,gz)
for FEN in FENS:m=percer(m,rect2(gx-FEN[0],gy-FEN[1]-.03,FEN[2]+.12,FEN[3]+.13),rect2(gx-FEN[0],gy-FEN[1],FEN[2],FEN[3]),Z0,.28,1,gz)
COTE=(-.25,1.62,.2,.42)
if 'annexe' not in C:m=percer(m,rect2(gz-COTE[0],gy-COTE[1],COTE[2]+.07,COTE[3]+.07),rect2(gz-COTE[0],gy-COTE[1],COTE[2],COTE[3]),X1,.26,1,gx)
m=percer(m,rect2(gz-.1,gy-1.6,.35,.5),rect2(gz-.1,gy-1.6,.27,.42),X0,.26,-1,gx)
DOS=[(x,1.52,.36,.45) for x in C['dos']]
if 'annexe' in C:AF=(ca,1.35,.3,.36);m=percer(m,rect2(gx-ca,gy-1.38,.41,.47),rect2(gx-ca,gy-1.35,.3,.36),.82,.26,1,gz)
for x,y,a,b in DOS:m=percer(m,rect2(gx-x,gy-y-.03,a+.1,b+.11),rect2(gx-x,gy-y,a,b),-Z0,.26,-1,gz)
# appuis débordants, à peine plus clairs que le mur
for x,y,a,b,z in[(*w,Z0) for w in FENS]+[(*w,-Z0) for w in DOS]+([(*AF,.82)] if 'annexe' in C else []):m=union(m,boite((x,y-b-.05,z),(a+.15,.045,.07),.035),.03)
m+=.019*bruit(.42,1)+.0055*bruit(.11,2)
m=np.maximum(m,-.6-gy)
v,f,_,_=marching_cubes(m,0,spacing=(V,)*3);v=v+[a[0] for a in ax]
f=f[:,::-1] if trimesh.Trimesh(v,f,process=False).volume<0 else f
g=np.gradient(gaussian_filter(m,.6),V)
def murs(cible):
    w,t=fast_simplification.simplify(v.astype(np.float32),f.astype(np.int32),target_count=cible,agg=3)
    q=((w-[a[0] for a in ax])/V).T;n=np.stack([map_coordinates(k,q,order=1,mode='nearest') for k in g],1);return w.astype(float),t,n/np.linalg.norm(n,axis=1)[:,None]
LOINTAIN=murs(4500);MUR=murs(40000 if NOM=='a' else 32000)
# --- pièces, en version de près puis de loin ------------------------------------
def pieces(FIN):
  global R
  R=np.random.default_rng(1608+DECALE)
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
      poly=poly.buffer(0);pts=A(poly.exterior.coords)[:-1]
      if not poly.exterior.is_ccw:pts=pts[::-1]
      c0=pts.mean(0);r=A([p+(c0-p)*min(.45,ch*1.4/max(.001,np.linalg.norm(c0-p))) for p in pts])
      W=lambda p,z:o+ux*p[0]+uy*p[1]+uz*z
      if not FIN:
          if ep<.02:return
          for i in range(1,len(pts)-1):tri(W(pts[0],ep),W(pts[i],ep),W(pts[i+1],ep),col,mat)
          return
      t=R.uniform(0,9);U=(lambda p:[p[0]+t,p[1]+t*.7]) if fil else (lambda p:[p[1]+t,p[0]+t])
      for i in range(len(pts)):
          j=(i+1)%len(pts)
          quad(W(pts[i],0),W(pts[j],0),W(pts[j],ep-ch),W(pts[i],ep-ch),col*.92,mat,[U(pts[i]),U(pts[j]),U(pts[j]),U(pts[i])])
          quad(W(pts[i],ep-ch),W(pts[j],ep-ch),W(r[j],ep),W(r[i],ep),np.minimum(1,col*1.17),mat,[U(pts[i]),U(pts[j]),U(r[j]),U(r[i])])
          tri(W(c0,ep),W(r[i],ep),W(r[j],ep),col,mat,[U(c0),U(r[i]),U(r[j])])
  def tube(pts,rs,col,mat=BOIS,n=8,noeud=.0,bouts=True):
      pts=[A(p,float) for p in pts];rs=rs if np.ndim(rs) else [rs]*len(pts)
      if not FIN:
          if max(rs)<.03:return
          k_=sorted({0,len(pts)//3,2*len(pts)//3,len(pts)-1});pts=[pts[i] for i in k_];rs=[rs[i] for i in k_];n=5;noeud=0;bouts=False
      an=[];l=0
      ref=None
      for i,p in enumerate(pts):
          d=unit(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)])
          ref=unit(np.cross(d,[0,0,1] if abs(d[2])<.8 else [1,0,0])) if ref is None else unit(ref-d*ref.dot(d))
          e=np.cross(d,ref);l+=np.linalg.norm(p-pts[i-1]) if i else 0
          an.append([(p+(ref*math.cos(t)+e*math.sin(t))*rs[i]*(1+noeud*R.normal()),ref*math.cos(t)+e*math.sin(t),[t*max(rs),l]) for t in np.linspace(0,math.tau,n+1)[:-1]])
          t=an[-1][0];an[-1].append((t[0],t[1],[math.tau*max(rs),l]))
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
  # tuiles canal : couvrantes et courants
  PAS=.285;nx=round((X1-X0+.3)/PAS);xa=(X0+X1)/2-nx*PAS/2
  LG=math.hypot(Z0+.3,(Z0+.3)*P);NR=4
  def tuile(o,d,u,w,L,r0,r1,col,K=7,ep=.022,h=.95):
      if not FIN:K=3
      # o : haut de la tuile ; d : pente ; u : travers ; w : dessus
      def sec(t,r):return [(o+d*L*t+u*math.cos(a)*r+w*math.sin(a)*r*h,unit(u*math.cos(a)+w*math.sin(a))) for a in np.linspace(math.pi,0,K+1)]
      a,b=sec(0,r0),sec(1,r1);i=sec(1,r1-ep);j=sec(.78,r1-ep*1.2);b2=sec(1.0,r1)
      for k in range(K):
          quad(a[k][0],b[k][0],b[k+1][0],a[k+1][0],col,TUILE,[[k/K,0],[k/K,1],[(k+1)/K,1],[(k+1)/K,0]],[a[k][1],b[k][1],b[k+1][1],a[k+1][1]])
          if not FIN:continue
          quad(b2[k][0],i[k][0],i[k+1][0],b2[k+1][0],np.minimum(1,col*1.25+.04),TUILE,[[k/K,1]]*4)
          quad(i[k][0],j[k][0],j[k+1][0],i[k+1][0],col*.33,TUILE,[[k/K,1]]*4)
  for sg in(1,-1):
      d=unit(A([0,-P,sg]));w=unit(A([0,1,sg*P]));u=X*sg
      o=A([0,FAITE+.045,0]);onde=lambda x,t:.016*math.sin(x*2.1+sg)+.012*math.sin(x*5.+t*4)
      for i in range(nx+1):
          x=xa+i*PAS
          for k in range(NR-1,-1,-1):
              L=LG/NR;p=o+X*(x+R.normal()*.006)+d*(k*L-.02+R.normal()*.007)+w*(.035+onde(x,k)+R.normal()*.004)
              dd=unit(d+X*R.normal()*.014+w*.05)
              tuile(p,dd,u,w,L*1.13,.117,.15,bleu(),8,.03)
      for i in range(nx):                        # courants, en creux sombres
          x=xa+(i+.5)*PAS;col=BLEUS[3]*.72
          for a,b,da,db in((-.15,-.05,.06,.0),(-.05,.05,.0,.0),(.05,.15,.0,.06)):
              q=[o+X*(x+e)+w*(h+.012)+d*t for e,h,t in((a,da,0),(a,da,LG-.03),(b,db,LG-.03),(b,db,0))]
              if sg<0:q=q[::-1]
              quad(*q,col,TUILE,[[.5,.3]]*4)
      # dessous du débord
      a=[o+X*x+w*-.025+d*t for x,t in((xa-.04,LG*.8),(xa+nx*PAS+.04,LG*.8),(xa+nx*PAS+.04,LG-.05),(xa-.04,LG-.05))]
      quad(*(a if sg<0 else a[::-1]),hx('8f4a2c'),TERRE)
  for i in range(13):                              # faîtage
      L=(nx*PAS+.24)/13;tuile(A([xa-.12+i*L,FAITE+.10+.012*math.sin(i*1.7),0]),unit(X+Y*.03),-Z,Y,L*1.12,.135,.165,bleu(),9,.03)
  # scellements blancs sous les rives
  MAT_BLANC=hx('fbf6ee')
  def contour(l,h=None):return box(l[0],l[1],l[2],l[3])
  # porte en planches
  xp,lp,hp=PORTE;zp=Z0-.235;o=A([xp,SEUIL+.012,zp])
  arc=Polygon([(-lp-.03,0),(lp+.03,0)]+[((lp+.03)*math.cos(t),hp-lp+(lp+.03)*math.sin(t)) for t in np.linspace(0,math.pi,25)])
  prisme(arc,o-Z*.05,X,Y,Z,.03,hx('0b1c48'),METAL,.002)
  for i in range(6):
      l=(2*lp+.02)/6;a=-lp-.01+i*l;pl=arc.intersection(box(a+.006,0.01,a+l-.006,3))
      prisme(pl,o+Z*(-.02+R.uniform(-.005,.005)),X,Y,Z,.055,BLEUS[i%3]*R.uniform(.95,1.05),BOIS,.011)
  for y in(.34,1.45):
      prisme(Polygon([(-lp+.02,y-.03),(lp*.35,y-.022),(lp*.45,y),(lp*.35,y+.022),(-lp+.02,y+.03)]),o+Z*.034,X,Y,Z,.016,hx('20264a'),METAL,.004)
      for k in range(4):prisme(Polygon([(-lp+.11+k*.16+.016*math.cos(t),y+.016*math.sin(t)) for t in np.linspace(0,math.tau,7)[:-1]]),o+Z*.05,X,Y,Z,.012,hx('3a4478'),METAL,.004)
  c0=o+A([lp*.56,.98,.05]);prisme(Polygon([(.038*math.cos(t),.05+.038*math.sin(t)) for t in np.linspace(0,math.tau,11)[:-1]]),c0-Z*.014,X,Y,Z,.02,hx('b98a3a'),METAL,.006)
  tube([c0+A([.062*math.sin(t),-.012+.062*math.cos(t),.018]) for t in np.linspace(0,math.tau,17)],.0105,hx('d9a548'),METAL,6,bouts=False)
  # fenêtres
  def fenetre(o,ux,uz,a,b,volets=0,pv=.55,prof=.2):
      o=A(o,float)-uz*prof
      prisme(box(-a-.02,-b-.02,a+.02,b+.02),o-uz*.03,ux,Y,uz,.02,hx('2c4270'),VERRE,.001)
      for l in((-a-.02,-b-.02,-a+.055,b+.02),(a-.055,-b-.02,a+.02,b+.02),(-a,-b-.02,a,-b+.06),(-a,b-.055,a,b+.02)):prisme(box(*l),o,ux,Y,uz,.06,BLEUS[1],BOIS,.01,l[2]-l[0]<l[3]-l[1])
      prisme(box(-.022,-b,.022,b),o+uz*.002,ux,Y,uz,.042,BLEUS[2],BOIS,.008)
      for y in((-b/3,b/3) if b>.4 else(0,)):prisme(box(-a,y-.018,a,y+.018),o+uz*.004,ux,Y,uz,.034,BLEUS[2],BOIS,.007,False)
      for sg in((-1,1) if volets else()):
          t=pv*.35;ox=o+uz*(prof+.045)+ux*sg*(a+.13);u=unit(ux*sg+uz*t*.35);z=unit(np.cross(u,Y))*sg
          uu=u*sg
          for i in range(4):
              l=.105;x0=(i*l if sg>0 else -(i+1)*l);prisme(box(x0+.004,-b-.07,x0+l-.004,b+.09),ox,uu,Y,z,.04,BLEUS[(i+1)%3]*R.uniform(.95,1.06),BOIS,.009)
          for y in(-b*.66,b*.7):
              x0,x1=sorted((.015*sg,.405*sg));prisme(box(x0,y-.04,x1,y+.04),ox+z*.04,uu,Y,z,.026,BLEUS[2],BOIS,.009,False)
          for y in(-b*.66,b*.7):tube([ox+Y*y-uu*sg*.035-z*.03,ox+Y*y+uu*sg*.06+z*.072],.012,hx('20264a'),METAL,6)
  for w in FENS:fenetre((w[0],w[1],Z0),X,Z,w[2],w[3],1)
  if 'annexe' in C:fenetre((AF[0],AF[1],.82),X,Z,AF[2],AF[3],0)
  else:fenetre((X1,COTE[1],COTE[0]),-Z,X,COTE[2],COTE[3])
  fenetre((X0,1.6,.1),Z,-X,.27,.42)
  for x,y,a,b in DOS:fenetre((x,y,-Z0),-X,-Z,a,b,1)
  # treille en bois brut
  SAR=[];BRUT=[hx(h) for h in('9c8160','86694a','a98e69','7a6044')]
  def rondin(a,b,r,col=None,n=9,k=9):
      # bois non équarri : légère courbe, nœuds, bouts clairs
      a,b=A(a,float),A(b,float);d=unit(b-a);l=np.linalg.norm(b-a);e=R.normal(size=3);e=unit(e-d*e.dot(d))*min(.035,l*.018);ph=R.uniform(0,3)
      t=np.linspace(0,1,k+1);noe=R.uniform(.12,.88,2)
      rs=[r*(1.07-.14*u)*(1+.05*math.sin(u*9+ph)+.24*sum(math.exp(-((u-q)*l/.07)**2) for q in noe)*(R.random()<.9)) for u in t]
      tube([a+(b-a)*u+e*(math.sin(u*math.pi)+.5*math.sin(u*7+ph))+R.normal(size=3)*r*.05 for u in t],rs,col if col is not None else BRUT[R.integers(4)]*R.uniform(.93,1.08),BOIS,n,.045)
  def lien(o,axe,r):
      # trois tours de corde
      axe=unit(A(axe,float));u=unit(np.cross(axe,X if abs(axe[0])<.8 else Y));w=np.cross(axe,u)
      tube([A(o)+axe*(q/34*.075-.037)+(u*math.cos(q/34*math.tau*3)+w*math.sin(q/34*math.tau*3))*r for q in range(35)],.0125,hx('d3b27c'),TERRE,5,bouts=False)
      for s_ in(-1,1):tube([A(o)+u*r,A(o)+u*(r+.03)-Y*.05+axe*.03*s_,A(o)+u*(r+.02)-Y*.13+axe*.05*s_],[.011,.01,.004],hx('d3b27c'),TERRE,4,bouts=False)
  def courbe(P,n):
      P=[A(p,float) for p in P];P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]];o=[]
      for i in range(1,len(P)-2):
          for t in np.linspace(0,1,n,endpoint=False):
              a,b,c_,d=P[i-1:i+3];o.append(.5*((2*b)+(-a+c_)*t+(2*a-5*b+4*c_-d)*t*t+(-a+3*b-3*c_+d)*t**3))
      return o+[P[-2]]
  if C.get('treille'):
    HT=2.5;XG,XD=-4.25,-1.72;ZA,ZB=Z0+1.42,Z0-.55
    POTEAUX=[(XG,ZA),(XD,ZA),(XG,ZB)]
    for x,z in POTEAUX:
        rondin((x+R.normal()*.03,-.25,z),(x+R.normal()*.03,HT+.13,z),.068,None,10,16);lien((x,HT+.0,z),Y,.088);lien((x+.02,HT+.05,z),X if z==ZA else Z,.085)
    rondin((XG-.34,HT+.05,ZA-.1),(XD+.36,HT+.07,ZA-.1),.06,None,10,14);rondin((XG-.3,HT+.05,ZB+.1),(X0+.06,HT+.06,ZB+.1),.055)
    rondin((X0-.05,HT+.02,Z0+.12),(XD+.3,HT+.03,Z0+.12),.048)
    rondin((XG,HT-.55,ZA),(XG+.5,HT,ZA-.06),.036,None,7,6);rondin((XD,HT-.55,ZA),(XD-.5,HT,ZA-.06),.036,None,7,6);rondin((XG,HT-.5,ZA),(XG,HT,ZA-.5),.034,None,7,6)
    for x in np.linspace(XG-.14,XD+.18,9):rondin((x+R.normal()*.03,HT+.135,ZA+.26+R.uniform(-.08,.12)),(x+R.normal()*.05,HT+.14,(ZB-.24 if x<X0-.1 else Z0+.02)),.032,None,7,7)
    for z in np.linspace(ZB-.05,ZA+.1,6):rondin((XG-.3+R.uniform(-.08,.08),HT+.185,z),((X0-.02 if z<Z0+.05 else XD+.28+R.uniform(-.05,.1)),HT+.19,z+R.normal()*.04),.024,None,6,7)
    CEP=hx('7b5238');pied=A([-3.42,0,Z0+.52])
    c1=courbe([pied-Y*.05,pied+[.09,.42,.03],pied+[-.07,.95,.0],pied+[.08,1.5,-.05],pied+[-.04,2.05,.05],pied+[0,HT+.2,.1]],5);tube(c1,np.linspace(.088,.05,len(c1)),CEP,BOIS,9,.1)
    c2=courbe([pied+[.1,-.05,.03],pied+[-.06,.5,.08],pied+[.1,1.05,.06],pied+[-.09,1.6,.03],pied+[-.3,2.15,.1],pied+[-.55,HT+.2,.2]],5);tube(c2,np.linspace(.06,.035,len(c2)),CEP*.9,BOIS,8,.1)
    for a in([(0,.2,.1),(.6,.28,.35),(1.3,.3,.3),(2.1,.34,.1),(2.75,.5,-.25),(3.2,.68,-.35)],[(0,.2,.1),(.5,.26,.7),(1.2,.27,.85),(1.9,.2,.9)],[(0,.2,.1),(-.5,.27,-.3),(-.7,.25,-.9)],[(-.55,.2,.2),(-.9,.22,.65),(-1.05,-.15,.85)],[(0,.2,.1),(.1,.28,-.5),(.2,.5,-.9)]):
        k=courbe([pied+[p[0],HT+p[1],p[2]] for p in a],6);tube(k,np.linspace(.036,.014,len(k)),CEP,BOIS,6,.08);SAR.append(k)
  # jarre tournée à la main
  def jarre(o,H,rmax,col,N=26):
      pr=[(.56,0),(.6,.04),(.78,.2),(.95,.42),(1,.58),(.95,.72),(.8,.83),(.64,.885),(.62,.915),(.74,.935),(.77,.965),(.73,1.0),(.6,1.0),(.56,.95),(.55,.8),(0,.78)]
      L=[[A([math.cos(t)*r*rmax*(1+.012*math.sin(2*t+y*5)),y*H,math.sin(t)*r*rmax*(1+.01*math.cos(3*t))]) for t in np.linspace(0,math.tau,N+1)] for r,y in pr]
      for i in range(len(pr)-1):
          for k in range(N):
              cc=col*(1 if i<12 else .35);d=A(pr[i+1])-A(pr[i]);nn=[]
              for t in(k,k,k+1,k+1):a=t*math.tau/N;nn.append(unit(A([math.cos(a)*d[1]*H,-d[0]*rmax,math.sin(a)*d[1]*H])))
              quad(o+L[i][k],o+L[i+1][k],o+L[i+1][k+1],o+L[i][k+1],cc,TERRE,[[k/N,pr[i][1]],[k/N,pr[i+1][1]],[(k+1)/N,pr[i+1][1]],[(k+1)/N,pr[i][1]]],nn)
  for k in SAR:
      for q in k[4::5]:
          d=unit(A([R.normal(),R.uniform(-.5,.3),abs(R.normal())]));e=unit(np.cross(d,Y));g_=np.cross(d,e);L_=R.uniform(.16,.34)
          tube([q+d*L_*t+(e*math.cos(t*15)+g_*math.sin(t*15))*.032*t for t in np.linspace(0,1,16)],np.linspace(.006,.0025,16),hx('8f9a3c'),TERRE,4,bouts=False)
  if NOM=='a':jarre(A([-2.42,-.03,Z0+.56]),1.1,.49,hx('bd6a42'),32 if FIN else 12)
  for x_,r_,h_ in C.get('jarres',[]):jarre(A([x_,-.05,Z0+.1+r_*1.15]),h_,r_,hx(['bd6a42','c77a4b'][int(r_*100)%2]),26 if FIN else 10)
  # --- feuillage : une planche peinte, des feuilles pliées -----------------------
  def peindre():
      T=1024;im=np.zeros((T//2,T,4),np.float32)
      def motif(k):
          s_=768;r=np.random.default_rng(40+k);yy,xx=np.mgrid[0:s_,0:s_]/s_*2-1
          if k<3:
              lob=[(0,.95,.42),(1.02,.86,.37),(-1.02,.84,.37),(2.02,.68,.4),(-2.02,.7,.4)];t=np.linspace(-math.pi,math.pi,900)
              rr=.50+sum((h-.50)*np.exp(-((((t-a+r.normal()*.05)+math.pi)%math.tau-math.pi)/w)**2) for a,h,w in lob)
              rr*=1-.055*np.abs(((t*6.3+k)%1)-.5)*2;rr*=1-.5*np.exp(-((np.abs(t)-math.pi)/.2)**2)
              pts=[(s_/2+rr_*math.sin(a)*s_*.49,s_*.53-rr_*math.cos(a)*s_*.49) for rr_,a in zip(rr,t)]
              M=Image.new('L',(s_,s_));d=ImageDraw.Draw(M);d.polygon(pts,255);masque=np.asarray(M)/255.
              E=Image.new('L',(s_,s_));e=ImageDraw.Draw(E);e.line(pts+[pts[0]],fill=255,width=17);bord=np.asarray(E.filter(ImageFilter.GaussianBlur(2)))/255.
              N=Image.new('L',(s_,s_));q=ImageDraw.Draw(N);o_=(s_/2,s_*.62)
              for a,h,w in lob:
                  fin=(s_/2+h*.88*math.sin(a)*s_*.49,s_*.53-h*.88*math.cos(a)*s_*.49);q.line([o_,fin],fill=255,width=13)
                  for u_ in(.35,.52,.68,.82):
                      b=(o_[0]+(fin[0]-o_[0])*u_,o_[1]+(fin[1]-o_[1])*u_)
                      for sg in(-1,1):aa=a+sg*.75;l=h*(1-u_)*.5*s_*.49+22;q.line([b,(b[0]+math.sin(aa)*l,b[1]-math.cos(aa)*l)],fill=170,width=6)
              ner=np.asarray(N.filter(ImageFilter.GaussianBlur(2)))/255.
              tache=gaussian_filter(r.normal(size=(s_,s_)),30);tache/=tache.std();trait=gaussian_filter(r.normal(size=(s_,s_)),(4,22));trait/=trait.std()
              base=[hx('7fa832'),hx('93b53a'),hx('6c9a30')][k];haut=[hx('c3d257'),hx('d8dd62'),hx('a9c94c')][k]
              g_=np.clip(.45-.42*yy-.3*xx+.12*tache+.07*trait,0,1)[...,None]
              col=base*(1-g_)+haut*g_;col=np.where((xx>.0)[...,None],col*.9,col)
              col=col*(1-.55*ner[...,None])+hx('eef0a0')*.55*ner[...,None];col=col*(1-.72*bord[...,None])+hx('46602a')*.72*bord[...,None]
          else:
              masque=np.zeros((s_,s_));col=np.zeros((s_,s_,3));col[:]=hx('5b3a7c')
              G=[]
              for y in np.linspace(-.52,.82,8):
                  l=.56*math.sqrt(max(.03,1-((y+.3)/1.18)**2));G+=[(x+r.normal()*.03,y+r.normal()*.03) for x in np.linspace(-l,l,max(1,int(l*9)))]
              r.shuffle(G);G.sort(key=lambda p:-abs(p[0]))
              for x,y in G:
                  ra=.155*r.uniform(.9,1.1);D=np.hypot(xx-x,yy-y)/ra;k_=D<1;b=[hx('6c4a9c'),hx('83509f'),hx('56408f')][r.integers(3)]
                  e=np.clip(.62-.45*((xx-x)+(yy-y))/ra,0,1.25)[...,None];cc=b*.62+b*.62*e;h_=np.hypot(xx-x+.35*ra,yy-y+.38*ra)<.2*ra;cc=np.where(h_[...,None],hx('e6d3f5'),cc);cc=np.where((D>.87)[...,None],hx('33204f'),cc)
                  col=np.where(k_[...,None],cc,col);masque=np.maximum(masque,k_)
              t_=(np.abs(xx)<.03)&(yy<-.45);col=np.where((t_&(masque<.5))[...,None],hx('7a8a3a'),col);masque=np.maximum(masque,t_)
          return np.dstack([np.clip(col,0,1),masque])
      for k in range(4):
          a=motif(k);al=a[...,3:];moy=(a[...,:3]*al).sum((0,1))/al.sum();fl=np.where(al>.01,a[...,:3],moy)
          t=Image.fromarray((np.dstack([fl,al])*255).astype(np.uint8)).resize((256,256),Image.LANCZOS);im[0:256,k*256:k*256+256]=np.asarray(t)/255.
      Image.fromarray((im[:256]*255).astype(np.uint8)).save(SORTIE+'/vigne.webp',quality=92,exact=True)
  if FIN and NOM=='a':peindre()
  GR=1. if FIN else 1.75;NB=(lambda n:n) if FIN else (lambda n:int(n*.3))
  F=dict(p=[],n=[],c=[],u=[])
  def feuille(p,nor,bas,t,k,tein):
      nor=unit(nor);bas=unit(bas-nor*bas.dot(nor));cot=np.cross(nor,bas);pli=nor*t*.16
      pt=lambda u,v:p+cot*(u-.5)*t+bas*(v-.1)*t+(pli*(abs(u-.5)*2) if k<3 else 0)-nor*t*.10*(v**2)
      for a,b in((0,.5),(.5,1)) if k<3 else ((0,1),):
          q=[pt(a,0),pt(a,1),pt(b,1),pt(b,0)];u=[[(k+.01+.98*w[0])/4,(1-w[1]) if k<3 else w[1]] for w in((a,0),(a,1),(b,1),(b,0))]
          for i in(0,1,2,0,2,3):F['p'].append(q[i]);F['n'].append(nor);F['c'].append([*tein,1]);F['u'].append(u[i])
  def poser(p,sortie,t=None):
      t=(t or R.choice([.15,.2,.25,.3,.37])*R.uniform(.88,1.1))*GR
      nor=sortie+R.normal(size=3)*.42;bas=A([sortie[0],-.75,sortie[2]])+R.normal(size=3)*.45
      feuille(p,nor,bas,t,R.integers(3),(A([1.28,1.0,.62]) if R.random()<.07 else A([.74,.86,.72]) if R.random()<.25 else A([1,1,1]))*R.uniform(.84,1.08)*A([R.uniform(.9,1.06),1,R.uniform(.85,1.05)]))
  for k in SAR:                                       # le long des sarments
      for p in k[2:]:
          for _ in range(NB(5) or 1):d=A([R.normal()*.19,R.uniform(0,.15),R.normal()*.19]);poser(p+d,unit(A([d[0]*1.6,.75,d[2]*1.6+.22])))
  if C.get('treille'):
    def toit(x,z):return HT+.2+.07*math.sin(x*3.1+z*2)+.05*math.sin(z*6)
    n_=0
    while n_<NB(330):                                       # le couvert, avec des trouées
        x,z=R.uniform(XG-.35,XD+.25),R.uniform(ZB-.3,ZA+.3)
        if x>X0-.05 and z<Z0+.1:continue
        if math.sin(x*4.3+1)*math.sin(z*4.9+x)+R.uniform(-.6,.6)<-.12:continue
        poser(A([x,toit(x,z)+R.uniform(-.06,.13),z]),unit(A([(x+3)*.2,.9,.35+(z-2.3)*.2])));n_+=1
    for _ in range(NB(300)):                                # retombées devant et sur le côté
        if R.random()<.66:x=R.uniform(XG-.35,XD+.3);h=.16+.34*abs(math.sin(x*2.7+.6))**2;poser(A([x,HT+.18-R.uniform(0,1)**1.4*h*1.3,ZA+.2+R.uniform(-.05,.13)]),unit(A([.0,.35,1])))
        else:z=R.uniform(ZB-.25,ZA+.25);h=.16+.4*abs(math.sin(z*2.9))**2;poser(A([XG-.27+R.uniform(-.1,.06),HT+.18-R.uniform(0,1)**1.4*h*1.3,z]),unit(A([-1,.35,.2])))
    for _ in range(NB(110)):                                 # la vigne gagne le toit
        x=X0-.1+abs(R.normal())*.62;z=R.uniform(.35,Z0+.35);poser(A([x,FAITE-P*z+.24+R.uniform(0,.1),z]),unit(A([0,.8,.55])),R.uniform(.18,.27))
    for p in c1[6:22:2]+c2[9:22:3]:
        if R.random()<.55:poser(p+A([R.normal()*.06,0,.07]),unit(A([R.normal()*.5,.2,1])),R.uniform(.14,.2))
    for x,z in((-3.9,2.75),(-3.35,2.6),(-2.95,2.9),(-2.5,2.55),(-2.05,2.85),(-4.05,2.1),(-3.0,2.05),(-3.8,1.6)):
        for a in(0,math.pi/2):feuille(A([x,HT-.0,z]),A([math.sin(a+.4),0,math.cos(a+.4)]),-Y,.34,3,A([1,1,1]))
  if 'grimpant' in C:                          # une vigne monte près de la porte puis court sous les tuiles
    gx0,gl=C['grimpant'];z_=Z0+.07
    for sg,l in((1,gl+.9),(-1,gl+1.3)):
      k=courbe([[gx0,-.1,z_+.06],[gx0+.06*sg,.7,z_],[gx0-.05*sg,1.5,z_],[gx0+.1*sg,2.25,z_],[gx0+.45*sg*l,2.52,z_+.02],[gx0+sg*l,2.6,z_+.05]],6);tube(k,np.linspace(.045,.012,len(k)),hx('7b5238'),BOIS,7,.1)
      for p in k[5:]:
        haut=p[1]>1.9
        for _ in range(NB(13 if haut else 5) or 1):poser(p+A([np.clip(R.normal(),-1.2,1.2)*(.2 if haut else .1),R.normal()*.13-(.05 if haut else 0),R.uniform(.02,.14)]),unit(A([R.normal()*.3,.3,1])))
  return S,F
def chaux():
    N=1024;q=np.random.default_rng(5);f=lambda s_,a=None:(lambda b:b/b.std())(gaussian_filter(q.normal(size=(N,N)),s_ if a is None else a,mode='wrap'))
    H=.5*f(26)+.16*f(7)+.05*f(1.6)
    yy,xx=np.mgrid[0:N,0:N]
    for _ in range(260):                 # coups de truelle : facettes douces au bord relevé
        cx,cy=q.integers(N,size=2);a=q.normal()*.7+(.4 if q.random()<.5 else -.6);l,w=q.uniform(60,170),q.uniform(26,70)
        dx=(xx[:1]-cx+N/2)%N-N/2;dy=(yy[:,:1]-cy+N/2)%N-N/2;u=(dx*math.cos(a)+dy*math.sin(a))/l;v=(-dx*math.sin(a)+dy*math.cos(a))/w
        d=u*u+v*v;k=np.clip(1-d,0,1)**1.5;H+=k*(.35*v+q.uniform(-.3,.35))
    ecl=np.zeros((N,N))
    for _ in range(26):                  # petits creux et éclats
        cx,cy=q.integers(N,size=2);R_=q.uniform(3,15);dx=(xx[:1]-cx+N/2)%N-N/2;dy=(yy[:,:1]-cy+N/2)%N-N/2;t=np.arctan2(dy,dx);d=np.hypot(dx,dy*q.uniform(1,1.7))/(R_*(1+.25*np.sin(t*3+cx)+.15*np.sin(t*7+cy)))
        k=np.clip((1-d)/.3,0,1);H-=k*1.1;ecl=np.maximum(ecl,k)
    H=gaussian_filter(H,.9,mode='wrap');gx_=(np.roll(H,-1,1)-np.roll(H,1,1))*2.6;gy_=(np.roll(H,-1,0)-np.roll(H,1,0))*2.6
    teinte=np.clip(.62+.11*f(60)+.05*f(9)+.035*f(0,(2,14))-.5*ecl,0,1)
    Image.fromarray((np.clip(np.stack([gx_*.5+.5,gy_*.5+.5,teinte],-1),0,1)*255).astype(np.uint8)).save(SORTIE+'/chaux.webp',quality=90)
if NOM=='a':chaux()
X,Y,Z=np.eye(3);S,F=pieces(True);S2,F2=pieces(False)
# --- lumière ------------------------------------------------------------------
vs,fs=A(S['p']),np.arange(len(S['p'])).reshape(-1,3);vf=A(F['p']);ff=np.arange(len(vf)).reshape(-1,3)
# ombre d'une feuille : un losange, pour laisser passer le jour
q=vf.reshape(-1,3,3);vo=(q-q.mean(1,keepdims=True))*.62+q.mean(1,keepdims=True)
sol=A([[-9,0,-9],[9,0,-9],[9,0,9],[-9,0,9.]])
scene=trimesh.util.concatenate([trimesh.Trimesh(*k,process=False) for k in((MUR[0],MUR[1]),(vs,fs),(vo.reshape(-1,3),ff),(sol,[[0,2,1],[0,3,2]]))])
from trimesh.ray.ray_pyembree import RayMeshIntersector
I=RayMeshIntersector(scene);IM=RayMeshIntersector(trimesh.Trimesh(MUR[0],MUR[1],process=False))
def eclaire(p,n,NS=12,NA=120,ec=.012):
    n=n/np.linalg.norm(n,axis=1)[:,None];o=p+n*ec;so=np.zeros(len(p));oc=np.zeros(len(p))
    for _ in range(NS):so+=~I.intersects_any(o,np.tile(unit(SOLEIL+R.normal(size=3)*.008),(len(p),1)))
    for _ in range(NA):
        d=R.normal(size=p.shape);d=n+d/np.linalg.norm(d,axis=1)[:,None]*.999;d/=np.linalg.norm(d,axis=1)[:,None]
        loc,ir,_=I.intersects_location(o,d,multiple_hits=False);h=np.zeros(len(p));h[ir]=np.exp(-np.linalg.norm(loc-o[ir],axis=1)/.75);oc+=h
    return so/NS,1-oc/NA
# atlas des quatre façades
D=150 if NOM=='a' else 120;HC,OX,OZ,ZM=3.9,ax[0][0]+.12,-1.98,1.42;LX=math.ceil((ax[0][-1]-OX-.1)*D);LZ,LH,LT=round(3.67*D),round(3.9*D),round(1.42*D)
CELL={2:(0,0),-2:(0,LH+5),1:(LX+7,0),-1:(LX+7,LH+5),3:(0,2*LH+10)};AW,AH=LX+7+LZ,2*LH+10+LT
atlas=np.zeros((AH,AW,2),np.float32)+.8
for axe,(cx,cy) in CELL.items():
    W=LZ if abs(axe)==1 else LX;HA=LT if axe==3 else LH;u,vv=np.meshgrid((np.arange(W)+.5)/D,HC-(np.arange(HA)+.5)/D-.1);sg=np.sign(axe)
    if axe==3:o=np.stack([u+OX,np.full_like(u,1.3),HC-.1-vv+ZM],-1).reshape(-1,3);d=A([0,-1.,0])
    elif abs(axe)==2:o=np.stack([u+OX,vv,np.full_like(u,sg*6.)],-1).reshape(-1,3);d=A([0,0,-sg*1.])
    else:o=np.stack([np.full_like(u,sg*7.),vv,u+OZ],-1).reshape(-1,3);d=A([-sg*1.,0,0])
    loc,ir,it=IM.intersects_location(o,np.tile(d,(len(o),1)),multiple_hits=False)
    nn=trimesh.Trimesh(MUR[0],MUR[1],process=False).face_normals[it];a=np.full((len(o),2),np.nan);a[ir]=np.stack(eclaire(loc,nn,10,48),1);a=a.reshape(HA,W,2)
    vide=np.isnan(a[...,0]);from scipy.ndimage import distance_transform_edt as dt
    k=dt(vide,return_distances=False,return_indices=True);a=a[tuple(k)];a=np.stack([gaussian_filter(a[...,i],[.45,1.5][i]) for i in(0,1)],-1);atlas[cy:cy+HA,cx:cx+W]=a
Image.fromarray((np.clip(np.dstack([atlas[...,0],atlas[...,1],atlas[...,1]]),0,1)*255).astype(np.uint8)).save(SORTIE+'/jour.webp',quality=90)
# ombre posée au sol autour de la maison, 14 m de côté
G=448;gu,gv=np.meshgrid((np.arange(G)+.5)/G*14-7.5,(np.arange(G)+.5)/G*14-7.5);o=np.stack([gu*SX,np.full_like(gu,.005),gv],-1).reshape(-1,3)
sans=trimesh.util.concatenate([trimesh.Trimesh(*k,process=False) for k in((MUR[0],MUR[1]),(vs,fs),(vo.reshape(-1,3),ff))]);I=RayMeshIntersector(sans)
g1,g2=eclaire(o,np.tile(Y,(len(o),1)),10,40);I=RayMeshIntersector(scene)
t_=np.stack([gaussian_filter(g1.reshape(G,G),.5),gaussian_filter(g2.reshape(G,G),1.6),np.zeros((G,G))],-1)
Image.fromarray((np.clip(t_,0,1)*255).astype(np.uint8)).save(SORTIE+'/sol.webp',quality=88)
# maçonnerie : sommets doublés par façade
LOURD=MUR[0]
def facades(MUR):
  v,f,n=MUR;so,oc=eclaire(v,n,16,96 if v is LOURD else 40)
  fn=trimesh.Trimesh(v,f,process=False).face_normals;best=np.zeros(len(f),int);COMP={1:0,2:2,3:1}
  for axe in CELL:best[(fn[:,COMP[abs(axe)]]*np.sign(axe)>.8)&((axe!=3)|((v[f][:,:,2].min(1)>1.5)&(v[f][:,:,1].max(1)<1.2)))]=axe
  best[v[f][:,:,1].max(1)>HC-.2]=0
  M=dict(p=[],n=[],u=[],l=[],c=[],i=[]);idx={}
  for t,b in zip(f,best):
      for i in t:
          if (i,b) not in idx:
              idx[i,b]=len(M['p']);p=v[i];M['p'].append(p);M['n'].append(n[i]);M['l'].append([so[i],oc[i]])
              if b:
                  cx,cy=CELL[b];a=p[2]-OZ if abs(b)==1 else p[0]-OX;M['u'].append([(cx+a*D)/AW,(cy+(p[2]-ZM if b==3 else HC-.1-p[1])*D)/AH])
                  e=n[i][COMP[abs(b)]]*np.sign(b);w=np.clip((e-.8)/.15,0,1)
              else:M['u'].append([0,0]);w=0
              M['c'].append([w,1,1,1])
          M['i'].append(idx[i,b])
  return [M[k] for k in 'pncul']+[M['i']]
def sauve(nom,p,n,c_,u,l,i):
    with open(f'{TMP}/{nom}.bin','wb') as h:
        np.array([len(p),len(i)],np.int32).tofile(h)
        for a in(p,n,c_,u,l):np.asarray(a,np.float32).tofile(h)
        np.asarray(i,np.int32).tofile(h)
# Une maison en miroir se retourne ici : positions, normales et sens des faces.
def ranger(nom,p,n,c_,u,l,i):
    p,n=A(p)*[SX,1,1],A(n)*[SX,1,1];i=np.asarray(i).reshape(-1,3);sauve(nom,p,n,c_,u,l,(i[:,::-1] if SX>0 else i).ravel())
def compact(S,ns=12,na=64):
    K=np.round(np.hstack([A(S['p']),A(S['n']),A(S['c']),A(S['u'])]),4);U,inve=np.unique(K,axis=0,return_inverse=True);inve=inve.ravel()
    p,n,c_,u=U[:,:3],U[:,3:6],U[:,6:10],U[:,10:];return p,n,c_,u,np.stack(eclaire(p,n,ns,na,.02),1),inve
for pre,M_,S_,F_,na in(('',MUR,S,F,64),('loin_',LOINTAIN,S2,F2,24)):
    ranger(pre+'mur',*facades(M_));ranger(pre+'pieces',*compact(S_,8,na));ranger(pre+'vigne',*(compact(F_,8,na) if F_['p'] else [[]]*6))
    print(NOM,pre or 'près','triangles',len(M_[1]),len(S_['p'])//3,len(F_['p'])//3)
# obstacles : centre, taille (carré = rond)
ob=[[(X0+X1)/2,1.8,0,X1-X0+.05,3.6,3.25],[PORTE[0],.16,1.84,1.44,.34,.55]]
if C.get('banc') is not None:ob.append([C['banc'],.3,1.88,1.96,.6,.7])
if 'annexe' in C:ob.append([ca,1.3,-.3,2*la,2.6,2.3])
if C.get('treille'):ob+=[[-3.42,1.2,2.12,.3,2.4,.3],[-4.25,1.25,3.02,.18,2.5,.18],[-1.72,1.25,3.02,.18,2.5,.18],[-4.25,1.25,1.05,.18,2.5,.18]]
if NOM=='a':ob.append([-2.42,.55,2.16,.9,1.1,.9])
ob+=[[x,h/2,Z0+.1+r_*1.15,2*r_,h,2*r_] for x,r_,h in C.get('jarres',[])]
import json;json.dump([[SX*o[0]]+o[1:] for o in ob],open(TMP+'/obstacles.json','w'))
