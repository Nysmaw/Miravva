extends RefCounted
var h
var jets=[]
var temps=0.
var son
var origine=Vector2i.MAX
var points=[]
func _init(route):
	h=route
	var forme=QuadMesh.new()
	forme.size=Vector2.ONE
	for j in 6:
		var n=MeshInstance3D.new()
		n.mesh=forme
		n.material_override=h.mat("essai/souffle",{})
		n.hide()
		h.add_child(n)
		jets.append(n)
	if OS.has_feature("web"):son=JavaScriptBridge.get_interface("paysageSonore")
	actualiser(h.amie.position,0.)

func actualiser(p,dt):
	temps+=dt
	var secteur=Vector2i(floori(p.x/18.),floori(p.z/18.))
	if secteur!=origine:
		origine=secteur
		points.clear()
		for cle in h.terre.geysers:
			var q=h.terre.geysers[cle]
			if p.distance_squared_to(q)<10000.:points.append(q)
		points.sort_custom(func(a,b):return p.distance_squared_to(a)<p.distance_squared_to(b))
	for i in jets.size():
		var n=jets[i]
		if i>=points.size():
			n.hide()
			continue
		var q=points[i]
		var k=int(q.x+q.z*17.)
		var d=p.distance_to(q)
		n.visible=d<74.
		if not n.visible:continue
		var periode=5.2+fposmod(k*2.57,5.)
		var phase=fposmod(temps+3.1*k,periode)
		var jet=sin(PI*minf(phase/2.5,1.)) if k%3!=0 else 0.
		if d<39. and phase<dt and son and k%3!=0:son.geyser(1.-d/39.)
		var taille=10.4+jet*3.1+11.*smoothstep(357.,386.,-q.z)
		n.position=q+Vector3.UP*taille*.5
		n.rotation.y=h.cam.rotation.y
		n.scale=Vector3(7.25+3.1*smoothstep(357.,386.,-q.z),taille,1.)
		n.material_override.set_shader_parameter("pression",jet)
		n.material_override.set_shader_parameter("graine",float(k))
