shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform float epais=.006;
#include "res://shaders/mouvement.gdshaderinc"
varying vec3 c;
void vertex(){
	vec3 repos;
	animer(UV,VERTEX,NORMAL,repos);
	// Largeur presque constante à l'écran, bornée pour ne pas manger le visage de loin.
	vec4 vue=MODELVIEW_MATRIX*vec4(VERTEX,1.);
	float loin=PROJECTION_MATRIX[3][3]>.5?1./PROJECTION_MATRIX[1][1]:-vue.z/PROJECTION_MATRIX[1][1];
	VERTEX+=NORMAL*clamp(loin*epais,.0018,.009);
	// Reculer le trait : seules les silhouettes ressortent, pas les petits reliefs.
	VERTEX-=normalize((inverse(MODELVIEW_MATRIX)*vec4(PROJECTION_MATRIX[3][3]>.5?vec4(0.,0.,1.,0.):vec4(0.,0.,0.,1.))).xyz-(PROJECTION_MATRIX[3][3]>.5?vec3(0.):VERTEX))*(COLOR.a>.5?.05:.014);
	c=COLOR.a>.2&&COLOR.a<.4?vec3(.05,.035,.035):COLOR.rgb*COLOR.rgb*.28;
}
void fragment(){ALBEDO=c;}
