uniform sampler2D poses:filter_nearest;uniform sampler2D normales:filter_nearest;
uniform int sommets = 10758; // Maillage historique par défaut, surcharge par matériau.
uniform float pose=0.;uniform float marche=0.;
uniform sampler2D course_pos:filter_nearest;
uniform sampler2D course_nor:filter_nearest;
uniform float phase_course=0.;
uniform float course=0.;
uniform float regard_haut=0.;
uniform float inclinaison=0.;
ivec2 ou(int p){return ivec2(p%1024,p/1024);}
void animer(vec2 uv, out vec3 point, out vec3 direction, out vec3 repos){
	int id=int(round(uv.x))+1024*int(round(uv.y));
	repos = texelFetch(poses,ou(id),0).xyz;
	vec3 p = repos;
	vec3 n = texelFetch(normales,ou(id),0).xyz;
	if(marche>0.){
		if(course<1.){
			float k=fract(pose)*30.;
			int a=int(k)%30;
			ivec2 u=ou(id+(1+a)*sommets), v=ou(id+(1+(a+1)%30)*sommets);
			p=mix(texelFetch(poses,u,0).xyz,texelFetch(poses,v,0).xyz,fract(k));
			n=mix(texelFetch(normales,u,0).xyz,texelFetch(normales,v,0).xyz,fract(k));
		}
		if(course>0.){
			// Le recalage des semelles ne doit pas accélérer les bras à chaque appui.
			float haut=smoothstep(.29,.48,repos.y);
			float ecart=fract(pose+.904-phase_course+.5)-.5;
			float k=fract(phase_course+haut*ecart)*30.;
			int a=int(k)%30;
			ivec2 u=ou(id+a*sommets), v=ou(id+(a+1)%30*sommets);
			p=mix(p,mix(texelFetch(course_pos,u,0).xyz,texelFetch(course_pos,v,0).xyz,fract(k)),course);
			n=mix(n,mix(texelFetch(course_nor,u,0).xyz,texelFetch(course_nor,v,0).xyz,fract(k)),course);
		}
	}
	point=mix(repos,p,marche);
	direction=normalize(mix(texelFetch(normales,ou(id),0).xyz,n,marche)*2.-1.);
	// Course historique : accompagner le mouvement autour des épaules.
	// Les poids viennent de la pose neutre, même quand les mains passent devant le torse.
	if(course*marche>0. && repos.y>.42){
		float poids=course*marche;
		float bras=smoothstep(.1295,.133,abs(repos.x))*smoothstep(.42,.49,repos.y)*(1.-smoothstep(.75,.87,repos.y));
		float rythme=cos(6.2831853*(pose+.904-.045));
		float recul=sign(repos.x)*rythme;
		// Fléchir l’avant-bras en retour pour éviter une main qui tombe à la hanche.
		float coude=poids*bras*smoothstep(-.8,.85,recul);
		float flexion=-.82*coude*(1.-smoothstep(.64,.73,repos.y));
		mat2 plier=mat2(vec2(cos(flexion),sin(flexion)),vec2(-sin(flexion),cos(flexion)));
		vec2 axe=vec2(.727,.01);
		point.yz=axe+plier*(point.yz-axe);
		direction.yz=plier*direction.yz;
		float balancier=poids*bras*(.44*recul+.055)+.31*coude;
		mat2 bras_rot=mat2(vec2(cos(balancier),sin(balancier)),vec2(-sin(balancier),cos(balancier)));
		vec2 epaule=vec2(.82,.045);
		point.yz=epaule+bras_rot*(point.yz-epaule);
		direction.yz=bras_rot*direction.yz;
		float tronc=max(bras,smoothstep(.48,.75,repos.y))*poids;
		float torsion=-.115*rythme*tronc*(1.-smoothstep(.85,1.,repos.y));
		mat2 epaules=mat2(vec2(cos(torsion),sin(torsion)),vec2(-sin(torsion),cos(torsion)));
		point.xz=epaules*point.xz;
		direction.xz=epaules*direction.xz;
		// Inclinaison vers l'avant amortie au niveau du cou.
		float avance=.064*tronc;
		point.z+=avance*(min(point.y,.96)-.56);
		direction.y-=avance*direction.z*(1.-smoothstep(.9,1.,repos.y));
		direction=normalize(direction);
	}
	// Incliner le buste autour des hanches, sans déplacer les appuis.
	float angle=-inclinaison*clamp((repos.y*912./1.55-363.836)/112.,0.,1.);
	mat2 virage=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
	vec2 pivot=vec2(0.,398.*1.55/912.);
	point.xy=pivot+virage*(point.xy-pivot);
	direction.xy=virage*direction.xy;
	// Conseil : inclinaison autour de la nuque, trait et modèle ensemble.
	if(regard_haut>0.){
		float a=regard_haut*smoothstep(1.12,1.26,repos.y);
		mat2 lever=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
		vec2 cou=vec2(0.,1.21);
		point.zy=cou+lever*(point.zy-cou);
		direction.zy=lever*direction.zy;
	}
}
