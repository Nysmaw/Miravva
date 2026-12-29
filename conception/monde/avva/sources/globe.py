"""Dessine le globe d’Avva et exporte ses données. Usage : python3 globe.py [1|2] (2 = plus fin)."""
import json,sys,pathlib
ICI=pathlib.Path(__file__).resolve().parent;SORTIE=ICI.parent
import numpy as np;from bruit import rep,fbm,B,X,M,TOUT,F,Image,ImageDraw,ni
V=list(TOUT);W=np.array([TOUT[k] for k in V])
la=np.radians(90-(np.arange(1024)+.5)/1024*180);lo=np.radians((np.arange(2048)+.5)/2048*360-180);P=np.stack([np.cos(la)[:,None]*np.cos(lo),np.repeat(np.sin(la)[:,None],2048,1),np.cos(la)[:,None]*np.sin(lo)],-1)
COL={'Eau':(58,140,226),'Air':(142,218,204),'Feu':(222,78,62),'Terre':(150,104,62),'Glace':(206,238,250),'Vapeur':(172,136,218),'Foudre':(244,206,66),'Bois':(76,160,84),'Sable':(234,200,140),'Lave':(242,130,56)}
C3=np.array([COL[k] for k in V],float)
C3=np.vstack([C3,[122,112,150]])
def nz(a):return a/np.linalg.norm(a)

A_,E_,F_,T_=B['Air'],B['Eau'],B['Feu'],B['Terre'];G_,V_,O_,H_,S_,L_=[nz(M[k]) for k in ('Glace','Vapeur','Foudre','Bois','Sable','Lave')]
x15,x18,x21,x22=[nz(X[k]) for k in ('15','18','21','22')]
def pt(*a):return nz(sum(w*v for w,v in a))
# bras de mer : suites de (point, demi-largeur en degrés)
BRAS=[
 [(pt((1,E_),(1.0,G_),(.42,x18)),5),(pt((1,E_),(1.05,G_)),11),(pt((1,E_),(1.05,G_),(.5,x15)),8),(pt((1,G_),(.95,x15)),3.6),(pt((1,G_),(1,x15),(.45,A_),(.3,S_)),5),(pt((1,A_),(1.15,S_),(.3,x15)),11),(pt((.9,A_),(1.1,S_)),15),(pt((1,A_),(1,S_),(.9,x22)),13),(x22,24)],
 [(pt((1,E_),(.9,V_),(.5,x21)),4),(pt((1,E_),(1.1,V_),(.1,x21)),8),(pt((1,E_),(1.3,V_),(.55,x18)),9),(pt((1,V_),(.95,x18)),3.4),(pt((1,V_),(1,x18),(.45,F_),(.35,O_)),4),(pt((1,F_),(1.3,O_),(.35,x18)),9),(pt((1,F_),(1.05,O_),(.25,x22)),4),(pt((1,F_),(.8,O_),(.9,x22)),12),(x22,20)],
 [(pt((1,E_),(.8,H_),(.6,x15)),3),(pt((1,E_),(1,H_),(.2,x15)),6.5),(pt((1,E_),(1.15,H_),(.6,x21)),7),(pt((1,H_),(.95,x21)),3.2),(pt((1,H_),(1,x21),(.45,T_),(.35,L_)),3.6),(pt((1,T_),(1.4,L_),(.3,x21)),5),(pt((1,T_),(1.1,L_),(.2,x22)),10),(pt((1,T_),(1.25,L_),(.9,x22)),7),(x22,20)],
 [(x22,24),(pt((1,x22),(.55,S_),(.15,T_)),17),(pt((1,S_),(.45,x22),(.25,T_)),8)],
 [(x22,24),(pt((1,x22),(.5,O_),(.2,A_)),15)],
 [(x22,24),(pt((1,x22),(.5,L_),(.1,F_)),14),(pt((1,L_),(.35,x22),(.3,F_)),5)]]
def loc(c,h,dx,dy):
  c,u,r_=rep(c,h);t=np.radians(np.hypot(dx,dy))+1e-9;n=np.hypot(dx,dy)+1e-9;return c*np.cos(t)+(r_*dx+u*dy)/n*np.sin(t)
eau_=lambda x,y:loc(E_,-X['21'],x,y)
feu_=lambda px,py:(lambda u,v:loc(F_,-X['22'],*(np.array([u,v])/np.hypot(u,v)*np.degrees(np.arcsin(np.hypot(u,v))))))((px-420)/390,(1380-py)/390)
# mer intérieure de l'Eau, ouverte au nord sur la Mer froide, et ses deux îles
BRAS+=[[(eau_(-4,6),12),(eau_(5,7),14.5),(eau_(14,6),12)],[(eau_(8,8),6),(eau_(7,17),3),(eau_(3,27),4)]]
ILES=[[(eau_(-4,8),3.4),(eau_(0,3.5),4.2)],*[[(eau_(x,y),a),(eau_(x+dx,y+dy),a*.7)] for x,y,dx,dy,a in ((9,11.5,1.6,.8,1.5),(14.5,12,1.3,-1.3,1.3),(11.5,6.5,1.5,1.2,1.7),(17.5,7,1,-1.2,1.5),(9.5,1.5,1.2,-.6,1.3),(14,2.6,1.6,.7,1.6),(19.5,11,.5,.6,.9),(6.6,6.5,.2,.8,.8))]]
def vue_(c,h,cx,cy):
  def g(px,py):
    u,v=(px-cx)/390,(cy-py)/390;n=np.hypot(u,v);return loc(c,h,*(np.array([u,v])/n*np.degrees(np.arcsin(n))))
  return g
ve=vue_(E_,-X['21'],420,540);va=vue_(A_,-X['22'],1280,540)
def fj(v,pts,a,b):return [(v(*q),a+(b-a)*k/(len(pts)-1)) for k,q in enumerate(pts)]
FJORDS=[fj(ve,[(418,305),(392,272),(354,264),(318,238),(282,238),(252,218)],1.9,.8),fj(ve,[(354,264),(350,240),(360,224)],.9,.6),fj(ve,[(318,238),(302,258),(284,264)],.9,.6),fj(ve,[(282,238),(274,214)],.8,.6),
 fj(ve,[(308,342),(280,326),(250,332),(220,316)],1.8,.8),fj(ve,[(250,332),(240,306)],.9,.6),
 fj(ve,[(502,282),(488,246),(502,222),(490,204)],1.9,.9),fj(ve,[(488,246),(460,236)],1,.6),fj(ve,[(550,268),(540,240),(550,222)],1.4,.7),
 fj(va,[(1118,318),(1150,302),(1182,309)],1.5,.8),fj(va,[(1110,240),(1146,249),(1174,234)],1.5,.8)]
COTE=[(ve(322,336),4.4),(ve(372,318),6),(ve(440,302),6.8),(ve(510,286),6.8),(ve(570,258),5.6),(ve(584,214),4.2),(va(1112,245),3.8),(va(1122,300),3.4)]
AX=nz(ve(560,250)-ve(300,310))
ISTHME=[(feu_(280,1540),3.5),(feu_(314,1524),1.7),(feu_(350,1505),3.5)]
PONTS=[[(eau_(1,-16),4.5),(eau_(14,-12),2),(eau_(27,7),2.5),(pt((1,E_),(1,x15)),4.5),(x15,6.5),(pt((1,x15),(1,H_)),5),(H_,8)],[(x15,6.5),(pt((1,x15),(1,S_)),5),(S_,7)],[(x15,6),(pt((1,x15),(1,T_)),5),(T_,9)],
 [(eau_(1,-16),4.5),(eau_(-15,-8),3),(eau_(-22,8),3),(pt((1,E_),(1,x18)),4.5),(x18,6.5),(pt((1,x18),(1,G_)),5),(G_,8)],[(x18,6.5),(pt((1,x18),(1,O_)),5),(O_,8)],[(x18,6),(pt((1,x18),(1,A_)),5),(A_,9)],
 [(eau_(1,-16),4.5),(pt((1,E_),(1,x21)),4.5),(x21,6.5),(pt((1,x21),(1,V_)),5),(V_,8)],[(x21,6.5),(pt((1,x21),(1,L_)),5),(L_,8)],[(x21,6),(pt((1,x21),(1,F_)),5),(F_,9)]]
def ruban(p,L):
  best=np.full(p.shape[:2],-90.)
  for (a,ra),(b,rb) in zip(L,L[1:]):
    ab=b-a;t=np.clip(((p-a)@ab)/(ab@ab),0,1);q=a+t[...,None]*ab;q/=np.linalg.norm(q,axis=-1,keepdims=True)
    best=np.maximum(best,ra+(rb-ra)*t-np.degrees(2*np.arcsin(np.clip(np.linalg.norm(p-q,axis=-1)/2,0,1))))
  return best
def plis(p0,am=1):
  w=np.stack([fbm(p0,2.6,4,k) for k in (0,3,6)],-1)*.075*am+np.stack([fbm(p0,11,5,k) for k in (1,4,7)],-1)*.016*am
  p=p0+w;return p/np.linalg.norm(p,axis=-1,keepdims=True)
def eaux(p0):
  p=plis(p0);f=np.max([ruban(p,L) for L in BRAS],0)
  f=f+fbm(p0,2.3,2,7)*2.6+fbm(p0,6.5,6,2)*3.4                       # golfes, caps, îles
  t=np.max([ruban(p,L) for L in PONTS],0)
  t2=t+fbm(p0,9,5,5)*.9
  f=np.minimum(f,-t2);q=plis(p0,.45);b=fbm(p0,9,6,4)*1.5
  for i_,L in enumerate(ILES):f=np.minimum(f,-(ruban(q,L)+b*(1 if i_==0 else .45)))
  for L in ([(eau_(-9.5,9),2),(eau_(-5,14),2.4),(eau_(3,13),2.6)],[(eau_(-10,1),2),(eau_(-4,-4),2.6),(eau_(5,-5),2.6)]):f=np.maximum(f,ruban(q,L)+b*.7)
  qf=plis(p0,.16);h=fbm(p0,26,4,1)
  c=np.clip(ruban(plis(p0,.4),COTE)/1.6,0,1);ps=p0-(p0@AX)[...,None]*AX*.45
  f=f*(1-c)+c*(np.clip(f,-1.2,1.2)*.5+fbm(ps,30,5,4)*2.9-.1)      # côte en archipel
  for L in FJORDS:f=np.maximum(f,ruban(qf,L)+h*.45)
  oc=lambda x,y:loc(x22,A_,x,y);bi=fbm(p0,8,5,8)*2.2
  pr=np.degrees(np.arccos(np.clip(p0@x22,-1,1)));f=np.where(pr<13,np.maximum(f,3.),f)      # océan dégagé autour de l'île
  for L in ([(oc(-3,2),4),(oc(3,-1),4.6)],[(oc(2,3),2),(oc(5,6.5),1.1)],[(oc(-8,-4.5),.8),(oc(-7,-6),.6)],[(oc(8.5,-5),.7),(oc(9,-4),.6)]):f=np.minimum(f,-(ruban(q,L)+bi*min(1,L[0][1]/3)))
  return np.minimum(f,-(ruban(q,ISTHME)+b*.3))
BOSSES=[(20,2,.17,10),(-30,24,.10,11),(-12,-34,.13,11),(6,-46,-.07,9),(30,26,-.05,8)]
def champ(p0):
  d=plis(p0,.55)@W.T;i=V.index('Eau');b=0
  for x,y,h_,l_ in BOSSES:b=b+h_*np.exp(-(1-np.clip(p0@eau_(x,y),-1,1))/(1-np.cos(np.radians(l_))))
  d[...,i]+=b;return d
MERS={'Mer froide':(pt((1,E_),(1.08,G_)),0,0),'Mer chaude':(pt((1,E_),(1.25,V_),(.25,x18)),0,0),'Mer verte':(pt((1,E_),(1.1,H_),(.4,x21)),0,0),'Grand Océan':(x22,0,0)}
PAYS=np.load(ICI/'pays.npy')
CH=np.stack([ni.gaussian_filter((PAYS==i).astype('f4'),1.1,mode=('nearest','wrap')) for i in range(10)])
def pays(p):
  y=(np.pi/2-np.arcsin(np.clip(p[...,1],-1,1)))/np.pi*1024-.5;x=(np.arctan2(p[...,2],p[...,0])+np.pi)/2/np.pi*2048-.5
  return np.argmax([ni.map_coordinates(c,[y,x%2048],order=1,mode='grid-wrap') for c in CH],0)
CARR={k:np.array(v) for k,v in json.load(open(ICI/'carrefours.json')).items()}
ECH=int(sys.argv[1]) if len(sys.argv)>1 else 1
def globe(c,h,R):
  C,U,Rt=rep(c,h);S=2*R+60;a=ECH;n=S*a;yy,xx=np.mgrid[0:n,0:n];u=((xx+.5)/a-S/2)/R;v=(S/2-(yy+.5)/a)/R;q=u*u+v*v;on=q<1;z=np.sqrt(np.clip(1-q,0,1));p=C*z[...,None]+Rt*u[...,None]+U*v[...,None]
  g=np.where(p@x22>np.cos(np.radians(12.5)),10,pays(p));e_=np.zeros(g.shape,bool);e_[1:]|=g[1:]!=g[:-1];e_[:,1:]|=g[:,1:]!=g[:,:-1];e_=ni.gaussian_filter(e_.astype(float),.55*a)*a
  rl=fbm(p,7,6,3);gy,gx=np.gradient(rl);om=np.clip((gx+gy)*.9*a,-.055,.055);im=C3[g]*(1+om)[...,None]*(.62+.40*z)[...,None];hl=np.clip((-.42*u+.5*v+.76*z),0,1)**9;im=im+(255-im)*(hl*.16)[...,None]
  im=im+(np.array([255,250,235.])-im)*np.clip(e_*1.1,0,.6)[...,None]
  f=eaux(p);wa=np.array([16,58,104.])+np.exp(-np.clip(f,0,99)/2.6)[...,None]*np.array([34,82,92]);wa=wa*(.66+.36*z)[...,None]+(hl*22)[...,None]
  im=np.where((f>0)[...,None],wa,im);im=np.where((np.abs(f)/(np.hypot(*np.gradient(f))+1e-3)<.8*a)[...,None],np.array([252,240,205.])*(.62+.38*z)[...,None],im)
  bg=np.array([5,17,32.])+np.exp(-np.clip(np.sqrt(q)-1,0,9)*26)[...,None]*np.array([24,74,112]);im=np.where(on[...,None],im,bg)
  im=Image.fromarray(im.clip(0,255).astype('u1')).resize((S,S),Image.LANCZOS);D=ImageDraw.Draw(im,'RGBA')
  for k,w in TOUT.items():
    if k=='Eau' and w@C>.9:w=eau_(1,-16)
    if k=='Glace' and c is B['Eau']:w=ve(405,176)
    if w@C<.2:continue
    x,y=S/2+w@Rt*R*(1 if w@C>.9 else .98),S/2-w@U*R*(1 if w@C>.9 else .98);t=42 if w@C>.9 else 30;l=D.textlength(k,font=F(t))/2+14
    D.rounded_rectangle((x-l,y-t*.76,x+l,y+t*.76),14,fill=(6,18,34,220));D.text((x,y),k,font=F(t),fill='white',anchor='mm')
  for k,(w,_,_2) in MERS.items():
    if w@C<.3 or (k!='Grand Océan' and w@C<.7):continue
    q_=loc(x22,A_,0,-17) if k=='Grand Océan' and w@C>.9 else nz(w+NOM[k]);x,y=S/2+q_@Rt*R*(1 if w@C>.9 else .87 if k=='Grand Océan' else 1),S/2-q_@U*R*(1 if w@C>.9 else .87 if k=='Grand Océan' else 1);D.text((x,y),k,font=F(25),fill=(214,238,255),anchor='mm',stroke_width=5,stroke_fill=(14,52,94))
  if x22@C>.3:
    x,y=S/2+x22@Rt*R,S/2-x22@U*R;D.text((x,y),'?',font=F(46 if x22@C>.9 else 26),fill=(255,248,232),anchor='mm',stroke_width=4,stroke_fill=(40,30,66))
  for n_,w in CARR.items():
    if w@C<.12:continue
    x,y=S/2+w@Rt*R*.985,S/2-w@U*R*.985;D.ellipse((x-21,y-21,x+21,y+21),fill=(255,248,232,255),outline=(24,18,10,255),width=4);D.text((x,y),n_,font=F(24),fill=(24,18,10),anchor='mm')
  return im
NOM={k:np.zeros(3) for k in MERS}
R=390;S=2*R+60;im=Image.new('RGB',(2*S+20,3*S+150),(5,17,32));D=ImageDraw.Draw(im)
D.text((S+10,66),'Avva : les mers et l’océan',font=F(60),fill=(255,248,232),anchor='mm')
VUES=(('Eau',-X['21']),('Air',-X['22']),('Feu',-X['22']),('Terre',-X['22']))
import multiprocessing as mp
def vue(i):
  if i==4:return globe(X['22'],B['Air'],R)
  return globe(B[VUES[i][0]],VUES[i][1],R)
if __name__=='__main__':
  with mp.get_context('fork').Pool(4) as po:
    for i,g_ in enumerate(po.imap(vue,range(5))):im.paste(g_,((S+20)//2 if i==4 else (i%2)*(S+20),120+(i//2)*S))
im.save(SORTIE/'Avva-Globe-5-vues.png')
# données à plat : 2048 x 1024, un octet par point, 0-9 pays, 10 île mystérieuse, 255 mer
def tranche(i):return eaux(P[i*128:(i+1)*128])
if __name__=='__main__':
  with mp.get_context('fork').Pool(4) as po:f=np.concatenate(po.map(tranche,range(8)))
  g=np.where(P@x22>np.cos(np.radians(12.5)),10,PAYS);r=np.where(f>0,255,g).astype('u1');r.tofile(SORTIE/'regions.u8')
  a=np.where((f>0)[...,None],np.array([20,66,116]),C3[g]).astype('u1');Image.fromarray(a).save(SORTIE/'Avva-Carte-plate.png')
  A=np.cos(la)[:,None]*np.ones(2048);A/=A.sum();noms=V+['Île mystérieuse'];out=[]
  from scipy.spatial import cKDTree
  q=r[::4,::4];Q=P[::4,::4]
  def fiche(nom,v,**k):return dict(nom=nom,xyz=[round(float(t),6) for t in v],latitude=round(float(np.degrees(np.arcsin(v[1]))),3),longitude=round(float(np.degrees(np.arctan2(v[2],v[0]))),3),**k)
  for i,n in enumerate(noms):
    m=q==i;v=Q[m][cKDTree(Q[~m]).query(Q[m])[0].argmax()] if i<10 else x22
    out.append(fiche(n,v,type='pays' if i<10 else 'île',idRegion=i,couleur='#%02x%02x%02x'%tuple(int(t) for t in C3[i]),terrePourcentDuGlobe=round(float(100*A[r==i].sum()),2)))
  TOUCHE={'15':['Eau','Bois','Sable'],'18':['Eau','Glace','Foudre'],'21':['Eau','Vapeur','Lave']}
  for n,v in CARR.items():out.append(fiche('Carrefour '+n,v/np.linalg.norm(v),type='carrefour',pays=TOUCHE[n]))
  json.dump(out,open(SORTIE/'coordonnees.json','w'),ensure_ascii=False,indent=2)
  for o in out:print(o['nom'],o['latitude'],o['longitude'],o.get('terrePourcentDuGlobe',''))
  print('mer',round(100*A[r==255].sum(),1))
