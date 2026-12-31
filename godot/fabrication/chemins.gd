extends SceneTree
# Distance au réseau en mètres, commune à tous les quais et intersections.
const Plan=preload("res://ville/plan.gd")
func _initialize():
	var carte:=Image.create(2048,2048,false,Image.FORMAT_L8)
	for rue in Plan.CHEMINS:
		var ligne:=Plan.courbe(rue)
		for i in range(1,ligne.size()):
			var a:Vector2=(ligne[i-1]+Vector2(80,40))*12.
			var b:Vector2=(ligne[i]+Vector2(80,40))*12.
			var r:=Rect2(a,Vector2.ZERO).expand(b).grow(27)
			for x in range(int(r.position.x),ceili(r.end.x)):
				for y in range(int(r.position.y),ceili(r.end.y)):
					var p:=Vector2(x+.5,y+.5)
					var d:=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))/12.
					var v:=clampf(2.15-d,0.,1.)
					if v>carte.get_pixel(x,y).r: carte.set_pixel(x,y,Color(v,v,v))
	carte.save_png("res://ville/chemins.png")
	quit()
