// Projection sur le plan y=0, dans le sens opposé à la source lumineuse.
uniform bool fixes = false;
uniform vec2 pente_soleil;
uniform vec4 cadre_sud;
uniform sampler2D soleil_sud : hint_default_white, filter_linear, repeat_disable;
uniform vec4 cadre_marche;
uniform sampler2D soleil_marche : hint_default_white, filter_linear, repeat_disable;
uniform vec4 cadre_place;
uniform vec4 cadre_academie;
uniform sampler2D soleil_academie : hint_default_white, filter_linear, repeat_disable;
uniform vec4 cadre_phare;
uniform sampler2D soleil_place : hint_default_white, filter_linear, repeat_disable;
uniform sampler2D soleil_phare : hint_default_white, filter_linear, repeat_disable;

float soleil(vec3 position) {
	vec2 p = position.xz - position.y * pente_soleil;
	if (p.y > 25. && p.x < 25.) {
		return texture(soleil_sud, (p - cadre_sud.xy) / cadre_sud.zw).r;
	}
	if (p.x > 19. && p.y > 5.5) {
		return texture(soleil_marche, (p - cadre_marche.xy) / cadre_marche.zw).r;
	}
	// Le pont nord-est commence sur la place. Les emprises se recouvrent
	// au raccord et contiennent les mêmes silhouettes.
	if (p.x > 19. || (p.x >= 14. && p.y < cadre_place.y)) {
		return texture(soleil_academie, (p - cadre_academie.xy) / cadre_academie.zw).r;
	}
	if (p.y < cadre_place.y) {
		return texture(soleil_phare, (p - cadre_phare.xy) / cadre_phare.zw).r;
	}
	return texture(soleil_place, (p - cadre_place.xy) / cadre_place.zw).r;
}
