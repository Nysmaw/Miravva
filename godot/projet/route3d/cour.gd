extends Node3D
var h
var soleil
var teinte=-1.
const CONTACT=Vector2(-138.55,297.)

func installer(route):
	h=route
	soleil=h.find_children("*","DirectionalLight3D",false,false)[0]
	actualiser()

func actualiser():
	var t=0. if h.cfg.get_value("ouverture","eaux_claires",false) else smoothstep(202.,278.,-h.amie.position.z)*smoothstep(8.,95.,-h.amie.position.x)
	if is_equal_approx(t,teinte):return
	teinte=t
	var env=h.cam.environment
	env.sky.sky_material.set_shader_parameter("soir",t)
	env.fog_light_color=Color("cbe5e6").lerp(Color("f3ab95"),t)
	h.terre.mat.set_shader_parameter("soir",t)
	soleil.light_color=Color.WHITE.lerp(Color("ffbb84"),t)
	soleil.look_at(Vector3(1,-1.45,.38).lerp(Vector3(.54,-.15,1.),t))
