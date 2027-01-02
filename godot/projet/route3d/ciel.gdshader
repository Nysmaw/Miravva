shader_type sky;
uniform sampler2D nuages:source_color,filter_linear,repeat_enable;
uniform sampler2D relief:source_color,filter_linear_mipmap,repeat_disable;
uniform float soir=0.;
uniform float ouest=0.;
void sky(){
 vec3 d=EYEDIR;
 float h=max(d.y,0.);
 float az=atan(d.x,-d.z);
 // Trois arcs dans le même sens. Fondu sur 16 % du nuage à la jonction.
 float u=fract(.21+az*.477464829+.052*sin(az*2.+.7));
 float v=clamp(.895-1.68*h+.044*sin(az*3.+1.3)+.038*sin(az),.012,.98);
 vec3 toile=texture(nuages,vec2(.01+.83*u,v)).rgb;
 if(u<.17){
  vec3 fin=texture(nuages,vec2(.84+.83*u,v)).rgb;
  toile=mix(fin,toile,smoothstep(.0,.17,u));
 }
 vec3 aurore=vec3(1.,.844,.63);
 vec3 fond=mix(aurore,vec3(.17,.57,.88),smoothstep(.0,.44,h));
 vec3 base=mix(fond,toile,.91*smoothstep(.0,.1,h)*(1.-smoothstep(.47,.67,h)));
 vec3 soleil=normalize(vec3(-.54,.268-.118*soir,-1.));
 float rayon=length(d-soleil);
 float angle=atan(d.y-soleil.y,d.x-soleil.x);
 float faisceaux=.58+.23*cos(angle*15.)+.14*cos(angle*26.)+.05*cos(angle*44.);
 base+=vec3(1.,.79,.39)*(.45*exp(-rayon*6.)+.23*faisceaux*exp(-rayon*3.1)+.46*exp(-rayon*16.));
 // Deux crêtes continues. Les caps laissent une ouverture sur la mer.
 float cote=dot(d.xz,normalize(vec2(-1.,-.39)));
 float large=smoothstep(.71,.96,cote);
 float x=abs(fract(.33+az*.318309886)*2.-1.);
 float y=abs(fract(.63+az*.477464829)*2.-1.);
 float hauteur=clamp(.467-(d.y+.04)/(.76-.42*large),.003,.477);
 vec4 loin=texture(relief,vec2(.015+x*.97,hauteur));
 vec4 pres=texture(relief,vec2(.013+y*.974,clamp(.958-(d.y+.06)/.626,.514,.958)));
 vec3 brume=mix(vec3(.69,.81,.89),vec3(1.,.89,.69),exp(-rayon*3.));
 base=mix(base,mix(loin.rgb,brume,.29),loin.a*(1.-.94*large));
 base=mix(base,mix(pres.rgb,brume,.45),pres.a*(1.-smoothstep(.52,.91,cote))*.55);
 float voile=ouest*smoothstep(.12,.62,d.x)*(1.-smoothstep(.1,.27,h));
 vec3 ambre=mix(vec3(.49,.276,.14),vec3(1.,.862,.68),smoothstep(.06,.8,dot(base,vec3(.33))));
 base=mix(base,mix(ambre,vec3(.94,.723,.515),.22),voile);
 vec3 couchant=mix(vec3(1.,.51,.22),vec3(.88,.37,.45),smoothstep(.0,.27,h));
 couchant=mix(couchant,vec3(.32,.33,.64),smoothstep(.26,.64,h));
 base=mix(base,base*vec3(1.,.63,.65)*.52+couchant*.62+vec3(.46,.19,.04)*exp(-rayon*4.),soir);
 COLOR=mix(base,vec3(1.,1.,.923),1.-smoothstep(.029,.039,rayon));
}
