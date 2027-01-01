extends SceneTree
# Vérifier les vraies limites de déplacement, indépendamment du scénario.
var h
var t
var erreurs=0
func _initialize():run.call_deferred()
func echec(msg):
	erreurs+=1
	if erreurs<10:push_error(str(msg))
func cellule(p):
	return Vector2i(t.uv(p.x,p.y).round())
func sol(c):
	return Vector2(1058.-2*c.x,2*c.y-1056.)
func marcher(p,q):
	var a=h.pos(p.x,p.y)
	var b=h.pos(q.x,q.y)
	var v=h.borne(b,a)
	if not h.permis(h.distance_sol(v)) or not v.is_finite():echec(["Sortie",p,q,v])
	return h.distance_sol(v)
func run():
	h=load("res://route3d/voyage.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	t=h.terre
	var g=AStarGrid2D.new()
	g.region=Rect2i(0,0,t.NX,t.NZ)
	g.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	g.update()
	g.fill_solid_region(g.region,true)
	var bords={}
	for i in t.masque.size():
		if t.masque[i]!=1:continue
		var c=Vector2i(i%t.NX,i/t.NX)
		var p=sol(c)
		if not h.permis(p):continue
		if h.libre(p,p):g.set_point_solid(c,false)
		for j in [1,-1,t.NX,-t.NX]:
			var k=t.masque[i+j]
			if k==1 and h.permis(sol(Vector2i((i+j)%t.NX,(i+j)/t.NX))):continue
			var dir=Vector2(-signi(j),0) if abs(j)==1 else Vector2(0,signi(j))
			marcher(p,p+dir*2.)
			bords[k]=bords.get(k,0)+1
	print("Bords testés ",bords)
	for porte in t.plan.portes:
		var premier=t.local(t.plan.portes[porte])
		for sortie in t.plan.sorties:
			var fin=t.local(t.plan.sorties[sortie])
			var a=cellule(premier)
			var b=cellule(fin)
			var p=premier
			for tentative in 80:
				var chemin=g.get_id_path(a,b)
				if chemin.is_empty():break
				p=premier
				for c in chemin:
					var q=sol(c)
					p=marcher(p,q)
					if p.distance_to(q)>.05:
						g.set_point_solid(c,true)
						break
				if p.distance_to(sol(b))<.05:
					p=marcher(p,fin)
					break
			if p.distance_to(fin)>.15:echec([porte,sortie,p,fin])
			else:print(porte," → ",sortie," OK")
	quit(int(erreurs>0))
