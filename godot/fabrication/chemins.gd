extends SceneTree
# Distance au réseau en mètres, commune à tous les quais et intersections.
const Plan=preload("res://ville/plan.gd")
func _initialize():
	var carte:=Image.create(2048,2048,false,Image.FORMAT_L8)
	var ruelle=JSON.parse_string(FileAccess.get_file_as_string("res://ville/riche/quartier_riche.json")).ruelle
	for rue in Plan.CHEMINS+[ruelle.axe]:
		var ligne:=Plan.courbe(rue)
		for i in range(1,ligne.size()):
			var a:Vector2=(ligne[i-1]+Vector2(80,40))*12.
			var b:Vector2=(ligne[i]+Vector2(80,40))*12.
			var r:=Rect2(a,Vector2.ZERO).expand(b).grow(27)
			for x in range(int(r.position.x),ceili(r.end.x)):
				for y in range(int(r.position.y),ceili(r.end.y)):
					var p:=Vector2(x+.5,y+.5)
					var d:=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))/12.
					var rayon:=2.15
					if rue==ruelle.axe:
						rayon=.46+.5*lerpf(ruelle.largeur_entree,ruelle.largeur_min,smoothstep(0.,6.,(p/12.-Vector2(101,82.6)).length()))
					var v:=clampf(rayon-d,0.,1.)
					if v>carte.get_pixel(x,y).r: carte.set_pixel(x,y,Color(v,v,v))
	carte.save_png("res://ville/chemins.png")
	quit()
