shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "res://shaders/commun.gdshaderinc"
uniform float graine;
uniform float pression;
void fragment(){
 float t=TIME*.78+graine;
 float y=1.-UV.y;
 vec2 p=vec2(UV.x*5.,UV.y*6.+t);
 float b=vb(p)+.41*vb(p*2.7+vec2(0.,t));
 float d=abs(UV.x-.5-.066*sin(6.*y+t)-.12*(b-.7));
 float vapeur=(1.-smoothstep(.01,.19+.26*y,d))*smoothstep(.0,.13,y)*(1.-smoothstep(.37,.99,y));
 float jet=(1.-smoothstep(.051,.116+.18*y,d))*(1.-smoothstep(.29,.77,y))*pression;
 ALBEDO=mix(vec3(.89,.849,.796),vec3(1.,.992,.98),.45+.55*pression);
 ALPHA=clamp(vapeur*(.30+.73*b)+jet*.93,0.,.97);
}
