shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
// Une vitre peinte : une pièce chaude derrière, deux rideaux, et le ciel qui se reflète.
uniform bool croisillons=false;
uniform float chaud=0.;   // 1 = salle éclairée, vitres dorées
varying vec2 p;varying vec3 t;varying vec3 l;varying vec3 n;varying vec3 u;varying float ao;
void vertex(){p=UV;t=COLOR.rgb;ao=COLOR.a;l=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=normalize(MODEL_NORMAL_MATRIX*NORMAL);u=normalize(cross(vec3(0,1,0),n));}
void fragment(){
	float w=t.x,h=t.y*4.;vec3 r=normalize(l-CAMERA_POSITION_WORLD),m=normalize(n);
	float z=max(.12,-dot(r,m));vec2 d=vec2(dot(r,normalize(u)),r.y)/z;d=clamp(d,vec2(-1.6),vec2(1.6));
	// La pièce, vue en profondeur.
	vec2 q=p+d*.9;float s=hb(floor(l.xz*.8+n.xz*3.)+floor(l.y*.5));
	vec3 k=mix(vec3(.04,.14,.17),vec3(.34,.38,.30),smoothstep(-.3,h*1.1,q.y));
	k+=vec3(1.1,.66,.24)*exp(-2.8*length((q-vec2((s-.5)*w,h*.72))*vec2(1.,1.25)));
	vec2 e=abs(q-vec2((.5-s)*w*1.5,h*.42));k=mix(k,vec3(.16,.07,.035),step(e.x,.26)*step(e.y,.2)*.7);
	k=mix(k,vec3(1.25,.72,.22)*(.62+.5*exp(-2.2*length((q-vec2((s-.5)*w,h*.6))*vec2(1.,1.3)))),chaud*.72);k=mix(k,vec3(.16,.07,.035),chaud*step(e.x,.26)*step(e.y,.2)*.55);
	// Les rideaux, ouverts et retenus à mi-hauteur.
	vec2 c=p+d*.07;float v=c.y/h,b=w*mix(.60+.18*smoothstep(.45,0.,v),.30,smoothstep(.42,1.,v)*smoothstep(.42,1.,v));
	float a=smoothstep(b-.012,b+.012,abs(c.x))*(1.-step(.5,t.z));
	float pli=.5+.5*sin((abs(c.x)-b)*62./(.6+w)+v*2.);vec3 ri=mix(vec3(.74,.60,.46),vec3(1.15,1.06,.92),pli*.75+.25)*(.72+.28*v);
	ri*=1.-.45*exp(-60.*abs(v-.42));k=mix(k,ri,a);k*=mix(.72,1.,smoothstep(0.,.07,min(w-abs(p.x),p.y)));
	// Le ciel et les nuages dans la vitre.
	vec3 f=reflect(r,m);vec2 g=f.xz/(abs(f.y)+.35);vec3 ci=mix(vec3(.22,.80,.90),vec3(.06,.46,.78),clamp(f.y*1.3,0.,1.));
	ci=mix(ci,vec3(.96,.97,.95),smoothstep(.48,.78,vb(g*1.5+l.xz*.12)*.7+vb(g*4.)*.3)*.55);
	float fr=(.50-.30*chaud)+.38*pow(1.-z,2.2);float x=fract((p.x*.8+p.y)*.62+s);float ec=smoothstep(.30,.34,x)*smoothstep(.50,.46,x)+.6*smoothstep(.54,.56,x)*smoothstep(.61,.59,x);
	k=mix(k,ci,clamp(fr+ec*.13,0.,.85)*mix(1.,.32,a));
	k*=mix(.62,1.,smoothstep(.1,.7,ao));ALBEDO=k*.55;EMISSION=k*.55+chaud*vec3(.62,.30,.06)*(1.-.45*a)*smoothstep(0.,.05,min(w-abs(p.x),p.y))*(.75+.5*exp(-2.*length(p-vec2(0.,h*.5))/w));ROUGHNESS=1.;
	if(croisillons){
		float barre = t.z>.5 ? abs(p.y-h*.72) : min(abs(p.y-h*.36),abs(p.y-h*.66));
		float distance_bois = min(abs(p.x)-.03, barre-.022);
		float aa=max(.002,fwidth(distance_bois)*.5);
		float vitrage = smoothstep(-aa,aa,distance_bois);
		ALBEDO=mix(vec3(.26,.08,.026),ALBEDO,vitrage);
		EMISSION*=vitrage;
	}
}
