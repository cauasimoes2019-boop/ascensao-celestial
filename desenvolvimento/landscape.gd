extends Node
const SET=preload("res://art/vale.glb")
const G=preload("res://shapes.gd")
const T=preload("res://art/temple.gdshader")
const WATER=preload("res://art/pool.gdshader")
var pieces={}
var dusk=-1.
var sky_mat=ShaderMaterial.new()
var lake=ShaderMaterial.new()
var fall=ShaderMaterial.new()
var temples=ShaderMaterial.new()
var rocks=ShaderMaterial.new()
var env
var g
var hero_shadow
var foe_shadow
var garden=ShaderMaterial.new()
var wind
var clock=0.
func bind(game):
	g=game
	var models=SET.instantiate()
	for part in models.find_children("*","MeshInstance3D",true,false): pieces[part.name]=part.mesh
	models.free()
	env=g.get_world_3d().environment
	sky_mat.shader=preload("res://art/sky.gdshader")
	env.sky.sky_material=sky_mat
	temples.shader=T
	temples.set_shader_parameter("imported",true)
	rocks.shader=T
	garden.shader=preload("res://art/meadow.gdshader")
	lake.shader=WATER
	fall.shader=WATER
	fall.set_shader_parameter("falls",true)
	for node in [g.terrace,g.sanctuary]:
		for part in node.get_children():
			if part is MeshInstance3D: part.material_override=rocks
	build_terrace(g.terrace)
	build_pool(g.sanctuary)
	hero_shadow=shadow()
	foe_shadow=shadow()
	wind=CPUParticles3D.new()
	wind.amount=72
	wind.lifetime=9
	wind.preprocess=5
	wind.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	wind.emission_box_extents=Vector3(8,1.5,6)
	wind.gravity=Vector3(.045,-.18,0)
	wind.direction=Vector3(1,-.49,0)
	wind.initial_velocity_min=.45
	wind.initial_velocity_max=.96
	wind.angular_velocity_min=-113
	wind.angular_velocity_max=110
	wind.scale_amount_min=.45
	wind.scale_amount_max=1.08
	var leaf=QuadMesh.new()
	leaf.size=Vector2(.065,.035)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color=Color("ffb9b1")
	leaf.material=m
	wind.mesh=leaf
	g.add_child(wind)
func shadow():
	var node=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(1.38,2.98)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	render_mode unshaded,blend_mix,depth_draw_never;
	void fragment(){float d=length((UV-.5)*vec2(2.,2.));ALBEDO=vec3(.028,.078,.16);ALPHA=.47*(1.-smoothstep(.54,1.,d));}"""
	node.mesh=plane
	node.material_override=mat
	g.add_child(node)
	return node
func follow_shadow(a,b):
	var f=Vector3(.75,0,.56).normalized()
	a.position=Vector3(b.position.x,.054,b.position.z)+f*.63
	a.rotation.y=atan2(f.x,f.z)
	a.visible=b.visible
	if g.scene in ["fight","result"] and a.position.length()>7.75:a.visible=false
func part(parent,id,p,scale_factor,turn=0.):
	var model=MeshInstance3D.new()
	model.mesh=pieces[id]
	model.position=p
	model.scale=Vector3.ONE*scale_factor
	model.rotation.y=turn
	model.material_override=temples
	parent.add_child(model)
	if id in ["Arch","Pavilion","Pagoda","Festival"]:
		model.set_meta("obstacle",id)
	return model
func plane(parent,p,size,vertical=false):
	var mesh=PlaneMesh.new()
	mesh.size=size
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.position=p
	if vertical:n.rotation.x=PI/2
	n.material_override=fall if vertical else lake
	parent.add_child(n)
func build_pool(parent):
	plane(parent,Vector3(0,-.275,0),Vector2(36,36))
	var geo=G.new()
	for i in 7:
		var x=-3.7+i*1.36
		var h=4.+.83*cos(i*.8)
		geo.rock(Vector3(x,-.55,-9),Vector3(1.83,h+2.,2.),"274359",7)
		if i in [2,3,6]:
			plane(parent,Vector3(x,h*.5-.25,-7.06),Vector2(1.13,h+.24),true)
			for j in 12:
				geo.rock(Vector3(x+geo.rng.randf_range(-.62,.62),-.166,-6.9+geo.rng.randf_range(-.42,.42)),Vector3(.32,.22,.3),"b0e7ec")
	part(parent,"Pavilion",Vector3(2.74,3.52,-8.8),.75)
	for i in 9:
		var angle=i*2.4
		part(parent,"Lotus",Vector3(.97+sin(angle)*3.1,-.255,cos(angle)*3.1),.33+i%3*.07,angle)
	geo.build(parent).material_override=rocks
func build_terrace(parent):
	part(parent,"Pagoda",Vector3(-2.7,-1.79,-15),1.18)
	part(parent,"Pagoda",Vector3(10,-3.28,-19),1.34)
	part(parent,"Pagoda",Vector3(-12,-4.5,-26),1.9)
	part(parent,"Arch",Vector3(0,0,-8.31),.75)
	var geo=G.new()
	for d in [-1,1]:
		var left=Vector3(d*1.65,2.99,-8.34)
		for i in 15:
			var u=(i+1)/15.
			var right=Vector3(d*(1.65+u*9),2.99+2*u-1.15*sin(u*PI),-8.34+u*5.)
			geo.beam(left,right,.011,.011,"412437",4)
			if i%2==0:
				geo.beam(right,right-Vector3.UP*.24,.01,.01,"421e32",4)
				geo.post(right-Vector3.UP*.5,.33,.15,.15,"f85539")
				geo.post(right-Vector3.UP*.44,.216,.155,.155,"ffe097")
				geo.post(right-Vector3.UP*.64,.16,.018,.023,"ff8a53")
			left=right
		for j in 3:
			var pos=Vector3(d*(6.7+9.1*j),2.67+3.69*j,-27+2.2*j)
			geo.post(pos-Vector3.UP*3.,3.,.18,2.4,"395367",9)
			geo.post(pos,.18,2.42,2.49,"568385",9)
			part(parent,"Pavilion",pos,.68)
	geo.build(parent).material_override=rocks
func dress(parent,id):
	for n in parent.get_children():
		if n is MeshInstance3D:n.material_override=rocks
	garden.set_shader_parameter("meadow",Color(["5e9976","b48365","538ca9","8770b6","796758","672749","943845","d5a660","27768b","c4dedb"][id]))
	garden.set_shader_parameter("region",id)
	var base=MeshInstance3D.new()
	var floor_model=CylinderMesh.new()
	floor_model.height=.012
	floor_model.top_radius=15.98
	floor_model.bottom_radius=15.98
	floor_model.radial_segments=48
	base.mesh=floor_model
	base.material_override=garden
	parent.add_child(base)
	var flora=preload("res://valley.gd").new()
	for j in 265:
		var p=Vector3(flora.rng.randf_range(-15,15),.014,flora.rng.randf_range(-15,15))
		if p.length()>14.72 or p.length()<1.35:continue
		if id in [1,3]:
			flora.tri(p,p+Vector3(.074,.011,.032),p+Vector3(.016,0,.089),"f2a89c")
			continue
		for i in 5:
			var h=flora.rng.randf_range(.09,.24)
			var side=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
			flora.tri(p-side*.065,p+side*.36+Vector3.UP*h,p+side*.108,["408475","8ccc84","6bb98b","50857e","c2d784"][i])
		if j%5==0:flora.rock(p+Vector3.UP*.16,Vector3(.094,.09,.087),"ffd996",5)
	flora.build(parent).material_override=rocks
	for j in 13:
		var p=Vector3.BACK.rotated(Vector3.UP,j*TAU/13)*11.9
		if j%2==1:
			flora=preload("res://valley.gd").new()
			flora.lamp(p)
			flora.build(parent).material_override=rocks
	for j in [3,4,5]:
		var point=parent.vec(j)
		var shade=G.new()
		shade.post(point+Vector3.UP*.019,.001,1.72,1.72,"4a5457",24)
		shade.build(parent).material_override=rocks
	part(parent,"Arch",parent.vec(5),.95,id*.31)
	part(parent,"Pavilion",parent.vec(3),.74)
	part(parent,"Pagoda" if id==3 else "Pavilion",parent.vec(4),.86)
	if id in [1,3]:part(parent,"Festival",Vector3.ZERO,1.85)
	plane(parent,Vector3(0,-.62,0),Vector2(85,85))
func tick(dt):
	clock+=dt
	var d=g.path.data
	var dim=clampf(.5-.78*cos(clock*TAU/360.),0.,1.) if d.sun==0 else float(d.sun-1)
	if absf(dim-dusk)>.004 or (dim in [0.,1.] and dim!=dusk):
		dusk=dim
		for m in [lake,fall,rocks,temples,sky_mat,g.hero.skin,g.rival.skin,g.hero.eyes,g.rival.eyes,garden]:
			m.set_shader_parameter("dusk",dim)
		env.fog_light_color=Color("ffd3bb").lerp(Color("374c75"),dim)
		env.fog_depth_begin=8.8
		env.fog_depth_end=55
		env.fog_depth_curve=1.24
		wind.mesh.material.albedo_color=Color("ffbbbc").lerp(Color("fff1a4"),dim)
	follow_shadow(hero_shadow,g.hero)
	follow_shadow(foe_shadow,g.rival)
	g.hero.sparks.visible=not d.low
	g.rival.sparks.visible=not d.low
	wind.visible=not d.low
	wind.position=g.hero.position+Vector3(-2.,4.,-1.)

func avoid(parent,hero,cam):
	var ray=cam-hero
	var span=ray.length_squared()
	for n in parent.get_children():
		if not n.has_meta("obstacle"):continue
		var id=n.get_meta("obstacle")
		if id=="Festival":continue
		var v=n.position-hero
		var u=clampf(v.dot(ray)/maxf(.01,span),0.,1.)
		var dx=Vector2(v.x-ray.x*u,v.z-ray.z*u)
		n.visible=not (u>.018 and dx.length()<(3.22 if id=="Cherry" else 2.25)*n.scale.x and v.y+(9. if id=="Pagoda" else 4.4)*n.scale.x>ray.y*u)
