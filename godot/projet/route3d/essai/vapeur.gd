extends RefCounted
var h
var jets=[]
var temps=0.
var son
func _init(route):
	h=route
	var mat=h.mat("essai/bassins",{})
	var fond=h.Lot.new()
	for i in range(83):
		var s=205.+i*4.
		var v=Vector3(h.rive(s)+37.,4.7,-s)
		var u=i*.024
		fond.point(v,Vector2(u,.962),Color.WHITE)
		fond.point(v+Vector3.UP*(13.+2.*sin(i*.46)),Vector2(u,.49),Color.WHITE)
		if i:fond.face(i*2-2,i*2-1,i*2+1,i*2)
	fond.installer(h,h.mat("lisiere",{"relief":"relief.webp"}))
	for s in range(214,534 if h.fort else 340,24):
		var g=h.Lot.new()
		for j in 49:
			var b=s+j*.5
			for dx in [0.,24.]:
				var i=g.pts.size()
				g.point(Vector3(h.rive(b)+dx,5.91,-b),Vector2(dx,b),Color.WHITE)
				if i>=3 and i%2:g.face(i-3,i-2,i,i-1)
		g.installer(h,mat)
		h.zones.append([h.get_child(-1),s+12.,134.])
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
	var zone=roundi(-p.z/18.)
	for i in 6:
		var n=jets[i]
		var k=zone+i/2-1
		var b=k*18.+sin(k*3.2)*3.+(8. if i%2 else 0.)
		var q=Vector3(h.rive(b)+(4. if i%2==0 else 10.)+1.5*cos(k*8.),5.9,-b)
		var d=p.distance_to(q)
		n.visible=b>214. and d<39.
		if not n.visible:continue
		var periode=5.2+fposmod(k*2.57,5.)
		var phase=fposmod(temps+3.1*k,periode)
		var jet=sin(PI*minf(phase/2.5,1.)) if i%2==0 else 0.
		if phase<dt and son and i%2==0:son.geyser(1.-d/39.)
		var taille=2.82+jet*5.2
		n.position=q+Vector3.UP*taille*.5
		n.rotation.y=h.cam.rotation.y
		n.scale=Vector3(3.2,taille,1.)
		n.material_override.set_shader_parameter("pression",jet)
		n.material_override.set_shader_parameter("graine",float(k+i))
