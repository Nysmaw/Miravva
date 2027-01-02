shader_type spatial;
// Ombre de la maison posée sur l'herbe, calculée à la fabrication.
render_mode unshaded,blend_mul,depth_draw_never,cull_disabled,fog_disabled;
uniform sampler2D ombre:filter_linear_mipmap,repeat_disable;
void fragment(){
	vec2 l=texture(ombre,UV).rg;
	vec2 b=min(UV,1.-UV);
	float fond=smoothstep(0.,.06,min(b.x,b.y));
	vec3 c=mix(vec3(.43,.47,.66),vec3(1.),l.x)*mix(vec3(.55,.56,.60),vec3(1.),l.y);
	ALBEDO=mix(vec3(1.),c,fond);
}
