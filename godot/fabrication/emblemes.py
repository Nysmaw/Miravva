# Calque les quatre emblèmes sur l'image de Pierre : python3 emblemes.py image.png  (écrit emblemes.json)
import cv2,json,sys,os,numpy as np
i=cv2.imread(sys.argv[1]);h,w=i.shape[:2];e=w/1254
b,g,r=[i[...,k].astype(int) for k in range(3)]
tq=((g>130)&(r<110)).astype(np.uint8);bl=((r<90)&(g<70)&(b>50)).astype(np.uint8)
Z=dict(sentinelles=(200,70,545,450),eclaireurs=(705,70,1050,450),speciales=(110,680,560,1000),commandants=(690,680,1150,1085));O={}
for n,(x0,y0,x1,y1) in Z.items():
    x0,y0,x1,y1=[int(v*e) for v in(x0,y0,x1,y1)];cx,cy=(x0+x1)/2,(y0+y1)/2;s=max(x1-x0,y1-y0);O[n]={}
    for k,m in(('goutte',tq),('trait',bl)):
        c,hi=cv2.findContours(m[y0:y1,x0:x1],cv2.RETR_CCOMP,cv2.CHAIN_APPROX_NONE);R=[]
        for q,t in zip(c,hi[0]):
            if cv2.contourArea(q)<150*e*e:continue
            a=cv2.approxPolyDP(q,1.1*e,True)[:,0];R.append(dict(trou=bool(t[3]>=0),p=[[round(float((x+x0-cx)/s),4),round(float(-(y+y0-cy)/s),4)] for x,y in a]))
        O[n][k]=R;print(n,k,[(r_['trou'],len(r_['p'])) for r_ in R])
json.dump(O,open(os.path.dirname(os.path.abspath(__file__))+'/emblemes.json','w'))
