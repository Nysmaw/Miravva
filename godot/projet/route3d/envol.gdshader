shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
varying vec4 teinte;
void vertex(){
 vec3 p=VERTEX;
 float s=COLOR.r*62.;
 float t=TIME*(.75+COLOR.g*.46)+s;
 vec2 q=UV*2.-1.;
 float taille=.011+.012*COLOR.b;
 float alpha=1.-smoothstep(10.,23.,distance(p,CAMERA_POSITION_WORLD));
 vec3 c=vec3(1.,.84,.32);
 if(COLOR.a<.2){
  p+=vec3(.39*sin(t),1.6+1.32*sin(s+t*.36),.4*cos(t*.62));
  alpha*=.63+.36*sin(t*2.);
 }else if(COLOR.a<.5){
  float chute=fract(t*.126);
  p+=vec3(.57*sin(t*2.)+chute,4.4*(1.-chute),.4*cos(t));
  taille=.074;
  alpha*=smoothstep(0.,.11,chute)*(1.-smoothstep(.88,1.,chute));
  c=mix(vec3(.48,.53,.06),vec3(.96,.62,.08),COLOR.g);
  q.y*=.57+.38*cos(t*6.);
  q=mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)))*q;
 }else{
  p+=vec3(.74*sin(t*1.7),.16*sin(t*3.)+.09*cos(t*4.),.64*cos(t));
  taille=.081;
  q.x*=.67+.33*sin(t*33.);
  q.y*=.75;
  c=COLOR.b>.46?vec3(.28,.65,1.):vec3(1.,.82,.24);
 }
 teinte=vec4(c,alpha);
 VERTEX=p+(INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y)*taille;
}
void fragment(){
 vec2 q=UV*2.-1.;
 if(COLOR.a>.5) q=vec2((abs(q.x)-.5)*2.,q.y+.35-.57*abs(q.x));
 float r=dot(q,q);
 ALBEDO=teinte.rgb;
 ALPHA=teinte.a*(1.-smoothstep(COLOR.a<.2?.0:.58,1.,r));
}
