shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D roche:source_color,repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
void fragment(){
	vec3 c=COLOR.rgb;
	vec2 q=abs(n.y)>.65?p.xz:(abs(n.x)>.6?p.zy:p.xy);
	float grain=texture(roche,q*.48).r;
	float soleil=clamp(dot(n,vec3(-.69,.73,.02)),0.,1.);
	vec3 ombre=mix(vec3(.60,.62,.68),vec3(1.,.98,.93),soleil);
	float entree=smoothstep(2.6,4.6,abs(p.z));
	if(UV.x<.5){
		vec2 f=q/vec2(.78,.365);
		f.x+=.5*mod(floor(f.y),2.);
		float j=max(abs(fract(f.x)-.5),abs(fract(f.y)-.5));
		c*=.77+.34*grain-.085*smoothstep(.467,.5,j);
		c*=ombre;
		if(abs(p.x)<1.9&&abs(p.z)<4.4&&p.y>.5)c*=vec3(.86,.87,.91)+.17*entree;
	}else if(UV.x<1.5){
		float g=sin(43.*q.y+sin(q.x*4.)+grain*5.);
		c*=ombre*(.84+.27*grain+.044*g);
	}else if(UV.x<2.5){
		vec2 t=p.zx/vec2(.265,.28);
		t.y=abs(t.y);
		float a=clamp(fwidth(t.y),.016,.45);
		c*= (.72+.36*sin(fract(t.x)*3.14159))*(.64+.42*smoothstep(.0,a+.08,fract(t.y)));
		c*=.78+.38*soleil;
	}else if(UV.x<3.5){
		// Verre opalin, motif de plomb en losanges. Aucun décor visible à travers.
		vec2 v=vec2(p.z-UV.y,p.y-2.52);
		vec2 t=vec2(v.x+.62*v.y,v.x-.62*v.y)*2.1;
		float u=fract(dot(floor(t),vec2(.317,.716)));
		c=mix(vec3(.16,.53,.73),vec3(.49,.85,.85),u);
		if(u<.23)c=vec3(.99,.74,.36);
		if(u>.74)c=vec3(.96,.88,.69);
		float bord=max(abs(fract(t.x)-.5),abs(fract(t.y)-.5));
		c=mix(c,vec3(.15,.26,.34),smoothstep(.449,.50,bord));
		c*=.92+.19*grain;
	}else if(UV.x>4.5){
		vec2 d=p.xz/vec2(.62,.44);
		d.x+=.5*mod(floor(d.y),2.);
		float j=max(abs(fract(d.x)-.5),abs(fract(d.y)-.5));
		c*=(.73+.39*grain-.17*smoothstep(.46,.5,j))*mix(vec3(.55,.57,.65),vec3(1.),entree);
		float l=1.-smoothstep(.5,1.05,abs(mod(p.z+p.x*.18+1.35,2.7)-1.35));
		c+=vec3(.11,.18,.17)*l*(1.-entree)*smoothstep(-1.6,.7,p.x);
	}
	ALBEDO=c;
}
