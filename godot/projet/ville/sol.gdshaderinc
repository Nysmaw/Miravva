#include "res://ville/soleil.gdshaderinc"
varying float visibilite;

float eclairage_sol(vec3 p) {
	if (!fixes) { return 1.; }
	vec2 delta = p.xz - heros.xz;
	float ombre = soleil(p);
	if (dot(delta,delta) < 4. && abs(p.y-heros.y)<.8) {
		vec2 axe = -pente_soleil / max(length(pente_soleil),.001);
		vec2 q = vec2(dot(delta,axe),dot(delta,vec2(-axe.y,axe.x)));
		vec2 r = (q-vec2(.55,0.))/vec2(1.02,.37);
		float contact = 1.-smoothstep(.005,.15,dot(delta,delta));
		float corps = 1.-smoothstep(.12,1.,dot(r,r));
		ombre *= 1.-max(.71*contact,.63*corps);
	}
	return ombre;
}

// Diffus Lambert du moteur Compatibility. La pénombre ne coupe que la lumière directe.
void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * (max(dot(NORMAL,LIGHT),0.) / PI) * ATTENUATION * visibilite;
}
