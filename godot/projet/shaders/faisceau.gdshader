shader_type spatial;
render_mode unshaded,blend_add,cull_back,depth_draw_never,shadows_disabled,fog_disabled;
varying float t;
void vertex(){t=UV.x;}
void fragment(){float b=abs(dot(normalize(NORMAL),VIEW));ALBEDO=vec3(1.,.86,.52);ALPHA=.30*pow(1.-t,1.6)*b*b;}
