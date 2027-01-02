extends SceneTree
# Test de rendu (Compatibility, 720 × 410). Les pixels qui changent entre
# le quartier seul et la ville complète délimitent l'échappée réelle.
func _initialize():run.call_deferred()

func image(cam,masque):
	cam.cull_mask=masque
	for i in 2:await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func run():
	var v=load("res://ville/port_ecume.tscn").instantiate()
	root.add_child(v)
	var s=v.get_node("Socle")
	s.cam.make_current()
	s.cmd.visible=true
	s.get_node("Ecran").visible=false
	await physics_frame
	await physics_frame
	paused=true
	s.corps3d.hide()
	var z=s.passage
	var erreurs=0
	for k in [0,1]:
		var a=z.portiques[k][0]
		var b=z.portiques[k][1]
		var axe=a.direction_to(b)
		for recul in [7.,-2.]:
			for zoom in [4.1,9.5]:
				var p=b+axe*recul
				s.heros.position=p
				s.cmd.yaw=atan2(axe.x,axe.z)
				s.cmd.zoom_ville=zoom
				s.cmd.pitch=.1
				z.actif=-1
				var cadre=z.cadre_quartier(p,p,p,.016,zoom)
				var oeil=cadre[0]
				var cible=a+Vector3.UP*1.35
				s.cam.look_at_from_position(oeil,cible)
				s.cam.reset_physics_interpolation()
				z.actualiser(p)
				v.get_node("Masquage")._process(0.)
				var masque=s.cam.cull_mask
				var seul=(z.normal & ~(z.VILLE|z.CANAL)) | z.SOL
				var vue=await image(s.cam,masque)
				var cout=root.get_render_info(0,1)
				var vide=await image(s.cam,seul)
				var temoin=await image(s.cam,seul|z.VILLE)
				var taille=vue.get_size()
				var visibles=0
				var perdus=0
				for y in range(int(taille.y*.4),int(taille.y*.63)):
					for x in range(int(taille.x*.34),int(taille.x*.66)):
						var c=vide.get_pixel(x,y)
						if ecart(c,temoin.get_pixel(x,y))<.13:continue
						visibles+=1
						# Les joints beiges entre dalles ne sont pas un trou de ciel ou de mer.
						if c.b>c.r+.04 and ecart(c,vue.get_pixel(x,y))<.045:perdus+=1
				print(k," recul ",recul," zoom ",zoom," triangles ",cout," vides ",perdus," / ",visibles)
				if visibles<20 or perdus>0:erreurs+=1
				if recul>0 and (masque&z.VILLE):erreurs+=1
	quit(1 if erreurs else 0)

func ecart(a,b):
	return maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))
