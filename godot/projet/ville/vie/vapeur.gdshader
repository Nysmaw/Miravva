shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying float phase;
void vertex(){
	phase=TIME*1.08+MODEL_MATRIX[3].x;
	float h=UV.y;
	VERTEX.x+=h*(.85+.30*sin(phase-7.*h));
	VERTEX.z+=.23*h*cos(phase-9.*h);
}
void fragment(){
	float h=UV.y;
	float t=phase-10.*h;
	float x=(UV.x-.5)*2.+.13*sin(t);
	float voile=1.-smoothstep(.05,.95,abs(x)*(.97+.22*cos(t)));
	ALBEDO=vec3(1.,.976,.91);
	ALPHA=voile*(.28+.08*cos(t))*smoothstep(0.,.07,h)*(1.-smoothstep(.09,1.,h));
}
