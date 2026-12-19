extends RefCounted
# Batch flat-shaded geometry. Vertex colors include a warm rim from the west.
var st=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
var light=Vector3(-0.65,0.9,0.34).normalized()
func _init():
	rng.seed=7895
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func tri(a,b,c,hue,shade=true):
	var col=Color(hue)
	if shade:
		var n=(b-a).cross(c-a).normalized()
		var k=clampf(0.85+n.dot(light)*0.29,0.52,1.15)
		col=Color(col.r*k,col.g*(k*0.91+0.09),col.b*(k*0.65+0.35))
	st.set_color(col)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func quad(a,b,c,d,col,lit=true):
	tri(a,b,c,col,lit)
	tri(c,d,a,col,lit)

func beam(a,b,r,s,col,n=8,aspect=1.0):
	var axis=(b-a).normalized()
	var u=axis.cross(Vector3.FORWARD if abs(axis.z)<0.92 else Vector3.RIGHT).normalized()
	var v=axis.cross(u)
	for i in n:
		var f=TAU*(i+0.5)/n
		var g=f+TAU/n
		var p=u*cos(f)+v*sin(f)*aspect
		var q=u*cos(g)+v*sin(g)*aspect
		quad(a+p*r,a+q*r,b+q*s,b+p*s,col)
		if s>0: tri(b,b+p*s,b+q*s,col)
		if r>0: tri(a,a+q*r,a+p*r,col)

func post(p,y,r,s,col,n=8,aspect=1.0):
	beam(p,p+Vector3.UP*y,r,s,col,n,aspect)

func tile(p,x,y,z,col):
	post(p,y,x*0.7071,x*0.7071,col,4,z/x)

func ring(p,r,w,col,n=80):
	for i in n:
		var a=Vector3(cos(i*TAU/n),0,sin(i*TAU/n))
		var b=a.rotated(Vector3.DOWN,TAU/n)
		quad(p+r*a,p+r*b,p+(r+w)*b,p+(r+w)*a,col,false)

func rock(p,r,col,n=7):
	var pts=[]
	for i in n:
		var a=TAU*i/n
		pts.append(Vector3(cos(a),rng.randf_range(-0.2,0.2),sin(a))*rng.randf_range(0.8,1.15)*r+p)
	for i in n:
		tri(p+Vector3.UP*r.y,pts[i],pts[i-1],col)
		tri(pts[i-1],pts[i],p+Vector3.DOWN*r.y,col)

func build(parent):
	var model=MeshInstance3D.new()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	model.mesh=st.commit()
	parent.add_child(model)
	return model
