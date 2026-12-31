// Projection sur le plan y=0, dans le sens opposé à la source lumineuse.
uniform bool fixes = false;
uniform vec2 pente_soleil;
uniform vec4 cadre_ville;
uniform sampler2D soleil_ville : hint_default_white, filter_linear, repeat_disable;

float soleil(vec3 position) {
	vec2 uv = (position.xz - position.y * pente_soleil - cadre_ville.xy) / cadre_ville.zw;
	if (any(lessThan(uv,vec2(0.))) || any(greaterThan(uv,vec2(1.)))) return 1.;
	return texture(soleil_ville,uv).r;
}
