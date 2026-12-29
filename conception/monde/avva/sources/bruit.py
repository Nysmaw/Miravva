"""Repères géométriques et bruit partagés par globe.py."""
import numpy as np
from scipy import ndimage as ni
from PIL import Image,ImageDraw,ImageFont
s=3**-.5
B={'Eau':(s,s,s),'Air':(s,-s,-s),'Feu':(-s,s,-s),'Terre':(-s,-s,s)};X={'15':(s,-s,s),'18':(s,s,-s),'21':(-s,s,s),'22':(-s,-s,-s)}
M={'Glace':(1,0,0),'Vapeur':(0,1,0),'Foudre':(0,0,-1),'Bois':(0,0,1),'Sable':(0,-1,0),'Lave':(-1,0,0)};PAR={'Glace':('Eau','Air'),'Vapeur':('Eau','Feu'),'Foudre':('Air','Feu'),'Bois':('Eau','Terre'),'Sable':('Air','Terre'),'Lave':('Feu','Terre')}
B,X,M=[{k:np.array(v,float) for k,v in d.items()} for d in (B,X,M)];TOUT={**B,**M}
def rep(c,h):
  c=c/np.linalg.norm(c);u=h-c*(h@c);u/=np.linalg.norm(u);return c,u,np.cross(-c,u)
VOL=[np.random.default_rng(i).normal(size=(48,48,48)) for i in range(9)]
def noise(p,f,i):
  q=(p*f+20.3)%48;return ni.map_coordinates(VOL[i],[q[...,0],q[...,1],q[...,2]],order=1,mode='grid-wrap')
def fbm(p,f,n,i=0,g=.52):return sum(g**k*noise(p,f*2.07**k,(i+k)%9) for k in range(n))
F=lambda z:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',z)
