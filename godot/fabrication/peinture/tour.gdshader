shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D cylindre:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D sol:source_color,repeat_disable,filter_linear_mipmap_anisotropic;
varying vec3 rayon;
uniform vec4 pieds;
float ombre(vec2 d){
	vec2 contact=d*vec2(2.8,2.1);
	vec2 diffuse=(d-vec2(.22,.04))*vec2(1.48,1.8);
	return .39*exp(-dot(contact,contact))+.34*exp(-dot(diffuse,diffuse));
}

void vertex(){
	POSITION=vec4(VERTEX.xy,-.99999,1.);
	vec4 vue=INV_PROJECTION_MATRIX*vec4(VERTEX.xy,1.,1.);
	rayon=mat3(INV_VIEW_MATRIX)*vue.xyz;
}

// Axe mesuré sur la peinture tous les deux mètres.
const float axe[21]=float[21](60.,52.,50.,56.,64.,67.5,65.,58.,49.,45.,50.5,59.,65.,63.5,58.5,51.,47.5,53.,60.5,62.5,60.);
float centre(float v){
	float q=clamp(v*20.,0.,19.999);
	int i=int(q);
	return (mix(axe[i],axe[i+1],fract(q))-60.)*.083;
}

void fragment(){
	vec3 r=normalize(rayon);
	float azimut=atan(r.x,-r.z)/TAU;
	// Aligner le pont et la route du fort avec le sentier.
	azimut+=.014*cos(azimut*TAU)-.002;
	float pente=-r.y/length(r.xz);
	// Même altitude angulaire sur tout le tour. Le ciel ne se déplace
	// jamais avec les héros. Le sol, lui, reste ancré dans le monde.
	float crete=.115;
	float v=clamp(.997+(atan(pente)-atan(crete))*1.94,.002,.997);
	vec3 paysage=textureLod(cylindre,vec2(azimut,v),0.).rgb;
	vec2 p=CAMERA_POSITION_WORLD.xz+r.xz*CAMERA_POSITION_WORLD.y/max(.01,-r.y);
	float z=abs(mod(p.y/40.,2.)-1.);
	float x=p.x+centre(z)*(1.-smoothstep(2.,5.,abs(p.x)));
	float bord=abs(x);
	// Au-delà du chemin, prolonger uniquement les bandes latérales d'herbe.
	float repli=3.+abs(mod(bord-3.,6.)-3.);
	float u=.5+sign(x)*(bord<=6.?bord:9.-repli)/12.;
	vec3 terre=texture(sol,vec2(u,z)).rgb;
	float loin=1.-smoothstep(crete,.32,pente);
	terre=mix(terre,vec3(.76,.80,.62),.16*loin);
	terre*=1.-vec3(.86,.82,.59)*(ombre(p-pieds.xy)+ombre(p-pieds.zw));
	ALBEDO=mix(paysage,terre,smoothstep(crete-.002,crete+.003,pente));
}
