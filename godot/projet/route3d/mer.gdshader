shader_type spatial;
render_mode unshaded,fog_disabled;
#include "res://shaders/commun.gdshaderinc"
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 u=w.xz;
 float t=TIME*.54;
 float cote=-u.x-99.+2.5*sin(u.y*.09);
 float estuaire=smoothstep(-6.,2.,cote);
 float banc=1.-smoothstep(2.,39.,cote);
 float fleuve=abs(u.y+90.+2.*sin(u.x*.14)*smoothstep(3.,16.,abs(u.x)));
 float a=vb(u*vec2(.45,1.35)+vec2(t*.28,t*.09));
 float b=vb(u*vec2(1.05,3.8)-vec2(t*.41,t*.17));
 float houle=sin(.91*cote+t+u.y*.23+1.48*a);
 float f=a*.6+b*.4+.081*houle;
 vec3 large=mix(vec3(.015,.49,.59),vec3(.10,.80,.79),f);
 vec3 lagon=mix(vec3(.015,.56,.64),vec3(.17,.91,.82),f);
 vec3 riviere=mix(vec3(.02,.36,.45),vec3(.09,.70,.65),smoothstep(.20,.80,f));
 vec3 c=mix(riviere,mix(large,lagon,banc),estuaire);
 vec2 regard=normalize(u-CAMERA_POSITION_WORLD.xz+vec2(.0001));
 float reflet=pow(max(0.,dot(regard,normalize(vec2(-.54,-1.)))),12.);
 float rides=1.-smoothstep(0.,.09,abs(f-.64));
 c+=vec3(1.,.92,.68)*(.23*reflet+(.2+1.24*reflet)*rides*smoothstep(.35,.68,b));
 float bord=cote-.55*sin(t*1.25+u.y*.34)-1.35*(a-.5);
 float ecume=1.-smoothstep(.45,2.1,bord);
 ecume+=.55*(1.-smoothstep(.04,.52,abs(bord-2.95-.64*houle)));
 float mousse=mix(smoothstep(3.64,4.7,fleuve),ecume,estuaire);
 c=mix(c,vec3(.91,.995,.96),clamp(mousse*(.61+.56*b),0.,1.));
 float haze=smoothstep(86.,310.,length(VERTEX))*.72;
 ALBEDO=mix(c,vec3(.69,.86,.89),haze);
}
