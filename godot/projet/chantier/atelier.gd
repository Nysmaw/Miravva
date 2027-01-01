@tool
extends RefCounted
# Une surface indexée pour tout un niveau de détail. UV en mètres, UV2 pour le filet sur les arêtes.
var st := SurfaceTool.new()
var fin:bool
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const FER=Color("38475a")
const BRONZE=Color("efa433")
const CABLE=Color("d9a361")
const CHENE=Color("964521")
const TECK=Color("c26930")
const MIEL=Color("e4984e")
const BRUN=Color("602c1a")
const BLEU=Color("1555bd")
const CRAIE=Color("ffdfaa")
enum {BOIS, TUILE, PIERRE, METAL, VERRE, POUSSIERE}

func _init(detail:bool):
	fin=detail
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color,style:=BOIS):
	var u:=b-a
	var v:=d-a
	var n:=u.cross(v).normalized()
	var dims:=Vector2(u.length(),v.length())
	col.a=float(style)/10.
	st.set_color(col)
	st.set_normal(n)
	for k in [0,2,1,0,3,2]:
		var f:=Vector2(float(k==1 or k==2),float(k>=2))
		st.set_uv(f*dims)
		st.set_uv2(f)
		st.add_vertex([a,b,c,d][k])

func bloc(p:Vector3,t:Vector3,col:Color,rot:=Basis.IDENTITY,style:=BOIS):
	var axes:=[rot.x*t.x*.5,rot.y*t.y*.5,rot.z*t.z*.5]
	for i in 3:
		for s in [-1,1]:
			var r:Vector3=p+axes[i]*s
			var u:Vector3=axes[(i+1)%3]*s
			var v:Vector3=axes[(i+2)%3]
			face(r-u-v,r+u-v,r+u+v,r-u+v,col,style)

func poutre(a:Vector3,b:Vector3,l:float,col:Color,h:=0.,style:=BOIS):
	var v:=b-a
	bloc((a+b)*.5,Vector3(l,h if h>0 else l,v.length()),col,Basis(Quaternion(Z,v.normalized())),style)

func rond(a:Vector3,b:Vector3,r:float,col:Color,n:=8,style:=METAL):
	var w:=(b-a).normalized()
	var u:=w.cross(X if absf(w.x)<.8 else Y).normalized()*r
	for i in n:
		var v:=u.rotated(w,TAU/n)
		face(a+u,a+v,b+v,b+u,col,style)
		bouchon(a,a+v,a+u,col,style)
		bouchon(b,b+u,b+v,col,style)
		u=v

func bouchon(a:Vector3,b:Vector3,c:Vector3,col:Color,style:int):
	st.set_normal((b-a).cross(c-a).normalized())
	col.a=float(style)/10.
	st.set_color(col)
	st.set_uv2(Vector2(.5,.5))
	for p in [a,c,b]:
		st.set_uv(Vector2(p.x,p.y+p.z))
		st.add_vertex(p)

func anneau(p:Vector3,axe:Vector3,r:float,e:float,col:Color,segments:=16):
	var u:=axe.cross(Y if absf(axe.y)<.8 else X).normalized()*r
	for i in segments:
		var v:=u.rotated(axe,TAU/segments)
		poutre(p+u,p+v,e,col,0,METAL)
		u=v

func finir()->ArrayMesh:
	st.index()
	return st.commit()
