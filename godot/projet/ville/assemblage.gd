@tool
extends RefCounted
# Pièces opaques répétées. Un seul envoi par secteur et par matériau.
var points := PackedVector3Array()
var normales := PackedVector3Array()
var couleurs := PackedColorArray()
var indices := PackedInt32Array()
var formes := {}

func piece(mesh:Mesh,t:Transform3D,c:Color):
	if not formes.has(mesh):
		formes[mesh]=mesh.surface_get_arrays(0)
	var a:Array=formes[mesh]
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var f:PackedInt32Array=a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
	var debut:=points.size()
	points.append_array(t*v)
	var norm:=t.basis.inverse().transposed()
	for x in n:
		normales.append((norm*x).normalized())
		couleurs.append(c)
	if f.is_empty():
		for i in v.size(): indices.append(debut+i)
	else:
		for i in f: indices.append(debut+i)

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,teinte:Color):
	var k:=points.size()
	var n:=(c-a).cross(b-a).normalized()
	points.append_array([a,b,c,d])
	for i in 4:
		normales.append(n)
		couleurs.append(teinte)
	indices.append_array([k,k+1,k+2,k,k+2,k+3])

func finir()->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=points
	a[Mesh.ARRAY_NORMAL]=normales
	a[Mesh.ARRAY_COLOR]=couleurs
	a[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return mesh
