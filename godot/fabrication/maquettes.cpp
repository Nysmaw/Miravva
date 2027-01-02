// Filtre hors ligne. Rasteriser chaque pièce indépendamment, pour que
// l'occultation d'une maison ne perce jamais un trou dans la suivante.
// g++ -O3 -std=c++17 maquettes.cpp -o maquettes
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <vector>
using namespace std;
struct P { float x,y,z; };
int main(){
 int n,m,both;
 while(fread(&n,4,1,stdin)==1){
  if(fread(&m,4,1,stdin)!=1 || fread(&both,4,1,stdin)!=1 || n<1 || m<3 || m%3) return 1;
  vector<P> p(n),v(n);
  vector<int> ix(m),out;
  if(fread(p.data(),12,n,stdin)!=size_t(n)||fread(ix.data(),4,m,stdin)!=size_t(m))return 1;
  vector<bool> seen(m/3);
  const int w=640;
  vector<float> depth(w*w);
  vector<int> id(w*w);
  for(int j=0;j<5;j++)for(int k=0;k<32;k++){
   float yaw=(k+.21*j)*M_PI/16,el=(j-2)*.19;
   float s=sin(yaw),c=cos(yaw),a=sin(el),b=cos(el);
   float l=1e5,r=-1e5,t=1e5,u=-1e5;
   for(int i=0;i<n;i++){
    auto [x,y,z]=p[i];float h=s*x+c*z;
    P q={x*c-z*s,b*y-a*h,a*y+b*h};
    l=min(l,q.x);r=max(r,q.x);t=min(t,q.y);u=max(u,q.y);
    v[i]=q;
   }
   for(auto &q:v){q.x=1+(q.x-l)*(w-3)/max(.001f,r-l);q.y=1+(q.y-t)*(w-3)/max(.001f,u-t);}
   fill(depth.begin(),depth.end(),-1e5);
   fill(id.begin(),id.end(),-1);
   for(int i=0;i<m;i+=3){
    auto A=v[ix[i]],B=v[ix[i+1]],C=v[ix[i+2]];
    float bx=B.x-A.x,by=B.y-A.y,cx=C.x-A.x,cy=C.y-A.y;
    float det=bx*cy-cx*by;
    if(abs(det)<1e-6f || (!both && det>0))continue;
    int x0=ceil(min({A.x,B.x,C.x})),x1=max({A.x,B.x,C.x});
    int y0=ceil(min({A.y,B.y,C.y})),y1=max({A.y,B.y,C.y});
    for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){
     float d=((x-A.x)*cy-(y-A.y)*cx)/det,e=((y-A.y)*bx-(x-A.x)*by)/det;
     if(d<0 || e<0 || d+e>1)continue;
     int h=y*w+x;
     float z=A.z+d*(B.z-A.z)+e*(C.z-A.z);
     if(z>depth[h]){depth[h]=z;id[h]=i/3;}
    }
   }
   for(int i:id)if(i>=0)seen[i]=true;
   // Protéger les reliefs fins et les faces presque coplanaires.
   for(int i=0;i<m;i+=3)if(!seen[i/3]){
    auto A=v[ix[i]],B=v[ix[i+1]],C=v[ix[i+2]];
    if(!both && (B.x-A.x)*(C.y-A.y)-(C.x-A.x)*(B.y-A.y)>0)continue;
    P mid={(A.x+B.x+C.x)/3,(A.y+B.y+C.y)/3,(A.z+B.z+C.z)/3};
    for(P point:{mid,A,B,C}){
     int x=int(.85f*point.x+.15f*mid.x+.5f),y=int(.85f*point.y+.15f*mid.y+.5f);
     if(depth[y*w+x]<.85f*point.z+.15f*mid.z+.004f){seen[i/3]=true;break;}
    }
   }
  }
  for(int i=0;i<m;i++)if(seen[i/3])out.push_back(ix[i]);
  int count=out.size();
  if(!count)return 2;
  fwrite(&count,4,1,stdout);fwrite(out.data(),4,count,stdout);
  fprintf(stderr,"%d -> %d\n",m/3,count/3);
 }
}
