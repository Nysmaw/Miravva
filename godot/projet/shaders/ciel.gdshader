shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
#include "commun.gdshaderinc"
uniform vec3 bas:source_color=vec3(.706,.878,.918);uniform vec3 haut:source_color=vec3(.133,.455,.749);uniform vec3 nuage:source_color=vec3(1.,.957,.878);
varying vec3 d;
void vertex(){d=VERTEX;}
void fragment(){
	vec3 v=normalize(d);vec2 u=v.xz/(abs(v.y)+.18);float n=vb(u*1.2+TIME*.01)*.5+vb(u*2.6)*.3+vb(u*5.5)*.2;
	vec3 c=mix(bas,haut,smoothstep(-.02,.65,v.y));
	ALBEDO=mix(c,nuage,smoothstep(.48,.72,n)*smoothstep(.0,.22,v.y)*.85);
}
