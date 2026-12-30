shader_type spatial;
render_mode unshaded,blend_mul,depth_draw_never,shadows_disabled,fog_disabled;
uniform sampler2D ombre:filter_linear,repeat_disable;
void fragment(){ALBEDO=mix(vec3(.34,.27,.30),vec3(1.),smoothstep(.15,.92,texture(ombre,UV).r));}
