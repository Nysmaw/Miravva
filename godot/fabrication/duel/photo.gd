extends Node
# Photos du duel : joue quelques coups et enregistre des images dans $SORTIE.
var d
func _ready() -> void:
	d = load("res://duel/duel.tscn").instantiate(); add_child(d); seed(3)
	var Regles = load("res://duel/regles.gd"); await get_tree().create_timer(0.6).timeout; await photo("1-debut")
	d.garder(); await get_tree().create_timer(0.8).timeout; await photo("2-moi")
	var r = d.R
	for i in 2:
		var el: String = ["eau", "feu"][i]; var n := 4 + i
		for k in n: r.j[i].energies.append(Regles.Carte.new("energie_" + el))
		for k in ["pel_", "mur_", "ele_"] + (["pes_", "esp_"] if i else []): r.j[i].plateau.append(Regles.Carte.new(k + el))
	r.j[0].plateau[2].prete = true; r.j[0].plateau[0].h = 1; r.j[0].energies[0].usee = true
	for k in ["tourbillon", "pluie"]: if r.j[0].main.size() < 8: r.j[0].main.append(Regles.Carte.new(k))
	d.message("À toi ! Pose une énergie, puis invoque.", 9); d.passer("moi"); await get_tree().create_timer(0.7).timeout; await photo("3-plateau")
	for c in r.j[0].main:
		if c.cle == "tourbillon": d.agrandir(c); await get_tree().create_timer(0.5).timeout; await photo("4-zoom"); d.fermer_zoom(); d.jouer(c); await get_tree().create_timer(0.5).timeout; await photo("5-cible"); d.choisir_cible(r.j[1].plateau[2]); break
	await get_tree().create_timer(0.95).timeout; await photo("6-tourbillon")
	await get_tree().create_timer(2.0).timeout
	d.assaillants = [r.j[1].plateau[0], r.j[1].plateau[2]]; d.blocs = {r.j[0].plateau[1]: r.j[1].plateau[2]}; d.message("Touche ta créature, puis l’attaquant à bloquer.", 9); d.passer("bloc"); await get_tree().create_timer(0.5).timeout; await photo("7-bloc")
	r.gagnant = 0; d.finir(); await get_tree().create_timer(1.0).timeout; await photo("8-fin"); get_tree().quit()
func photo(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE") + "/" + n + ".png")
