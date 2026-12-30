extends "res://ville/prospecteur.gd"

func habiller():
	var argent:=Color("c0bec0")
	var manteau:=Color("203d66")
	for s in [-1,1]:
		rond(.13*s,.12,.04,.13,.12,.2,NUIT)
		rond(.29*s,1.14,0,.126,.29,.15,manteau)
		rond(.32*s,.96,.055,.115,.045,.13,BLEU)
		rond(.32*s,.85,.075,.09,.11,.095,PEAU)
	var robe:=CylinderMesh.new()
	robe.top_radius=.35
	robe.radial_segments=18
	piece(robe,Vector3(0,.61,0),Vector3(.68,.44,.49),manteau)
	rond(0,1.15,0,.306,.36,.225,BLEU)
	rond(0,1.,0,.278,.047,.224,NUIT)
	rond(0,1.4,0,.245,.088,.225,manteau)
	rond(0,1.34,.213,.047,.056,.02,OR)
	rond(0,1.627,.02,.178,.204,.167,PEAU)
	rond(0,1.707,-.032,.19,.158,.17,argent)
	rond(0,1.61,.184,.036,.035,.044,PEAU)
	rond(0,1.557,.179,.047,.009,.01,NUIT)
	for s in [-1,1]:
		rond(.067*s,1.65,.172,.018,.022,.012,NUIT)
		rond(.069*s,1.693,.157,.046,.012,.014,argent)
		rond(.17*s,1.615,.014,.032,.046,.044,PEAU)
