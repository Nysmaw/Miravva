#define main notused
#include "terre.cpp"
#undef main
P tex[N];
P mix(P a,P b,float t){return a+(b+a*(-1))*clamp(t,0.f,1.f);}
int main(int argc,char**argv){
fread(h,4,N,stdin);mt19937 rnd(0);
for(int i=0;i<N;i++){float t=h[i],g=uniform_real_distribution<float>(-1,1)(rnd);
P c=mix({8,39,73},{23,101,132},(t+1.25)/1.07);
c=mix(c,{74,187,183},(t+.2)/.17);c=mix(c,{176,233,206},(t+.032)/.03);
if(t>0){c=mix({255,225,164},{177,186,113},t/.115);c=mix(c,{98,150,99},(t-.11)/.34);c=mix(c,{54,107,84},(t-.45)/.72);}
tex[i]=c+P{1,1,1}*(g*(t>0?10:4));}
int S=atoi(argv[1]),L=atoi(argv[2]);vector<unsigned char>buf(S*S*3);
for(int f=0;f<L*4;f++){
int k=f/L;float t=sm(clamp((f%L*1.f/L-.1f)/.8f,0.f,1.f)),angle=acosf(-1.f/3);
P F=(v[k]*sinf(angle*(1-t))+v[(k+1)%4]*sinf(angle*t)).norm(),R=P{F.z,0,-F.x}.norm(),U={F.y*R.z,F.z*R.x-F.x*R.z,-F.y*R.x};
for(int j=0;j<S*S;j++){
float a=((j%S+.5)/S-.5)/.457,b=(.5-(j/S+.5)/S)/.457,r=sqrtf(a*a+b*b);P c=P{7,18,33}+P{9,36,51}*expf(-12*fabsf(1-r));
if(r<=1){float z=sqrtf(1-r*r);P p=F*z+R*a+U*b;
float x=(atan2f(p.z,p.x)/6.2831853+.5)*W-.5,y=clamp(float(acosf(clamp(p.y,-1.f,1.f))/M_PI*H-.5),0.f,H-1.001f);
int X=floorf(x),Y=y;
auto row=[&](int i){return mix(tex[i*W+(X&(W-1))],tex[i*W+((X+1)&(W-1))],x-X);};
c=mix(row(Y),row(Y+1),y-Y)*(.71+.34*z+.15*b-.095*a);
c=mix(c,{142,214,228},powf(1-z,4)*.79);}
for(auto val:{0,1,2})buf[j*3+val]=clamp((&c.x)[val],0.f,255.f);}
fwrite(buf.data(),1,buf.size(),stdout);}
}
