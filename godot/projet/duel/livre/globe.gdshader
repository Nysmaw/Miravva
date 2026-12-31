shader_type canvas_item;
render_mode unshaded;
uniform vec3 droite;
uniform vec3 haut;
uniform vec3 face;
uniform float zoom;
// Atlas original de jeu.js, faces +X -X +Y puis -Y +Z -Z.
vec2 atlas(vec3 n){
 vec3 a=abs(n);
 vec2 p;
 float f;
 if(a.x>=max(a.y,a.z)){p=vec2(-sign(n.x)*n.z,-n.y)/a.x; f=n.x>0.?0.:1.;}
 else if(a.y>=a.z){p=vec2(n.x,sign(n.y)*n.z)/a.y;f=n.y>0.?2.:3.;}
 else{p=vec2(sign(n.z)*n.x,-n.y)/a.z;f=n.z>0.?4.:5.;}
 return (vec2(mod(f,3.),floor(f/3.))+clamp(.5*p+.5,vec2(.0005),vec2(.9995)))/vec2(3.,2.);
}
void fragment(){
 vec2 q=(UV-.5)*vec2(2.,-2.)/zoom;
 float r=length(q);
 float z=sqrt(max(0.,1.-r*r));
 vec3 c=texture(TEXTURE,atlas(droite*q.x+haut*q.y+face*z)).rgb*(.64+.4*z);
 c+=(1.-c)*pow(clamp(dot(vec3(q,z),vec3(-.42,.5,.76)),0.,1.),9.)*.14;
 float glow=exp(-max(0.,r-1.)*22.)*.75;
 COLOR=mix(vec4(c,1.),vec4(.14,.42,.66,glow),smoothstep(.993,1.,r));
}
