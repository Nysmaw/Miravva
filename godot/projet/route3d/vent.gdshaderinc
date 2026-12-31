// Une même rafale se propage de la côte vers les chênes.
float souffle(vec2 p,float t){
 float rafale=smoothstep(-.4,.94,sin(t*.96-dot(p,vec2(.31,.11))));
 return (.26+.74*rafale)*(.55+.45*sin(t*3.4-dot(p,vec2(.92,.38))));
}
