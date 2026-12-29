#include<bits/stdc++.h>
using namespace std;
struct P{float x,y,z;
P operator+(P b)const{return{x+b.x,y+b.y,z+b.z};}
P operator*(float v)const{return{x*v,y*v,z*v};}
float dot(P b)const{return x*b.x+y*b.y+z*b.z;}
P norm(){return *this*(1/sqrtf(dot(*this)));}
};
P v[10]={{1,1,1},{1,-1,-1},{-1,1,-1},{-1,-1,1}};
float a[128][128][128];
float ler(float x,float y,float f){return x+(y-x)*f;}
float sm(float x){return x*x*(3-2*x);}
float noise(P p){p=p+P{2048,2048,2048};int i=p.x,j=p.y,k=p.z;float x=sm(p.x-i),y=sm(p.y-j),z=sm(p.z-k);
auto row=[&](int i,int j){auto b=a[i&127][j&127];return ler(b[k&127],b[(k+1)&127],z);};
return ler(ler(row(i,j),row(i,j+1),y),ler(row(i+1,j),row(i+1,j+1),y),x);}
const int W=2048,H=W/2,N=W*H;
float h[N],wt[N][10],w[N],target[]={.30,.65,.80,.90,.55,.45,.75,.60,.85,.80};unsigned char id[N];
int main(int argc,char**argv){
mt19937 gen(atoi(argv[1]));for(auto&b:a)for(auto&c:b)for(auto&d:c)d=uniform_real_distribution<float>(-1,1)(gen);
int l=4;for(int i=0;i<4;i++){v[i]=v[i].norm();for(int j=0;j<i;j++)v[l++]=(v[i]+v[j]).norm();}
for(int n=0;n<N;n++){
float u=((n%W+.5)/W-.5)*2*M_PI,t=(.5-(n/W+.5)/H)*M_PI;
w[n]=cosf(t);P p={cosf(u)*w[n],sinf(t),sinf(u)*w[n]};
float sum=0,m=-2;
for(int j=0;j<10;j++){float d=p.dot(v[j]);if(d>m)m=d,id[n]=j;sum+=wt[n][j]=expf(6*(d-1));}
for(auto&f:wt[n])f/=sum;
P q=p+P{noise(p*3),noise(p*3+P{15,0,0}),noise(p*3+P{0,14,0})}*.19;
float f=2.7,b=1;for(int j=0;j<9;j++){h[n]+=noise(q*f)*b;f*=2.07;b*=.61;}
h[n]+=1.55*expf(125*(m-1));}
for(int r=0;r<11;r++){double tot[10]={},s[10]={};for(int n=0;n<N;n++){tot[id[n]]+=w[n];if(h[n]>0)s[id[n]]+=w[n];}
float adj[10];for(int j=0;j<10;j++)adj[j]=(target[j]-s[j]/tot[j])*1.9;
for(int n=0;n<N;n++)for(int j=0;j<10;j++)h[n]+=wt[n][j]*adj[j];}
fwrite(h,4,N,stdout);fwrite(id,1,N,stdout);
}
