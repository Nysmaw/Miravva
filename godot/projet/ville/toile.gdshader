shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 teinte;
void vertex() {
	teinte = COLOR.rgb;
}
void fragment() {
	float x = UV.x * 6.5 + .05;
	float aa = clamp(fwidth(x), .001, .24);
	float bande = smoothstep(.25-aa, .25+aa, abs(fract(x)-.5));
	vec3 coton = vec3(.99,.88,.66);
	ALBEDO = mix(teinte, coton, bande) * (.96 + .04*cos(x*12.566));
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
