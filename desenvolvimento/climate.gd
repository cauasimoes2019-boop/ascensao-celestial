extends RefCounted
const SET=preload("res://art/bosque.glb")
var pieces={}
var motes
var sails=[]
var floating=[]
var cloth
var material=ShaderMaterial.new()
var quality
func item(h,id,p,size,angle=0.):
	var n=MeshInstance3D.new()
	n.mesh=pieces[id]
	n.material_override=material if id in ["Cherry","Bamboo"] else h.sc.temples
	n.position=p
	n.position.y+=h.height_at(p)
	n.scale=Vector3.ONE*size
	n.rotation.y=angle
	n.set_meta("obstacle",id)
	n.visibility_range_end=[16.,22.,29.,36.][quality]
	h.add_child(n)
func build(h,g):
	quality=g.path.data.quality
	var src=SET.instantiate()
	for m in src.find_children("*","MeshInstance3D",true,false):pieces[m.name]=m.mesh
	src.free()
	material.shader=preload("res://art/grove.gdshader")
	var z=h.z
	var geo=h.geo
	var rng=h.rng
	var stone=h.STONE[z]
	for d in [-1,1]:
		match z:
			0:
				for j in 6:
					item(h,"TeaHouse",Vector3(d*6.8,0,-12+j*4.8),.9,-d*PI/2)
					item(h,"Weaver" if j%2 else "Cherry",Vector3(d*3.97,0,-12+j*4.8),.69,-d*PI/2)
				h.sc.part(h,"Pagoda",Vector3(d*4.6,0,-18),1.35)
			2,9:
				for j in 8:
					var top=Vector3(d*(9.3+rng.randf_range(0.,4.)),rng.randf_range(4.,9.),-19.+5.*j)
					if z==9:
						var rock=preload("res://shapes.gd").new()
						rock.post(Vector3.DOWN*3.1,3.,.12,2.42,stone,7)
						rock.post(Vector3.DOWN*.15,.27,2.47,2.42,"dae9fc",8)
						var island=rock.build(h)
						island.material_override=h.sc.rocks
						island.position=top
						h.sc.part(island,"Pavilion",Vector3.UP*.08,.72)
						floating.append([island,top])
					else:
						var cliff=preload("res://shapes.gd").new()
						cliff.post(Vector3.DOWN,top.y+1.,2.05,1.67,stone,8)
						for k in 6:
							var v=Vector3.RIGHT.rotated(Vector3.UP,k*2.4)*1.73
							cliff.post(v,top.y*(.63+.28*sin(k*1.7)),.94,.48,"446079",6)
						var crag=cliff.build(h)
						crag.material_override=h.sc.rocks
						crag.position=Vector3(top.x,0,top.z)
						crag.set_meta("obstacle","Pagoda")
						geo.post(top,.23,1.77,1.81,"c8e0e6",8)
						h.sc.part(h,"Pagoda" if j%3==0 else "Pavilion",top+Vector3.UP*.23,.61)
			3:
				for j in 8:
					var p=Vector3(d*(2.6+j*3.3),0,-16.)
					geo.tile(p,3.31,3.74,1.8,"744447")
					geo.tile(p+Vector3.UP*3.74,3.36,.23,2.1,"263c54")
					for k in 4:geo.tile(p+Vector3(k*.82-1.23,3.97,0),.55,.42,1.75,"945447")
					if j%3==0:h.sc.part(h,"Pavilion",p+Vector3.UP*3.93,.93)
				h.sc.part(h,"Pagoda",Vector3(d*3.6,0,-21),1.71)
				item(h,"Weaver",Vector3(d*3.55,0,-6.6),.89,-d*PI/2)
			4:
				for i in 12:
					var p=Vector3(d*(3.9+rng.randf()*1.3),0,-17.+i*3.1)
					p.y=h.height_at(p)
					var height=rng.randf_range(.9,4.3)
					geo.post(p,height,.66,.49,stone,8)
					for y in [0.,height-.15]:geo.post(p+Vector3.UP*y,.21,.71,.73,"b9a37a",8)
					for k in 4:geo.rock(p+Vector3(.86*cos(k),0,.86*sin(k)),Vector3(.56,.45,.52),"73695a")
			5:
				for j in 30:
					var p=Vector3(d*rng.randf_range(3.9,15.),0,rng.randf_range(-23.,22.))
					if absf(p.z)<2. or (p.z>0. and p.length()<9.):continue
					p.y=h.height_at(p)
					for i in 5:
						var v=Vector3(rng.randf_range(-1.,1.),rng.randf_range(.7,4.),rng.randf_range(-1.,1.))
						geo.beam(p,p+v,.48,.025,["822453","f74246","49243c","b92548","311831"][i],5)
					geo.ring(p+Vector3.UP*.02,.77,.052,"ff8638",16)
			6:
				for j in 13:
					var p=Vector3(d*(3.24+.4*sin(j)),0,-19.+3.15*j)
					p.y=h.height_at(p)
					geo.post(p,3.66,.069,.04,"483236",6)
					geo.post(p+Vector3.UP*3.66,.39,.1,0.,"ffcb59",5)
					geo.tile(p+Vector3.UP*3.27,1.23,.071,.072,"d99743")
					for k in 9:
						var q=p+Vector3((k-4)*.112,1.73+.22*absf(k-4)/4.,sin(k*.9)*.076)
						geo.tile(q,.119,3.27-q.y,.026,"e3ae57" if k in [0,4,8] else "8d1930")
			7:
				for j in 9:
					var p=Vector3(d*(6.2+rng.randf_range(0.,10.)),0,-24.+j*5.6)
					if absf(p.z)<2:continue
					p.y=h.height_at(p)
					var radius=rng.randf_range(1.6,3.5)
					for k in 6:
						geo.post(p+Vector3.UP*.54*k,.56,radius*(1.-k*.14),radius*(.9-k*.14),"cc874b" if k%2 else "edb770",4)
					geo.post(p+Vector3.UP*3.24,.58,radius*.18,0.,"ffdc76",4)
				for j in 5:
					var p=Vector3(d*3.65,0,-10.+j*4.45)
					p.y=h.height_at(p)
					geo.post(p,2.77,.14,.096,"955735",7)
					for k in 11:
						var dir=Vector3.RIGHT.rotated(Vector3.UP,k*2.4)
						var side=dir.cross(Vector3.UP)*.24
						var v=p+Vector3.UP*2.73
						var mid=v+dir*.78+Vector3.UP*.37
						geo.quad(v,mid+side,v+dir*1.73-Vector3.UP*.32,mid-side,"539357")
			8:
				for j in 5:
					var p=Vector3(d*4.5,0,-16.+j*7.5)
					item(h,"TeaHouse",p,.79,-d*PI/2)
					h.sc.part(h,"Lotus",Vector3(8.95,.025,p.z),.55)
				for i in 5:
					var boat=preload("res://shapes.gd").new()
					boat.post(Vector3.ZERO,.63,.64,1.04,"804432",8,2.6)
					boat.post(Vector3.UP*.62,.13,1.06,1.09,"f0be74",8,2.6)
					boat.tile(Vector3(0,.74,-.8),1.31,.62,1.25,"8a3c32")
					boat.tile(Vector3(0,1.36,-.8),1.72,.12,1.68,"253754")
					for side in [-1,1]:
						boat.beam(Vector3(side*.92,.73,0),Vector3(0,1.24,2.61),.094,.059,"803536")
						boat.beam(Vector3(side*.92,.73,0),Vector3(0,1.24,-2.61),.094,.059,"803536")
						boat.beam(Vector3(0,4.88,0),Vector3(0,1.21,side*2.59),.017,.017,"472739")
						boat.post(Vector3(side*.68,1.02,-.26),.28,.105,.105,"ffcb60",6)
					boat.post(Vector3.ZERO,4.82,.073,.045,"563538")
					for k in 7:
						boat.tile(Vector3(0,1.05+k*.48,.38*sin(k*.5)),3.1-k*.19,.46,.12,"a73733" if i%2 else "ffc77d")
					var obj=boat.build(h)
					obj.material_override=h.sc.rocks
					obj.position=Vector3(d*(12.+4.8*i),0,-27.+i*1.14)
					obj.rotation.y=.9*d
					sails.append([obj,obj.position])
	if z==2:
		for j in 3:
			var depth=-6.3-j*8.5
			var level=5.8+j*.72
			for i in 42:
				var x=-10.25+i*.5
				var y=level-1.66*cos(x*.15)
				geo.tile(Vector3(x,y,depth),.472,.104,1.62,"945e40" if i%2 else "7b4839")
				for d in [-1,1]:
					var p=Vector3(x,y,depth+d*.75)
					if i%3==0:geo.post(p,1.,.053,.041,"723625",5)
					var v=Vector3(.5,1.66*(cos(x*.15)-cos((x+.5)*.15)),0.)
					geo.beam(p+Vector3.UP,p+Vector3.UP+v,.043,.043,"d9a453",5)
					if i%6==0:geo.post(p+Vector3.UP,.24,.096,.096,"ffb63e",6)
	if z==9:
		var crown=preload("res://shapes.gd").new()
		for i in 64:
			var v=Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/64)
			var next=Vector3.RIGHT.rotated(Vector3.BACK,TAU*(i+1)/64)
			crown.beam(v*3.6,next*3.6,.104,.104,"ffcf72",6)
			crown.beam(v*3.34,next*3.34,.044,.044,"8adcca",5)
			if i%4==0:
				crown.beam(v*3.44,v*4.05,.128,.007,"f1c05e",6)
				crown.rock(v*3.14,Vector3(.092,.12,.076),"c8fffd",5)
		var halo=crown.build(h)
		halo.position=Vector3(0,4.4,-10)
		floating.append([halo,halo.position])
		for d in [-1,1]:
			for k in 5:
				var v=Vector3(d*(2.77+.22*k),0,-4.-3.*k)
				v.y=h.height_at(v)
				geo.post(v,2.56,.23,.157,"cbe5ff",8)
				geo.post(v+Vector3.UP*2.38,.25,.32,.32,"e6ac5d",8)
				geo.rock(v+Vector3.UP*3.12,Vector3(.24,.42,.24),"84dccc")
	if z in [4,6]:
		for j in 27:
			var p=Vector3(rng.randf_range(-29.,29.),0,rng.randf_range(-20.,20.))
			if absf(p.x)>4. and absf(p.z)>2. and p.length()>6.:
				item(h,"Cherry" if z==6 else "Bamboo",p,.64+rng.randf()*.6,j)
		for j in [180,380,540,810][quality]:
			var p=Vector3(rng.randf_range(-21.,21.),0,rng.randf_range(-17.,17.))
			if absf(p.x)<1.26 or absf(p.z)<1.26 or absf(p.x-9.-1.32*sin(p.z*.24))<2. or p.length()<3.8:continue
			p.y=h.height_at(p)-.042
			for i in 7:
				var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
				var v=p+dir*.26
				var tip=v+dir*.15+Vector3.UP*rng.randf_range(.24,.68)
				geo.tri(v,tip,v+dir.cross(Vector3.UP)*.13,"f59245" if z==6 else "819554")
				if i%3==0:geo.rock(tip,Vector3(.065,.088,.064),"ffe3a5" if z==6 else "bc90cb",4)
	if z==5:
		for d in [-1,1]:
			for i in 6:
				var p=Vector3(3.2*d,0,-5.5-i*3.)
				p.y=h.height_at(p)
				geo.post(p,3.1,.44,.19,"381c39",6)
				geo.post(p+Vector3.UP*2.47,.15,.326,.326,"ff9738",6)
				geo.rock(p+Vector3.UP*3.5,Vector3(.38,.66,.38),"ffac3f")
	if z in [0,3]:
		for j in 6:
			var a=Vector3(-5.,4.26,-13.+j*4.75)
			for k in 20:
				var u=(k+1)/20.
				var b=Vector3(-5.+10.*u,4.26-.92*sin(PI*u),a.z)
				geo.beam(a,b,.017,.017,"532f26",4)
				if k%2:
					geo.post(b-Vector3.UP*.51,.49,.17,.17,"fd4c27",8)
					geo.post(b-Vector3.UP*.39,.26,.184,.184,"ffe08a",8)
				a=b
	if z==4:
		for i in 32:
			var a=PI*i/32.
			var b=PI*(i+1)/32.
			geo.beam(Vector3(3.2*cos(a),.4+3.2*sin(a),-8),Vector3(3.2*cos(b),.4+3.2*sin(b),-8),.39,.39,"998b75" if i%3 else "ebc173",7)
	if z in [0,3,4,6,8]:
		for i in 25:
			var p=Vector3(rng.randf_range(-26,26),0,rng.randf_range(-22,22))
			if absf(p.x)>11 and absf(p.z)>3 and absf(absf(p.x)-18.)>4:
				item(h,"Cherry" if z!=4 else "Bamboo",p,rng.randf_range(.54,1.2),i)
	motes=CPUParticles3D.new()
	motes.amount=[32,70,148,240][quality]
	motes.lifetime=4.
	motes.preprocess=2.
	motes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents=Vector3(7.,3.,7.)
	motes.gravity=Vector3(.15,-.24,.018)
	motes.direction=Vector3(.5,-1,0)
	motes.initial_velocity_min=.45
	motes.initial_velocity_max=1.18
	motes.mesh=QuadMesh.new()
	motes.mesh.size=Vector2(.039,.039)
	cloth=StandardMaterial3D.new()
	cloth.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cloth.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	cloth.albedo_color=Color(["ffca57","87ac67","edffff","ff9973","f3d094","ff7831","ffc175","f1c37a","c2ffff","ffffff"][z])
	motes.mesh.material=cloth
	h.add_child(motes)
func tick(h,o,a):
	var z=h.z
	var t=o.g.time
	material.set_shader_parameter("dusk",h.sc.dusk)
	for row in floating:
		row[0].position=row[1]+Vector3.UP*.48*sin(t*.65+row[1].z)
	for row in sails:
		row[0].position=row[1]+Vector3.UP*(.14+.13*sin(t*1.42+row[1].x))
		row[0].rotation.z=.04*sin(t+row[1].x)
	var s=int(o.field[0])%480 if o.field.size()>0 else 0
	var fog=Color(["f5bd86","85c8a2","cce4fa","efb778","bea67f","c52b38","ffa478","ffc375","8ecedb","dceaff"][z])
	h.sc.env.fog_light_color=fog.lerp(Color("542442" if z==5 else "374c75"),h.sc.dusk*.83)
	var storm=smoothstep(360.,373.,float(s))*(1.-smoothstep(430.,458.,float(s)))
	h.sc.env.fog_depth_end=lerpf(55.,26.,storm)
	motes.position=a.position+Vector3.UP*(.41 if z==5 else 3.4)
	motes.gravity=Vector3(.14+storm*1.87,.65 if z==5 else -.32-storm*.55,0)
	h.grass.set_shader_parameter("storm",storm)
	h.sc.wind.visible=false
