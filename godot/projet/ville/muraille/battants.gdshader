shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/commun.gdshaderinc"

// UV en mètres, depuis le joint central. Ferrures peintes sur les
// deux parements pour limiter le coût des détails à courte distance.
void fragment(){
	vec2 p=vec2(abs(UV.x),UV.y);
	float colonne=p.x*3.16;
	float n=floor(colonne);
	float u=fract(colonne);
	float rainure=min(u,1.-u);
	float grain=vb(vec2(p.x*34.,p.y*1.7));
	float veine=sin(p.x*126.+grain*8.+sin(3.*p.y+n)*1.7);
	vec3 bois=mix(vec3(.30,.103,.033),vec3(.69,.326,.095),hb(vec2(n,sign(UV.x)))*.52+grain*.48);
	bois*=.88+.09*veine+.09*vb(p*80.);
	bois*=.35+.65*smoothstep(.002,.047,rainure);
	bois+=vec3(.095,.046,.014)*(1.-smoothstep(.0,.028,abs(u-.054)));
	float h=min(abs(p.y-1.08),min(abs(p.y-3.24),abs(p.y-4.46)));
	if(h<.175){
		bois=vec3(.43,.164,.043)*(.76+.4*vb(p.yx*vec2(44.,2.)));
		bois*=.5+.5*smoothstep(.0,.033,.175-h);
	}
	float fer=min(abs(p.y-1.08),abs(p.y-3.24));
	float pointe=length(vec2(p.x-.63,fer));
	bool bande=(fer<.065+.017*p.x && p.x>.64)||pointe<.122;
	float plaque=length((p-vec2(.39,2.38))*vec2(1.,.73));
	vec3 acier=vec3(.083,.069,.061)*(.84+.18*grain);
	if(bande||plaque<.146)bois=acier*(.85+.65*smoothstep(.06,.099,fer));
	float clou=length(vec2(mod(p.x-.63+.213,.426)-.213,fer));
	if(bande && clou<.043)bois=vec3(.62,.346,.104)*(.65+.4*(1.-clou/.043));
	if(p.x<.025)bois*=.23;
	if(UV.x>9.)bois=mix(acier,vec3(.62,.39,.14),smoothstep(.115,.17,UV.x-10.)*(.65+UV.y*2.));
	ALBEDO=bois*(.68+.32*smoothstep(.1,2.4,p.y))*(.92+.08*NORMAL.z);
}
