extends RefCounted
const SET=preload("res://art/bosque.glb")
var pieces={}
var foliage=ShaderMaterial.new()
var wood=ShaderMaterial.new()
var water=ShaderMaterial.new()
var ground
var drops
var quality
static func altitude(pos):
	var p=Vector2(pos.x,pos.z)
	var q=p.abs()
	var d=minf(minf(q.x,q.y),minf(absf(q.x-17.94),absf(q.y-13.12)))
	d=minf(d,absf(p.x-9.-1.32*sin(.24*p.y))-1.6)
	return smoothstep(1.55,5.9,d)*(.96+.54*sin(p.x*.57+p.y*.27)+.32*cos(p.y*.62))
func item(host,id,pos,size,angle=0.):
	var m=MeshInstance3D.new()
	m.mesh=pieces[id]
	m.position=pos
	m.position.y+=altitude(pos)-.035
	m.scale=Vector3.ONE*size
	m.rotation.y=angle
	m.set_meta("obstacle",id)
	var tree=id in ["Bamboo","Cherry"]
	m.material_override=foliage if tree else wood
	m.visibility_range_end=[15.,21.,27.,34.][quality] if tree else 38.
	host.add_child(m)
	return m
func setup(h,g,base):
	quality=g.path.data.quality
	var scene=SET.instantiate()
	for obj in scene.find_children("*","MeshInstance3D",true,false):pieces[obj.name]=obj.mesh
	scene.free()
	wood.shader=preload("res://art/grove.gdshader")
	wood.set_shader_parameter("wind",0.)
	foliage.shader=wood.shader
	foliage.set_shader_parameter("wind",.16 if quality==0 else 1.)
	ground=h.grass
	ground.shader=preload("res://art/foothills.gdshader")
	base.mesh.subdivide_width=151
	base.mesh.subdivide_depth=135
	var stream=MeshInstance3D.new()
	stream.mesh=PlaneMesh.new()
	stream.mesh.size=Vector2(6.4,54.)
	stream.position=Vector3(9,.016,1.4)
	water.shader=preload("res://art/stream.gdshader")
	stream.material_override=water
	h.add_child(stream)
	for mat in [ground,water]:mat.set_shader_parameter("detail",float(quality>=2))
	var rng=RandomNumberGenerator.new()
	rng.seed=1301
	var geo=h.geo
	# Long ridges behind the village with layered karst pinnacles.
	for j in 44:
		var a=j*2.4
		var b=Vector3(39*cos(a),-1,33*sin(a))
		var cap=rng.randf_range(6.,19.)
		var radius=rng.randf_range(2.1,5.4)
		geo.post(b,cap,radius*1.24,radius*.65,["315561","39646a","47737a"][j%3],7)
		for r in 5:
			var side=Vector3.RIGHT.rotated(Vector3.UP,r*2.4+j)
			var rise=cap*rng.randf_range(.56,1.08)
			var base_point=b+side*radius*.62
			geo.post(base_point,rise,radius*.57,radius*.3,["354d55","3d6161","467475"][r%3],6)
			geo.rock(base_point+Vector3.UP*rise,Vector3(radius*.41,1.,radius*.46),"427765")
			for n in 3:
				var peak=base_point+Vector3.UP*rise+side.rotated(Vector3.UP,n*2.)*radius*.18
				geo.post(peak,1.35,.091,.07,"3c3536",4)
				geo.rock(peak+Vector3.UP*1.28,Vector3(.94,.48,.95),"2c6459")
		geo.rock(b+Vector3.UP*cap,Vector3(radius*.84,1.8,radius*.84),"447260")
		if j%5==0:h.sc.part(h,"Pagoda",b+Vector3.UP*(cap+1.),.54)
	for d in [-1,1]:
		item(h,"Cherry",Vector3(3.7*d,0,-3.2),1.04,.43*d)
		item(h,"Cherry",Vector3(-17.94+2.77*d,0,-18.9),.9,d)
		item(h,"Weaver",Vector3(-17.94+2.18*d,0,-11.1),.76,-d*1.4)
		item(h,"TeaHouse",Vector3(-17.94+4.34*d,0,-13.3),1.,-d*PI*.5)
		for j in 3:
			item(h,"Bamboo",Vector3(d*(3.4+j*.45),0,-6.2-j*2.6),1.01,j)
		for k in 10:
			var v=Vector3(d*(2.3+.17*k),0,-3.9-rng.randf_range(-.55,.44))
			geo.rock(v,Vector3(.42,rng.randf_range(.14,.46),.5),"44615a")
	item(h,"TeaHouse",Vector3(-17.94,0,-20.8),1.36)
	h.sc.part(h,"Pagoda",Vector3(-22.,1.,-24),1.55)
	for k in 3:
		var start=Vector3(-21.7,3.67,-17.+k*4.)
		for i in 14:
			var u=(i+1.)/14.
			var end=Vector3(-21.7+7.6*u,3.67-.89*sin(PI*u),start.z)
			geo.beam(start,end,.018,.018,"402c2a",4)
			if i%2==0:
				geo.post(end-Vector3.UP*.44,.43,.134,.128,"fa4e32",8)
				geo.post(end-Vector3.UP*.37,.26,.14,.14,"ffcd60",8)
				geo.post(end-Vector3.UP*.61,.17,.024,.024,"ec4628",5)
			start=end
	for z in [-13.12,0.,13.12]:
		var mid=9.+1.32*sin(z*.24)
		for d in [-1,1]:
			for j in 5:
				var v=Vector3(mid+(j-2)*1.23,0,z+d*1.19)
				geo.post(v+Vector3.UP*.56,.085,.12,.12,"ffc358",6)
				if j in [0,4]:
					geo.post(v,.99,.073,.066,"512f2c",6)
					geo.post(v+Vector3.UP*.96,.38,.163,.163,"ffb74b",8)
					geo.post(v+Vector3.UP*1.34,.19,.26,.035,"304559",6)
			for i in 22:
				var b=Vector3(mid+(i-11)*.218,0,z+d*1.19)
				geo.post(b,.49,.031,.031,"9e4132",4)
	for j in [44,71,97,126][quality]:
		var pos=Vector3(rng.randf_range(-31.,31.),0,rng.randf_range(-25.,25.))
		if minf(absf(pos.x),absf(pos.z))<2.6 or pos.length()<5.2:continue
		if absf(absf(pos.x)-18.)<5. or absf(absf(pos.z)-13.12)<1.55:continue
		if absf(pos.x-9.-1.32*sin(.24*pos.z))<2.:continue
		item(h,"Cherry" if j%6==0 else "Bamboo",pos,rng.randf_range(.67,1.16),j*.86)
	for j in [210,490,830,1280][quality]:
		var pos=Vector3(rng.randf_range(-27.,27.),0,rng.randf_range(-22.,22.))
		if j%3==0:pos*=.4
		if minf(absf(pos.x),absf(pos.z))<1.5 or pos.length()<3.8 or pos.distance_to(Vector3(-2.73,0,2.05))<1.18 or pos.distance_to(Vector3(2.73,0,-2.05))<1.18:continue
		if absf(absf(pos.x)-18.)<1.4 or absf(absf(pos.z)-13.12)<1.3:continue
		var edge=absf(pos.x-9.-1.32*sin(pos.z*.24))
		if edge<1.58:continue
		pos.y=altitude(pos)-.02
		if edge<1.94:geo.rock(pos,Vector3(.31,.23,.39),"527065",6)
		for j2 in 7:
			var dir=Vector3.RIGHT.rotated(Vector3.UP,j2*2.4+j)
			var side=dir.cross(Vector3.UP)*.055
			var root=pos+dir*.09
			geo.tri(root-side,root+dir*.29+Vector3.UP*rng.randf_range(.13,.49),root+side,["7ea949","6caa66","9eba4f","378164"][j2%4])
		if j%8==0:geo.rock(pos+Vector3.UP*.31,Vector3(.088,.078,.096),"ffb8b0",5)
	for j in 133:
		var z=rng.randf_range(-24.,24.)
		if absf(z)<1.5 or absf(absf(z)-13.12)<1.5:continue
		var pos=Vector3(9.+1.32*sin(z*.24)+(1.6+rng.randf()*.26)*(-1 if j%2 else 1),0,z)
		geo.rock(pos,Vector3(.27,.18,.36)*rng.randf_range(.55,1.63),"496c69",6)
		if j%6==1:h.sc.part(h,"Lotus",pos.lerp(Vector3(9,0,z),.28)+Vector3.UP*.02,.39)
	drops=CPUParticles3D.new()
	drops.amount=[42,138,228,365][quality]
	drops.lifetime=.89
	drops.preprocess=.84
	drops.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents=Vector3(6.,1.,6.)
	drops.direction=Vector3(.13,-1.,0.)
	drops.spread=2.
	drops.initial_velocity_min=8.
	drops.initial_velocity_max=11.
	drops.gravity=Vector3(.3,-3.,0.)
	drops.mesh=BoxMesh.new()
	drops.mesh.size=Vector3(.012,.26,.012)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("b2e7f488")
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	drops.mesh.material=mat
	drops.emitting=false
	h.add_child(drops)
func tick(o,a):
	var dim=o.g.scape.dusk
	ground.set_shader_parameter("traveler",Vector2(a.position.x,a.position.z))
	var now=int(o.field[0])%480 if o.field.size()>0 else 0
	var rain=smoothstep(360.,375.,float(now))*(1.-smoothstep(432.,450.,float(now)))
	drops.position=a.position+Vector3.UP*6.
	drops.emitting=rain>.32
	for mat in [water,ground]:
		mat.set_shader_parameter("rain",rain)
		mat.set_shader_parameter("dusk",dim+.13*rain*(1.-dim))
	for mat in [foliage,wood]:mat.set_shader_parameter("dusk",dim)
