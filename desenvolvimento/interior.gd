extends Node3D
const X=preload("res://expedition.gd")
const R=preload("res://rhythm.gd")
const Geo=preload("res://shapes.gd")
const TINT=["ffbf74","73efcf","91d9fb","f6c35b","ac97fd","ff645c","ff9369","ffd680","53e7f6","cff4ff"]
var sun=DirectionalLight3D.new()
var mantle_mesh
var seals=[]
var guides=[]
var z
var index
var gem
var sc
var walls=[]
func height_at(_p):return 0.
func make(g,zone,site):
	g.add_child(self)
	z=zone
	index=site
	sc=g.scape
	var assets=preload("res://art/bosque.glb").instantiate()
	var parts={}
	for m in assets.find_children("*","MeshInstance3D",true,false):parts[m.name]=m.mesh
	mantle_mesh=parts.Mantle
	assets.free()
	sun.shadow_enabled=g.path.data.quality>0
	sun.directional_shadow_max_distance=21.
	sun.rotation_degrees=Vector3(-56,32,0)
	add_child(sun)
	var rng=RandomNumberGenerator.new()
	rng.seed=z*13+index
	var category=X.kind(z,index)
	var cave=category in ["Caverna","Masmorra","Chefe"]
	var town=category in ["Vila","Cidade"]
	var arena=category=="Chefe"
	var stone=["364354","1f514a","416b7d","713949","5c544f","4e273d","6e4143","886148","246476","607a96"][z]
	var glow="ff6034" if category=="Masmorra" else TINT[z]
	if category=="Masmorra":
		stone="482a39"
		sun.light_color=Color("ffb585")
	var geo=Geo.new()
	var floor_node=MeshInstance3D.new()
	floor_node.mesh=PlaneMesh.new()
	floor_node.mesh.size=Vector2(28,32)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/hall.gdshader")
	mat.set_shader_parameter("tint",Color(stone if cave else "747369" if town else "96694e"))
	mat.set_shader_parameter("tile",not cave)
	floor_node.material_override=mat
	floor_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_node)
	for d in [-1,1]:
		for axis in 2:
			for j in 19:
				var p=Vector3(d*9.85,0,(j-9)*1.29) if axis==0 else Vector3((j-9)*1.13,0,d*11.85)
				var rise=rng.randf_range(2.8,6.8)
				if p.z>8:rise=1.22
				if cave:
					geo.rock(p,Vector3(1.26,rise,1.47),stone)
					if j%3==1:
						for n in 4:geo.beam(p*.919,p*.86+Vector3(.21*n,.48+1.34*rng.randf(),.12*n),.19,.018,glow,5)
				else:
					geo.tile(p,1.35,1.4 if town or p.z>8 else 4.9,1.32,stone)
					geo.post(p+Vector3.UP*1.35,.17,.42,.3,"d3a265",6)
					if not town and p.z<=8:
						geo.tile(p*.93,.13,5.,.13,"b54436")
						geo.tile(p*.92+Vector3.UP*1.91,.31,1.06,.32,"ffcc74")
		if town:
			for j in 4:sc.part(self,"Pagoda" if j%2==0 else "Pavilion",Vector3(5*d,0,-15.-5*j),1.23)
		for j in 6:
			var p=Vector3(d*5.36,0,-9.+j*3.5)
			geo.post(p,1.04,.094,.081,"783e36")
			geo.post(p+Vector3.UP, .33,.18,.21,glow)
			geo.post(p+Vector3.UP*1.33,.13,.27,.034,stone)
	for b in X.obstacles(z,index):
		var center=R.world(X.C+b.get_center())
		var size=b.size*X.SCALE
		if not cave and category!="Ruínas":
			var m=MeshInstance3D.new()
			m.mesh=parts["TeaHouse" if town and center.z<1 else "Weaver" if town else "Bamboo"]
			m.material_override=sc.temples
			m.position=center
			m.rotation.y=-signf(center.x)*PI*.5
			m.scale=Vector3.ONE*(.74 if town else .61)
			m.set_meta("obstacle","TeaHouse")
			add_child(m)
			if not town:sc.part(self,"Pavilion",center,.87)
			walls.append(m)
		else:
			var block=Geo.new()
			block.tile(Vector3.ZERO,size.x,.87,size.y,stone)
			block.tile(Vector3.UP*.87,size.x,.05,size.y,glow)
			for j in 9:
				var q=Vector3((j/8.-.5)*size.x,.95,0)
				block.rock(q,Vector3(.47,.26+rng.randf()*.31,.39),stone)
			var m=block.build(self)
			m.material_override=sc.rocks
			m.position=center
			walls.append(m)
	if category=="Masmorra":
		for d in [-1,1]:
			for j in 5:
				var base=Vector3(7.42*d,0,j*4-8)
				geo.post(base,2.16,.46,.34,"261e32",7)
				geo.post(base+Vector3.UP*2.16,.21,.48,.61,"ac6844",7)
				for k in 4:geo.rock(base+Vector3(.17*cos(k*2.),2.49,.17*sin(k*2.)),Vector3(.16,.35+rng.randf()*.45,.16),glow)
		for k in 3:geo.ring(Vector3.UP*.04,1.97+.12*k,.045,glow,6)
	if category=="Cidade":
		for j in 22:
			geo.tile(Vector3(0,.017,j-10.5),2.71,.02,.96,"bca383" if j%2 else "ab947c")
		for d in [-1,1]:
			for k in 3:
				var stall=Vector3(d*6.,0,k*6-6)
				geo.tile(stall,1.18,.82,2.32,"743627")
				for j in 8:
					var p=stall+Vector3(0,0,j*.29-1.)
					geo.tile(p+Vector3.UP*1.97,1.84,.14,.29,"ffda94" if j%2 else ["9a3139","146863","3b547d"][z%3])
					geo.rock(p+Vector3.UP*.93,Vector3(.14,.15,.14),"ffc343" if d>0 else "adcf78")
				for side in [-1,1]:geo.post(stall+Vector3(0,0,1.09*side),2.,.06,.06,"782e1d",5)
	if arena:
		for r in [3.12,3.24,5.4,5.56]:geo.ring(Vector3.UP*.024,r,.042,glow,64)
		for i in 12:
			var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)
			geo.tri(v*3.32+Vector3.UP*.03,v.rotated(Vector3.UP,.14)*4.+Vector3.UP*.03,v*5.+Vector3.UP*.03,glow)
	elif not cave:
		for k in 4:
			var prev=Vector3(-8,4.4,-8+k*5.)
			for j in 16:
				var p=Vector3(j-7,4.4-sin((j+1)*PI/16)*1.2,prev.z)
				geo.beam(prev,p,.016,.016,"623337",4)
				if j%2:
					geo.post(p-Vector3.UP*.47,.43,.16,.16,"eb523a")
					geo.post(p-Vector3.UP*.38,.24,.17,.17,"ffce6c")
				prev=p
	for k in 3:
		var p=R.world(X.goal(z,index,k))
		var s=Geo.new()
		s.ring(Vector3.UP*.053,1.07,.052,glow,42)
		s.post(Vector3.ZERO,.17,.53,.49,"294254",8)
		s.post(Vector3.UP*.17,.05,.48,.44,"eab970",8)
		if k==2:
			s.tile(Vector3.UP*.23,1.02,.57,.65,"a84e28")
			for d in [-1,1]:s.tile(Vector3(.32*d,.22,0),.1,.62,.72,"ffd471")
			s.tile(Vector3.UP*.54,1.06,.071,.69,"ffd471")
		else:
			s.post(Vector3.UP*.22,.6,.13,.1,"b98043",6)
			s.rock(Vector3.UP*1.11,Vector3(.27,.45,.27),glow)
		var ob=s.build(self)
		ob.position=p
		seals.append(ob)
		if not cave and category!="Ruínas" and k<2:
			var npc=preload("res://warrior.gd").new()
			npc.make(self,false)
			npc.customize(k,(z+k)%3,z%6,(z+index+k)%6,k,1)
			npc.position=p+Vector3(-1.1 if p.x>0 else 1.1,0,0)
			npc.scale=Vector3.ONE*.65
			npc.resting=true
			guides.append(npc)
	var marker=Geo.new()
	marker.rock(Vector3.ZERO,Vector3(.16,.31,.16),"ffdf82")
	gem=marker.build(self)
	geo.ring(R.world(X.gate_pos(z,index))+Vector3.UP*.033,1.,.088,"7bdfed",32)
	geo.build(self).material_override=sc.rocks
func tick(o):
	var g=o.g
	var done=X.done(o.hero,z,index)
	sc.wind.hide()
	sc.hero_shadow.hide()
	sc.foe_shadow.hide()
	for npc in guides:npc.field_pose(g.time,0.,0.,0.,0.,0.,false,false,false,0.,false,false,0.,0)
	for i in 3:
		seals[i].visible=not done and i>=o.stage
		if i<2:seals[i].rotation.y=g.time*.97
	gem.visible=not done
	gem.position=seals[o.stage].position+Vector3.UP*(1.94+.095*sin(g.time*3.4))
	gem.rotation.y=g.time
	if o.avatars.has(o.local_id):sc.avoid(self,o.avatars[o.local_id].position,g.camera.position)
