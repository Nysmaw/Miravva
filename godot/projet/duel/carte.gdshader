shader_type canvas_item;
// Image de carte aux coins arrondis. `gris` éteint la carte, `eclat` la fait briller.
uniform vec2 taille = vec2(200.0, 284.0);
uniform float rayon = 13.0;
uniform float gris = 0.0;
uniform float eclat = 0.0;
uniform float voile = 0.0;
void fragment() {
	// COLOR inclut déjà la texture et la modulation du Sprite2D.
	vec4 c = COLOR;
	vec2 q = abs(UV - 0.5) * taille - taille * 0.5 + rayon;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - rayon;
	c.rgb *= 1.0 - voile * (smoothstep(0.30, 0.0, UV.y) * 0.62 + smoothstep(0.62, 1.0, UV.y) * 0.8);
	c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.3, 0.6, 0.1))) * 0.55, gris);
	c.rgb += eclat;
	c.a *= clamp(0.5 - d / max(fwidth(d), 0.001), 0.0, 1.0);
	COLOR = c;
}
