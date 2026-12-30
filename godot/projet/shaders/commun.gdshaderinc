global uniform vec3 heros;
float hb(vec2 p){p=fract(p*vec2(.1031,.1030));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x);}
float vb(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hb(i),hb(i+vec2(1,0)),f.x),mix(hb(i+vec2(0,1)),hb(i+1.),f.x),f.y);}
// Trame qui ouvre une fenêtre ronde quand un objet passe entre la caméra et le héros.
bool cache(vec3 v,vec3 h,vec2 px){
	float t=v.z-h.z;if(t<.9)return false;
	vec2 d=v.xy/v.z-h.xy/h.z;float r=length(d)*-h.z;
	float k=smoothstep(1.1,2.3,r);
	return fract(52.9829189*fract(dot(floor(px),vec2(.06711056,.00583715))))>k;
}
