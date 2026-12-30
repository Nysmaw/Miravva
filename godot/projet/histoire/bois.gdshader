shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 p;
varying vec3 n;
void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	// Couleurs fixes des faces et projection de la verrière sur les lames.
	vec3 c = COLOR.rgb;
	float cote = 0.84 + .15*n.y - .10*n.x + .05*n.z;
	float bord = max(abs(p.x),abs(p.z));
	float lumiere = 1.0 - .28*smoothstep(4.0,5.25,bord);
	if (p.y > .2) lumiere = .87+.15*smoothstep(.0,2.4,p.y);
	if (c.r>c.g*1.25) {
		float u = p.y < .1 ? p.z : p.y + .2*p.x;
		c *= 1.+.035*sin(86.*u+sin(7.*p.x+4.*p.z));
	}
	vec2 q = vec2(p.x-.32*(p.z+5.)+.30*p.y, p.z+1.6*p.y);
	float tache = (1.-smoothstep(1.45,1.82,abs(q.x)))*(1.-smoothstep(2.6,3.3,abs(q.y+1.4)));
	vec2 barre = abs(fract((q+vec2(.55,.35))/vec2(1.08,1.9))-.5);
	tache *= .65+.35*smoothstep(.01,.08,min(barre.x,barre.y));
	vec3 base = c*cote*lumiere;
	ALBEDO = base + tache*vec3(.31,.24,.13);
}
