shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "res://shaders/commun.gdshaderinc"
uniform float graine;
uniform float pression;
void fragment(){
 float t=TIME*.49+graine;
 float y=1.-UV.y;
 vec2 p=vec2(UV.x*4.,UV.y*5.+t);
 float b=vb(p)+.44*vb(p*2.7+vec2(0.,t));
 float largeur=.13+.33*y;
 float d=abs(UV.x-.5-.085*sin(7.*y+t)-.09*(b-.7));
 float vapeur=(1.-smoothstep(.0,largeur,d))*smoothstep(.0,.13,y)*(1.-smoothstep(.28,1.,y));
 float jet=(1.-smoothstep(.016,.052+.1*y,d))*(1.-smoothstep(pression*.4,pression*.8+.01,y))*pression;
 ALBEDO=mix(vec3(.93,.88,.82),vec3(.6,1.,1.),jet);
 ALPHA=clamp(vapeur*(.21+.55*b)+jet*.94,0.,.95);
}
