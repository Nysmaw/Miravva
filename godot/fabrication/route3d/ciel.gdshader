shader_type sky;
uniform sampler2D nuages:source_color,filter_linear,repeat_enable;
void sky(){
 vec3 d=EYEDIR;
 float h=max(d.y,0.);
 float az=atan(d.x,-d.z);
 float u=abs(fract(.25+az*.318309886)*2.-1.);
 float v=clamp(.895-1.68*h,.012,.98);
 vec3 toile=texture(nuages,vec2(u,v)).rgb;
 vec3 aurore=vec3(1.,.844,.63);
 vec3 fond=mix(aurore,vec3(.17,.57,.88),smoothstep(.0,.44,h));
 vec3 base=mix(fond,toile,.91*smoothstep(.0,.1,h)*(1.-smoothstep(.47,.67,h)));
 vec3 soleil=normalize(vec3(-.54,.268,-1.));
 float rayon=length(d-soleil);
 float angle=atan(d.y-soleil.y,d.x-soleil.x);
 float faisceaux=.58+.23*cos(angle*15.)+.14*cos(angle*26.)+.05*cos(angle*44.);
 base+=vec3(1.,.79,.39)*(.45*exp(-rayon*6.)+.23*faisceaux*exp(-rayon*3.1)+.46*exp(-rayon*16.));
 COLOR=mix(base,vec3(1.,1.,.923),1.-smoothstep(.029,.039,rayon));
}
