shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform vec3 heros;
#include "res://ville/sol.gdshaderinc"
uniform sampler2D roche:source_color, filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
varying vec3 teinte;
void vertex(){
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	teinte = COLOR.rgb;
}
void fragment(){
	visibilite = n.y > .7 && p.y >= -.01 && p.y <= 1.81 ? eclairage_sol(p) : 1.;
	vec3 c = teinte;
	vec2 uv = abs(n.y)>.62 ? p.xz : vec2(p.x*.9+p.z*.436+p.z*.1,p.y);
	float grain = texture(roche,uv*.42).r;
	if(c.b>c.r*2.0 && c.b>.48 && c.g<c.b*.73){
		// Rangées de tuiles vernissées. Le dôme et les versants partagent ce relief.
		vec2 q = vec2((p.x*.436+p.z*.9)*3.9,p.y*6.4);
		q.x+=.5*floor(q.y);
		vec2 f=fract(q);
		float joint = min(min(f.x,1.-f.x),min(f.y,1.-f.y));
		float proximite = 1.-smoothstep(.15,.7,length(fwidth(q)));
		c*=mix(1.,(.66+.39*smoothstep(.0,.075,joint))*(.8+.4*f.y),proximite);
		c+=vec3(.055,.105,.15)*proximite*smoothstep(.74,.97,f.y);
	}
	if(c.g>c.r*1.12 && c.g>c.b*1.23){
		float t=texture(roche,p.xz*1.6+p.y*.92).r;
		c*=.32+1.22*t;
	}
	ALBEDO=c*(.60+.49*grain);
	ROUGHNESS=.88;
}
