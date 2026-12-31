shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://shaders/commun.gdshaderinc"
void fragment(){
 vec2 p=UV;
 float t=TIME;
 float n=vb(p*1.8);
 float ride=vb(p*vec2(4.,8.)+vec2(t,-.85*t));
 vec2 q=p+vec2(1.3*n,.8*vb(p*1.65))*.37;
 vec2 carre=vec2(q.x*.166+.064*sin(q.y*.92),q.y*.143+.079*sin(q.x*.78));
 vec2 v=abs(fract(carre)-.5);
 float ligne=.50-length(v*vec2(.93,.99));
 float berge=min(min(p.x,24.-p.x),ligne*4.2)+.09*(ride-.5);
 vec3 c=mix(vec3(.012,.29,.39),vec3(.11,.82,.77),.43*ride+.5*n);
 c=mix(c,vec3(.7,1.,.91),.49*(1.-smoothstep(.1,1.3,berge)));
 vec2 cellule=floor(p*2.6);
 float cycle=fract(t*.75+hb(cellule));
 float bulle=length(fract(p*2.6)-.5);
 float anneau=1.-smoothstep(.01,.064,abs(bulle-.39*cycle));
 c+=.55*anneau*(1.-cycle)*step(.58,hb(cellule));
 vec3 sel=mix(vec3(.36,.195,.118),vec3(.99,.88,.62),.46*n+.34*ride+.19*smoothstep(-.2,.08,berge));
 ALBEDO=mix(sel,c,smoothstep(.024,.135,berge));
}
