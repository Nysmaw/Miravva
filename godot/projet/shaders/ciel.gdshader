shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;

uniform sampler2D toile : source_color, filter_linear, repeat_disable;
uniform vec3 bas : source_color = vec3(.706,.878,.918);
uniform vec3 haut : source_color = vec3(.133,.455,.749);
uniform vec3 nuage : source_color = vec3(1.,.957,.878);
uniform float brume : hint_range(0.,1.) = 0.;
uniform vec3 soleil = vec3(-.4145,.7304,.5429);
varying vec3 direction;

void vertex() {
	direction = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz - CAMERA_POSITION_WORLD;
}

void fragment() {
	vec3 d = normalize(direction);
	float h = max(0., d.y);
	float az = atan(d.x,-d.z);
	// Trois pans, raccordés sur les 17 derniers % de la toile.
	// Les ondulations sont périodiques sur le tour entier, y compris au sud.
	float vent = .018 * sin(TIME * (TAU / 360.));
	float u = fract(.21 + az * (3. / TAU) + .051 * sin(az * 2. + .7) + vent);
	float v = clamp(.70 - 1.16*h + .12*sin(az*3.+1.3) + .065*sin(az), .01, .94);
	vec3 peinture = texture(toile, vec2(.01 + .83*u,v)).rgb;
	if (u < .17) {
		vec3 fin = texture(toile, vec2(.84 + .83*u,v)).rgb;
		peinture = mix(fin,peinture,smoothstep(0.,.17,u));
	}
	// Le rouge de la peinture détache les nuages du bleu sans perdre les ombres lilas.
	float densite = smoothstep(.16,.76,peinture.r);
	float banc = smoothstep(.015,.13,h) * (1.-smoothstep(.48,.62,h));
	vec3 bleu = mix(bas,haut,smoothstep(0.,.56,h));
	vec3 blanc = mix(peinture,nuage,.35);
	vec3 ciel = mix(bleu,blanc,banc*densite);
	float halo = pow(max(dot(d,soleil),0.),14.);
	ciel = mix(ciel,nuage,.54*halo);
	ALBEDO = mix(ciel,mix(bas,haut,.22*smoothstep(0.,.8,h)),.96*brume);
}
