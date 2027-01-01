extends RefCounted
var h
var jets=[]
var temps=0.
var son
var axe=Curve2D.new()
func _init(route):
	var terre=route.terre
	h=route
	for j in range(terre.ruban.size()/2):axe.add_point(terre.ruban[j])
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
	var zone=roundi(axe.get_closest_offset(Vector2(p.x,-p.z))/18.)
	for i in 6:
		var n=jets[i]
		var k=zone+i/2-1
		var b=k*18.+sin(k*3.2)*3.+(8. if i%2 else 0.)
		var xy=axe.sample_baked(b)+axe.sample_baked(b-.3).direction_to(axe.sample_baked(b+.3)).orthogonal()*(4. if i%2==0 else 10.)
		var q=Vector3(xy.x,5.91,-xy.y)
		var d=p.distance_to(q)
		n.visible=b>0. and b<axe.get_baked_length() and d<74. and -p.z<322.
		if not n.visible:continue
		var periode=5.2+fposmod(k*2.57,5.)
		var phase=fposmod(temps+3.1*k,periode)
		var jet=sin(PI*minf(phase/2.5,1.)) if i%2==0 else 0.
		if d<39. and phase<dt and son and i%2==0:son.geyser(1.-d/39.)
		var taille=10.4+jet*3.1+11.*smoothstep(357.,386.,b)
		n.position=q+Vector3.UP*taille*.5
		n.rotation.y=h.cam.rotation.y
		n.scale=Vector3(7.25+3.1*smoothstep(357.,386.,b),taille,1.)
		n.material_override.set_shader_parameter("pression",jet)
		n.material_override.set_shader_parameter("graine",float(k+i))
