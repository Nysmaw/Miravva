shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:source_color,filter_linear_mipmap,repeat_enable;
uniform vec2 fille; uniform vec2 garcon;
varying vec3 w;
void vertex(){w=VERTEX;}
void fragment(){
 vec3 g=texture(grain,UV).rgb;
 g*=.94+.14*sin(52.*UV.x+2.6*sin(UV.y*4.+UV.x*31.))+.09*sin(123.*UV.x+UV.y*5.);
 float k=min(length((w.xz-fille)*vec2(1.,2.)),length((w.xz-garcon)*vec2(1.,2.)));
 ALBEDO=COLOR.rgb*(.25+g*.94)*(1.-.55*(1.-smoothstep(.0,.68,k)));
}
