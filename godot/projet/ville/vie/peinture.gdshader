shader_type spatial;
render_mode cull_disabled, unshaded;
// Même programme pour les volumes opaques. Chaque lot sélectionne son mouvement.
uniform int famille;
varying vec3 couleur;
varying vec3 point;
void vertex(){
	point = VERTEX;
	vec3 n = NORMAL;
	float t = TIME;
	if(famille==1){
		if(UV.x==1.) VERTEX.y *= 1.+.026*sin(t*2.15);
		if(UV.x==2.) VERTEX.y += .038*(1.-smoothstep(-.06,.13,VERTEX.x))*smoothstep(.88,1.,sin(t*.72))*(.5+.5*sin(5.*t));
	}else if(famille==2){
		VERTEX.x += UV.x*(.082*sin(t*1.52+VERTEX.z*2.)+.045*sin(t*2.4+VERTEX.y*4.));
		// Réduire la toile si la caméra frôle la corde.
		VERTEX.y+=UV.x*(1.-smoothstep(.75,2.,length((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD)));
	}else if(famille==3){
		float phase = t*1.45+MODEL_MATRIX[3].x;
		VERTEX.y += UV.x*(.046*sin(phase)+.055*VERTEX.x*cos(phase*.75));
	}else if(famille==4 && UV.y>.5){
		float a = t*.34 + INSTANCE_CUSTOM.x;
		float c=cos(a), s=sin(a);
		mat2 tour = mat2(vec2(c,s),vec2(-s,c));
		VERTEX.y += .32*sin(a*2.)+.08*abs(VERTEX.x)*sin(2.6*t+a);
		VERTEX.xz = tour*(VERTEX.xz+vec2(5.,0.));
		n.xz = tour*n.xz;
	}
	float jour = dot(mat3(MODEL_MATRIX)*n,normalize(vec3(-.42,.70,.54)));
	couleur = COLOR.rgb*(.78+.25*jour+.08*max(0.,n.y));
}
void fragment(){
	vec3 c = couleur;
	if(famille==1 && COLOR.r>COLOR.g*1.28 && COLOR.g>.4){
		// Tigrures courtes du dos et du front, fondues vers les joues.
		vec3 p = point;
		bool front = p.z>.04 && p.x<-.032;
		float phase = front ? (p.x+.122)*(138.-200.*(p.y-.18)) : p.x*59.+sin(24.*p.z)*.74;
		float masque = front ? smoothstep(.166,.233,p.y) : smoothstep(.145,.26,p.y);
		float tache = smoothstep(.71-.32*masque,.96,cos(phase));
		c *= 1.-vec3(.22,.38,.42)*tache*masque;
	}
	ALBEDO=c;
}
