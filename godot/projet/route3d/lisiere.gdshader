shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D relief:source_color,filter_linear_mipmap,repeat_disable;
void fragment(){
 float u=fract(UV.x);
 vec4 t=textureLod(relief,vec2(.014+.83*u,UV.y),1.25);
 if(u<.155)t=mix(textureLod(relief,vec2(.844+.83*u,UV.y),1.25),t,smoothstep(.0,.155,u));
 float haze=smoothstep(30.,161.,length(VERTEX));
 float pied=smoothstep(.762,.956,UV.y);
 ALBEDO=mix(t.rgb,mix(vec3(.74,.82,.86),vec3(.39,.55,.31),pied),.10+.38*haze);
 ALPHA=t.a*COLOR.a*(1.-smoothstep(.85,.962,UV.y));
}
