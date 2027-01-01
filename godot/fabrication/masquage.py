"""Visibilité conservative, grille caméra de 1 m. NumPy, après masquage.gd."""
from pathlib import Path
import json
import numpy as np

ici = Path(__file__).parent
signature, maisons = json.loads((ici/'volumes.tmp').read_text())
assert len(maisons)<=63
z,x=np.mgrid[-70:90,-80:80]
table=np.zeros(x.shape,dtype='<u8')
# Demi-largeur, profondeur min/max et hauteur des volumes opaques.
# Exclure porches, vérandas, toits, galeries et bassin.
murs={
    'Volets':(2.12,-2.8,2.8,8.05),'Terrasse':(2.12,-2.8,2.8,5.4),
    'Tourelle':(3.82,-3.3,3.3,9.),'Loggia':(3.8,-3.3,1.56,9.),
    'PanCoupe':(2.8,-2.8,1.1,9.2),'Patio':(4.7,-4.3,-1.,6.1),
    'Villa':(4.7,-4.3,-2.,9.3),'Jardin':(3.7,-4.2,1.7,7.5),
    'ChezToi':(1.48,-1.5,1.5,5.),'AtelierLou':(1.48,-1.5,1.5,5.)
}
for n in ('MaisonNord','MaisonNordEst','MaisonEst','MaisonProspecteur'):
    murs[n]=(2.,-2.6,2.6,5.1)
for n in ('Voilier','Ceramiste','Tonnelier'):
    murs[n]=(2.75,-3.25,1.75,6.1)
for n in ('Epicier','Verrier','Drapier'):
    murs[n]=(3.3,-2.8,1.75,6.4)

for i,(nom,a,b,r,_) in enumerate(maisons):
    if nom=="Loggia":continue
    cle=nom.rstrip('0123456789')
    if cle not in murs: continue
    l,d,f,h=murs[cle]
    c,s=np.cos(r),np.sin(r)
    u=(x+.5-a)*c-(z+.5-b)*s
    v=(x+.5-a)*s+(z+.5-b)*c-(d+f)/2
    marge=.51*(abs(c)+abs(s))
    for U,V,L,D in [(u,v,l,(f-d)/2),(v,u,(f-d)/2,l)]:
        for signe in (-1,1):
            # Plan parallèle à la façade entre la cellule et le bâtiment caché.
            W=V*signe-D
            idx=np.where((W>marge+.6)&(W<50)&(abs(U)<L+W*3))
            for j,(_,_,_,_,coins) in enumerate(maisons):
                if i==j: continue
                X,Y,Z=np.array(coins).T
                A=(X-a)*c-(Z-b)*s
                B=(X-a)*s+(Z-b)*c-(d+f)/2
                if U is v: A,B=B,A
                T=D-B*signe
                if min(T)<=.2: continue
                # Borner toutes les intersections, pour les 8 sommets de chaque
                # boîte et toute la cellule caméra, y compris les diagonales.
                w=W[idx]
                lo=(w-marge)/(w-marge+max(T))
                hi=(w+marge)/(w+marge+min(T))
                ok=(1.5+(min(Y)-1.5)*hi>.08)&(4.5+max(0,max(Y)-4.5)*hi<h)
                for t in (lo,hi):
                    ok &= (U[idx]-marge)*(1-t)+min(A)*t > -L
                    ok &= (U[idx]+marge)*(1-t)+max(A)*t < L
                table[idx] |= ok.astype('<u8')<<j
with (ici/'../projet/ville/masquage.bin').open('wb') as out:
    out.write(int(signature).to_bytes(4,'little'))
    table.tofile(out)
print(np.count_nonzero(table),'cellules avec masquage')
