"""Maison B aux Écluses, façade à -138 degrés. Python, numpy, scipy et vtk."""
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter,map_coordinates
from vtkmodules.vtkCommonDataModel import vtkImageData
from vtkmodules.vtkFiltersCore import vtkFlyingEdges3D
from vtkmodules.util.numpy_support import numpy_to_vtk,vtk_to_numpy
import sys
V=.036
H=3.12
N=15
ax=[np.arange(a,b,V,dtype='f') for a,b in [(-4.95,3.55),(-.38,7.88),(-3.15,5.58)]]
x,y,z=np.ix_(*ax)
def joint(a,b,k=.08):
    return np.minimum(a,b)-.25/k*np.maximum(k-np.abs(a-b),0)**2
def coupe(a,b,k=.06):return -joint(-a,b,k)
def boite(a,b,c,d,e,f,r=.08):
    u=np.maximum(a-x,x-b)+r
    v=np.maximum(c-y,y-d)+r
    w=np.maximum(e-z,z-f)+r
    return np.sqrt(np.maximum(u,0)**2+np.maximum(v,0)**2+np.maximum(w,0)**2)+np.minimum(np.maximum(np.maximum(u,v),w),0)-r
m=boite(-2.51,3.08,-.24,H,-2.75,2.75,.145)
def ajoute(*args,k=.08):
    global m
    m=joint(m,boite(*args),k)
# Palier et étage. La voûte est un demi-cylindre extrudé vers le fond.
ajoute(-4.12,-2.20,-.23,H,-2.68,1.31,.13,k=.16)
u=np.hypot(x+1.93,np.maximum(y-5.88,0))-1.33
m=joint(m,coupe(coupe(u,-np.maximum(-2.64-z,z-.0),.14),y-2.6),.1)
ajoute(-.72,2.71,2.56,5.81,-2.64,.66,.114,k=.1)
# Très léger relief de l'acrotère en périphérie du toit plat.
m=coupe(m,boite(-.50,2.53,5.70,6.32,-2.46,.48,.06),.04)
ajoute(-2.48,3.08,2.60,H+.90,2.39,2.746,.145,k=.027)
ajoute(2.72,3.08,2.61,H+.90,-2.69,2.72,.155,k=.028)
ajoute(-2.49,-2.14,2.61,H+.90,1.54,2.7,.15)
# Percements profonds et bords usés.
for a,b,c,d,e,f in [(.02,1.28,H+.015,5.29,.31,1.01),(-2.15,-1.56,4.23,5.10,-.32,.42),
                    (.99,1.68,1.32,2.37,2.39,3.15),(2.73,3.43,1.44,2.35,-1.05,-.56)]:
    m=coupe(m,boite(a,b,c,d,e,f,.044),.106)
# Les sections d'une marche suivent les deux rives de la volée.
def profil(t):
    return CubicSpline([0,.17,.34,.57,.79,1],[-1.08,-1.14,-1.77,-3.10,-3.34,-3.31],bc_type='clamped')(t)
def gauche(t):return profil(t)-.82-.24*(1-t)**3-.15*np.sin(t*np.pi)**2
def droite(t):return profil(t)+.82+.24*(1-t)**3
def profondeur(t):return 5.08-3.85*t
# Calcul limité aux voxels qui bordent chacune des marches.
for i in range(N):
    t=i/N
    sel=np.where((ax[2]<profondeur(t)+.28)&(ax[2]>profondeur((i+1)/N)-.39))[0]
    sl=slice(sel[0],sel[-1]+1)
    g=z[:,:,sl]
    p=np.clip((5.08-g)/3.85,0,1)
    lo=gauche(p)
    hi=np.maximum(-2.44,droite(p))
    v=np.maximum(-.18-y,y-H*(i+1)/N)
    w=np.maximum(profondeur((i+1)/N)-.105-g,g-profondeur(t))
    # Nez adouci. Le point bas du limon intérieur rejoint la façade.
    u=np.maximum(lo-x,x-hi)
    if i>=4:u=np.maximum(lo-x,x-np.maximum(hi,-.05-2.35*np.clip((p-.27)/.33,0,1)**1.35))
    forme=-joint(joint(-u,-v,.084),-w,.084)
    m[:,:,sl]=joint(m[:,:,sl],forme,.045)
# Murets pleins, sommet de section ronde, extrémités en demi-lune.
def rampe(points,largeur):
    global m
    courbe=CubicSpline(np.arange(len(points)),points)
    pts=courbe(np.linspace(0,len(points)-1,len(points)*16))
    distance=np.full((x.size,1,z.size),100,dtype='f')
    hauteur=np.zeros_like(distance)
    for (a,b,h),(d,e,l) in zip(pts,pts[1:]):
        p=np.clip(((x-a)*(d-a)+(z-b)*(e-b))/((d-a)**2+(e-b)**2),0,1)
        dist=(x-a-p*(d-a))**2+(z-b-p*(e-b))**2
        hauteur=np.where(dist<distance,h+p*(l-h),hauteur).astype('f')
        distance=np.minimum(distance,dist).astype('f')
    mur=np.sqrt(distance+np.maximum(0,y-hauteur)**2)-largeur
    m=joint(mur,m,.096)
ext=[(gauche(t),profondeur(t),h) for t,h in [(0,1.00),(.13,1.44),(.26,1.82),(.4,2.07),(.55,2.65),(.7,3.17),(.84,3.66),(1,3.88)]]
rampe(ext+[(-4.12,.52,3.90),(-3.97,-.04,3.93),(-3.25,-.32,4.02)],.194)
rampe([(-.02,5.08,.10),(-.025,4.93,.48),(-.025,4.6,.81),(-.05,4.13,.97),(-.26,3.71,1.03),(-.91,3.32,1.07)],.19)
# Même usure à deux échelles que la maison à la treille.
for taille,amplitude in [(.42,.012),(.10,.0037)]:
    bruit=gaussian_filter(np.random.default_rng(int(taille*100)).standard_normal(m.shape,dtype=np.float32),taille/V)
    m+=bruit*(amplitude/bruit.std())
m=np.maximum(m,-.10-y)
# Extraction d'une unique isosurface. Normales lissées par le gradient.
image=vtkImageData()
image.SetDimensions(*m.shape)
image.SetSpacing(V,V,V)
orig=np.array([a[0] for a in ax])
image.SetOrigin(*orig)
image.GetPointData().SetScalars(numpy_to_vtk(m.ravel(order='F'),deep=True))
iso=vtkFlyingEdges3D()
iso.SetInputData(image)
iso.SetValue(0,0.)
iso.Update()
from vtkmodules.vtkFiltersCore import vtkQuadricDecimation
reduction=vtkQuadricDecimation()
reduction.SetInputConnection(iso.GetOutputPort())
reduction.SetTargetReduction(.885)
reduction.Update()
poly=reduction.GetOutput()
v=vtk_to_numpy(poly.GetPoints().GetData())
f=vtk_to_numpy(poly.GetPolys().GetConnectivityArray()).reshape(-1,3)
q=((v-orig)/V).T
g=gaussian_filter(m,.84)
n=np.stack([map_coordinates(np.gradient(g,V,axis=i),q,order=1) for i in range(3)],axis=1)
n/=np.maximum(1e-6,np.linalg.norm(n,axis=1)[:,None])
a,b,c=v[f[:1000]].transpose(1,0,2)
if np.sum(np.cross(b-a,c-a)*n[f[:1000,0]])>0:f=f[:,::-1]
ao=np.zeros(len(v))
for rayon in (.08,.23,.55):
    field=gaussian_filter(np.clip(m,-rayon,rayon),rayon/V*.67)
    ao+=np.clip(-map_coordinates(field,q,order=1)/rayon,0,1)

def lumiere(v,n):
    # La route du pays place le soleil en (-1,1.45,-.55). Conversion dans le repère local.
    direction=np.array([.375,1.45,1.078])
    direction/=np.linalg.norm(direction)
    depart=v+.025*n
    soleil=np.ones(len(v))
    for distance in np.geomspace(.055,8.,95):
        p=((depart+direction*distance-orig)/V).T
        d=map_coordinates(m,p,order=1,mode='constant',cval=4)
        soleil=np.minimum(soleil,np.clip(.5+d/(.025+distance*.029),0,1))
    return soleil

def sauver(nom,points,normales,couleurs,uv,indices,occlusion):
    l=np.stack([lumiere(points,normales),occlusion],1)
    with open(sys.argv[1]+'/'+nom+'.bin','wb') as out:
        for array,dtype in [([len(points),indices.size],'i'),(points,'f'),(normales,'f'),(couleurs,'f'),(uv,'f'),(l,'f'),(indices,'i')]:
            np.asarray(array,dtype=dtype).tofile(out)
sauver('mur',v,n,np.zeros((len(v),4)),np.zeros((len(v),2)),f,np.clip(1.-ao*.46,.46,1.))
def portee(v,f,sortie):
    from PIL import Image,ImageDraw,ImageFilter
    masque=Image.new("L",(1024,1024))
    dessin=ImageDraw.Draw(masque)
    p=v[:,[0,2]]-v[:,1:2]*np.array([.375,1.078])/1.45
    for tri in ((p[f]+10)*51.2).astype(int).reshape(-1,6).tolist():
        dessin.polygon(tri,fill=255)
    masque.filter(ImageFilter.GaussianBlur(5)).resize((512,512)).save(sortie+'/portee.png')
    # Projection du mur sur le terrain local.
if len(sys.argv)>2:
    portee(v,f,sys.argv[2])
    import pieces
    pieces.atlas(sys.argv[2]+'/bractees.png')
    for nom,part in [('pieces',pieces.bois),('vigne',pieces.feuillage)]:
        data=np.column_stack([part[k] for k in ('p','n','c','u')]).astype('f')
        pts,ids=np.unique(data,axis=0,return_inverse=True)
        p,n,c,uv=np.split(pts,[3,6,10],axis=1)
        d=map_coordinates(g,((p-orig)/V).T,order=1,mode='constant',cval=1.)
        sauver(nom,p,n,c,uv,ids.reshape(-1,3)[:,::-1],.71+.28*np.clip(d/.23,0,1))
