// Soleil et creux calculés à la fabrication. L'ombre tire vers le lavande, comme sur le dessin.
const vec3 CIEL=vec3(.74,.75,1.06);
const vec3 REBOND=vec3(.34,.27,.22);
varying vec3 pos;
varying vec3 dessus;
varying float jour;
vec3 ombre(vec3 n,float creux){
	float c=creux*creux;
	return CIEL*(.60+.14*n.y)*mix(c,creux,.6)+REBOND*(.55-.45*n.y)*creux;
}
