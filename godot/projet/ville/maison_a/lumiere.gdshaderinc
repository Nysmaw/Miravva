// Soleil et creux calculés à la fabrication. L'ombre tire vers le lavande, comme sur le dessin.
const vec3 CIEL=vec3(.84,.84,1.12);
const vec3 REBOND=vec3(.34,.27,.22);
varying vec3 pos;
varying vec3 dessus;
varying float jour;
vec3 ombre(vec3 n,float creux){
	float c=creux*creux;
	return CIEL*(.60+.14*n.y)*mix(c,creux,.6)+REBOND*(.55-.45*n.y)*creux;
}
uniform vec3 force=vec3(1.);
// Fin trait de plume sur les arêtes, interrompu comme à la main.
float trait(vec3 n,vec3 q){
	vec3 a=abs(n);
	float h=max(a.x,max(a.y,a.z)),b=min(a.x,min(a.y,a.z)),m=a.x+a.y+a.z-h-b;
	float d=h-m;
	float pas=length(dFdx(q))+length(dFdy(q));
	float distance=d*pas/max(fwidth(d),.0001);
	float main_levee=vb(q.xy*4.3+q.z*3.1)*.65+vb(q.zy*11.+q.x*7.)*.35;
	float epais=mix(.004,.013,main_levee)+pas*.3;
	return (1.-smoothstep(epais*.5,epais,distance))*smoothstep(.24,.5,main_levee)*(1.-smoothstep(.012,.03,pas));
}
