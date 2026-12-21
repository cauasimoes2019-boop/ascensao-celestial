extends Node3D
const A=preload("res://continent.gd")
const R=preload("res://rhythm.gd")
const Geo=preload("res://shapes.gd")
const TURF=["72966d","417b5b","74989b","8d807e","948a6a","553655","ae5849","dcac64","549d96","d3e3ef"]
const LEAVES=["f49d9a","58a669","379594","e26965","c4954b","a55dba","f5723e","dbae45","46ae95","effaff"]
const STONE=["42596a","335d58","5a7586","604957","756455","473452","784546","ac6846","3a747c","7f98ae"]
var outposts=preload("res://outposts.gd").new()
const X=preload("res://expedition.gd")
var grove
var climate=preload("res://climate.gd").new()
var sun=DirectionalLight3D.new()
var mantle_mesh
func height_at(p):
	var height=X.climb(z,X.C+Vector2(p.x,p.z)/X.SCALE)
	if height>0:return minf(4.34,height*5.31+.06)
	if grove:return grove.altitude(p)
	if z in [0,3,8]:return 0.
	var q=Vector2(absf(p.x),absf(p.z))
	var d=minf(minf(q.x,q.y),minf(absf(q.x-17.94),absf(q.y-13.12)))
	d=minf(d,absf(p.x-9.-1.32*sin(.24*p.z))-wide)
	var scale_factor=2.45 if z in [2,9] else 1.85 if z==7 else .95
	return scale_factor*smoothstep(1.6,5.75,d)*(.71+.32*sin(p.x*.57+p.z*.27)+.23*cos(p.z*.62))
var grass=ShaderMaterial.new()
var mobs=[]
var locals=[]
var cast=[]
var signal_ring
var escorts=[]
const L=preload("res://living.gd")
var cart
var beacon
var geo=Geo.new()
var rng=RandomNumberGenerator.new()
var z
var wide
var sc
func make(g,zone):
	g.add_child(self)
	z=zone
	rng.seed=671+z*139
	sc=g.scape
	wide=2.65 if z==8 else .62 if z==7 else 1.26
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.mesh.size=Vector2(92,82)
	floor_mesh.mesh.subdivide_width=151
	floor_mesh.mesh.subdivide_depth=135
	floor_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sun.shadow_enabled=g.path.data.quality>=1
	sun.directional_shadow_max_distance=[9.,12.,20.,30.][g.path.data.quality]
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if g.path.data.quality<=1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias=.045
	sun.shadow_normal_bias=.55
	sun.rotation_degrees=Vector3(-52,-37,0)
	add_child(sun)
	grass.shader=preload("res://art/continent.gdshader")
	grass.set_shader_parameter("zone",z)
	grass.set_shader_parameter("grass",Color(TURF[z]))
	grass.set_shader_parameter("soil",Color("b49582" if z in [0,3,4] else "d7bf94" if z!=9 else "96a9c2"))
	grass.set_shader_parameter("city",z in [0,3,4])
	grass.set_shader_parameter("width",wide)
	floor_mesh.material_override=grass
	add_child(floor_mesh)
	if z==1:
		grove=preload("res://grove.gd").new()
		grove.setup(self,g,floor_mesh)
	for i in (0 if grove else 68):
		var t=i*TAU/68
		var pos=Vector3(59*cos(t),-2,50*sin(t))
		var high=rng.randf_range(6,18)*(1.48 if z in [2,9] else .68 if z in [6,8] else 1.)
		if z==8 and pos.z<0:continue
		if z==7:high*=.43
		geo.rock(pos,Vector3(8,high,7),STONE[z])
		if z in [2,9]:geo.rock(pos+Vector3.UP*high*.78,Vector3(2.94,high*.27,2.62),"e2eff4")
	for i in 4:
		var dest=A.neighbor(z,i)
		var end=R.world(A.C+A.DIR[i]*X.HALF)
		if dest>=0:
			sc.part(self,"Arch",end*.98,1.14,i*PI*.5)
			geo.ring(end*.96+Vector3.UP*.032,1.25,.12,"fbd681",28)
		else:geo.rock(end*1.13,Vector3(4,5,4),STONE[z])
		var p=R.world(A.C+A.SITES[i])
		geo.ring(p+Vector3.UP*.035,1.15,.064,"f7ce78",32)
		for d in [-1,1]:
			lamp(p+Vector3(1.6*d,0,1.4))
			if i==0:
				for j in 3:
					if grove and j==1:continue
					sc.part(self,"Pavilion",p+Vector3(4*d,0,4.2*(j-1)),.78+.13*(j%2))
			elif i==1:
				sc.part(self,"Pagoda",p+Vector3(3.7*d,0,-3),.97)
			elif i==2:
				for j in 4:
					var b=p+Vector3(2.7*d,0,2.2*j-3)
					var h=rng.randf_range(.48,3.2)
					geo.post(b,h,.52,.44,STONE[z],6)
					geo.post(b+Vector3.UP*h,.12,.54,.54,"d5a755",6)
			else:
				for j in 5:geo.rock(p+Vector3(d*(2.6+j*.34),0,-j),Vector3(1.7,3+j*.45,1.88),STONE[z])
				for j in 4:geo.rock(p+Vector3(d*(1.3+j*.25),.6,-1.2),Vector3(.32,rng.randf_range(.66,1.7),.28),"77e2cf")
		if i==1:sc.part(self,"Arch",p+Vector3.BACK*3,.91)
		if i==3:geo.rock(p+Vector3(0,4,-1),Vector3(4.4,1.12,2.25),STONE[z])
	for y in [-13.12,0.,13.12]:
		var x=9.+1.32*sin(y*.24)
		var length=wide+1.2
		for j in 24:geo.tile(Vector3(x-length+(j+.5)*length/12.,.008,y),length/12.-.012,.046,2.44,"934f3c" if j%2 else "ae6544")
		for d in [-1,1]:
			geo.tile(Vector3(x,.52,y+1.19*d),2*length,.08,.11,"af4233")
			for j in 5:
				var b=Vector3(x-length+j*length*.5,0,y+1.19*d)
				geo.post(b,.62,.087,.08,"773235",6)
				geo.post(b+Vector3.UP*.62,.12,.11,.06,"ffcf6a",6)
	var falls=Vector3(8.,0,-25.5)
	for i in (0 if z in [5,7,8] else 9):geo.rock(falls+Vector3(i-4,0,-1.8),Vector3(2.,rng.randf_range(6,10),2.),STONE[z])
	if z not in [5,7,8]:sc.plane(self,falls+Vector3.UP*3,Vector2(2*wide,6),true)
	for i in (0 if z in [5,7,8] else 26):geo.rock(falls+Vector3(rng.randf_range(-wide,wide),.04,rng.randf_range(0,.7)),Vector3(.32,.21,.28),"b0ede6")
	for d in [-1,1]:
		for j in 6:
			lamp(Vector3(d*1.62,0,4.7+j*3.8))
			lamp(Vector3(d*1.62,0,-4.7-j*3.8))
		if z==3:
			for j in 5:sc.part(self,"Pagoda" if j==0 else "Pavilion",Vector3(d*5.9,0,-9.+4.6*j),.85)
		elif z in [2,4,5,9]:
			for j in 5:geo.rock(Vector3(5.4*d,height_at(Vector3(5.4*d,0,-10.+j*4.8)),-10.+j*4.8),Vector3(1.24,rng.randf_range(1,4),1.44),STONE[z])
	if z in [0,1,3]:sc.part(self,"Arch",Vector3(0,0,-5.6),.86)
	if grove:mantle_mesh=grove.pieces["Mantle"]
	else:
		climate.build(self,g)
		mantle_mesh=climate.pieces["Mantle"]
		if z in [2,9]:forest(g.path.data.low)
	outposts.build(self)
	market_stall()
	geo.build(self).material_override=sc.rocks
	geo=null
	for i in (5 if z else 0):
		var m=preload("res://spirits.gd").new()
		m.make(self,L.species(z,z+i*10),1,i==4)
		mobs.append(m)
	for i in 9:
		var a=preload("res://warrior.gd").new()
		a.make(self,false)
		a.customize(i%2,(z+i)%3,i%4,(z+i)%6,i%4,i%3)
		a.equip([0,3,1,4,2,5,7,5,5][i])
		a.contact.visible=not sun.shadow_enabled
		a.scale=Vector3.ONE*.56
		if i<5:locals.append(a)
		cast.append(a)
		a.hide()
		if i<7:
			var tag=Label3D.new()
			tag.text=L.NAME[i]+"  ·  "+L.ROLE[i]
			tag.position.y=3.7
			tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			tag.font_size=38
			tag.outline_size=9
			tag.modulate=Color("ffe7a4")
			tag.pixel_size=.007
			a.add_child(tag)
	var sig=Geo.new()
	sig.ring(Vector3.UP*.08,1.95,.07,"ffa673",54)
	for j in 6:
		var pt=Vector3(1.85,.25,0).rotated(Vector3.UP,TAU*j/6)
		sig.rock(pt,Vector3(.1,.22,.1),"ffd582")
	signal_ring=sig.build(self)
	for j in 2:
		var wolf=preload("res://spirits.gd").new()
		wolf.make(self,5,1,false)
		escorts.append(wolf)
		wolf.hide()
	var mark=Geo.new()
	mark.ring(Vector3.UP*.06,1.46,.09,"ffe29a",48)
	mark.rock(Vector3.UP*2.3,Vector3(.23,.45,.23),"ffd361")
	beacon=mark.build(self)
	var wagon=Geo.new()
	wagon.tile(Vector3(0,.34,0),1.04,.16,1.57,"6c3832")
	for d in [-1,1]:
		for e in [-1,1]:
			var axle=Vector3(.57*d,.32,e*.51)
			wagon.beam(axle,axle+Vector3.RIGHT*d*.11,.33,.33,"4d2e31",12)
			wagon.beam(axle,axle+Vector3.RIGHT*d*.13,.09,.09,"f5c673",8)
			wagon.post(Vector3(.46*d,.5,e*.7),1.2,.043,.043,"743529",6)
			wagon.tile(Vector3(.24*d,.5,e*.36),.45,.34,.66,"bc874c")
			wagon.tile(Vector3(.24*d,.5,e*.36),.07,.37,.69,"ffe08a")
	for j in 9:
		var x=(j-4)*.16
		wagon.tile(Vector3(x,1.7-.76*x*x,0),.17,.07,1.91,"c24832" if j%2 else "f1c477")
	cart=wagon.build(self)
	for j in 2:
		var wagon_copy=cart.duplicate()
		add_child(wagon_copy)
		wagon_copy.hide()
		caravan.append(wagon_copy)
	cart.set_meta("obstacle","Cart")
func lamp(p):
	geo.post(p,1.42,.064,.047,"643334",5)
	geo.post(p+Vector3.UP*1.34,.44,.18,.18,"fc7039",6)
	geo.post(p+Vector3.UP*1.43,.25,.19,.19,"ffce72",6)
	geo.post(p+Vector3.UP*1.78,.19,.29,.04,"264457",6)
func forest(low):
	var models=[]
	for i in 4:
		var tree=Geo.new()
		var leaf=LEAVES[z] if i%2==0 else ("e99b64" if z in [0,6,7] else "377767")
		tree.post(Vector3.ZERO,2.6,.2,.076,"573b39",6)
		for j in 6:
			var a=Vector3(1.03,0,0).rotated(Vector3.UP,j*2.4+i)
			var tip=a+Vector3.UP*(1.85+.24*j)
			if z in [2,9]:
				tree.post(Vector3.UP*(1.+.37*j),1.32,1.42-j*.18,0.,leaf,7)
			elif z==1 and i%2:
				tree.post(a*.6,tip.y,.066,.05,"719352",5)
				tree.rock(tip,Vector3(.64,.45,.58),leaf)
			else:
				tree.beam(Vector3.UP*1.3,tip,.09,.03,"573b39",5)
				tree.rock(tip,Vector3(1.14,.86,1.09),leaf)
		var m=tree.build(self)
		models.append(m.mesh)
		m.queue_free()
	for j in (124 if low else 262):
		var p=Vector3(rng.randf_range(-34,34),0,rng.randf_range(-27,27))
		if p.length()<8. or absf(p.x)<2.35 or absf(p.z)<2.35 or p.length()<5.4 or absf(p.x-9.-1.32*sin(p.z*.24))<wide+.6:continue
		if absf(absf(p.x)-18)<4.8 or (absf(absf(p.z)-13.12)<1.5 and absf(p.x)<20):continue
		if z in [0,3] and absf(p.x)<8 and absf(p.z)<12:continue
		p.y=height_at(p)-.035
		if j%3==0 or z==7 or (z==6 and j%2):
			geo.rock(p,Vector3(.57,.54,.61)*rng.randf_range(.3,1.8),STONE[z])
		else:
			var tree=MeshInstance3D.new()
			tree.mesh=models[j%4]
			tree.material_override=sc.rocks
			tree.position=p
			tree.rotation.y=j*2.4
			tree.scale=Vector3.ONE*rng.randf_range(.54,1.43)
			tree.set_meta("obstacle","Tree")
			tree.visibility_range_end=16 if low else 27
			add_child(tree)
		for k in 5:
			var b=p+Vector3(sin(k*2.4),0,cos(k*2.4))*.7
			geo.tri(b,b+Vector3(.12,.37,.1),b+Vector3(.17,0,0),LEAVES[z])
func tick(o):
	var g=o.g
	var t=g.time
	grass.set_shader_parameter("dusk",sc.dusk)
	if not o.avatars.has(o.local_id):return
	var a=o.avatars[o.local_id]
	if o.hero.has("journeys"):outposts.tick(o,a)
	sun.rotation_degrees=Vector3(-54.+sc.dusk*21.,-37.+sc.dusk*65.,0.)
	if grove:
		sc.env.fog_depth_end=55.
		sc.env.fog_light_color=Color("ffd3bb").lerp(Color("374c75"),sc.dusk)
		grove.tick(o,a)
	else:climate.tick(self,o,a)
	sc.avoid(self,a.position,g.camera.position)
	sc.wind.position=a.position+Vector3(-2,4,-1)
	a.contact.visible=not sun.shadow_enabled
	sc.follow_shadow(sc.hero_shadow,a)
	if sun.shadow_enabled:sc.hero_shadow.hide()
	sc.hero_shadow.position.y+=height_at(a.position)
	if is_instance_valid(o.enemy):
		sc.follow_shadow(sc.foe_shadow,o.enemy)
		if sun.shadow_enabled:sc.foe_shadow.hide()
		sc.foe_shadow.position.y+=height_at(o.enemy.position)
	if not o.pulse.size():return
	var n=o.compass.news
	var event=L.kind(z,n.epoch)
	signal_ring.position=R.world(L.spot(z,n.epoch))
	signal_ring.position.y=height_at(signal_ring.position)
	signal_ring.rotation.y=t*.36
	signal_ring.visible=signal_ring.position.distance_squared_to(a.position)<484.
	show_event(event,t)
	for i in cast.size():
		var npc=cast[i]
		if i>=7 and event not in [0,1,5,6,8]:
			npc.hide()
			continue
		var idx=mini(i,6)
		var pt=n.town.at(z,idx,n.clock)
		var delta=pt-n.town.at(z,idx,n.clock-.12)
		if i>=7:
			var offset=Vector2.from_angle(t*.66+PI*i)
			pt=L.spot(z,n.epoch)+offset*1.6
			delta=-offset
		elif i in [5,6] and event in [0,1,6]:
			delta=L.spot(z,n.epoch)-pt
		npc.position=R.world(pt)
		npc.position.y=height_at(npc.position)
		npc.visible=npc.position.distance_squared_to(a.position)<196.
		if npc.visible:
			if delta.length()>.001:npc.rotation.y=atan2(delta.x,delta.y)
			npc.resting=n.night() and i in [0,1,4]
			npc.skin.set_shader_parameter("dusk",sc.dusk)
			npc.eyes.set_shader_parameter("dusk",sc.dusk)
			var train=(i==0 and not n.night()) or i>=7
			npc.field_pose(t,0. if npc.resting or i>=7 else minf(.82,delta.length()*6.),maxf(0.,.41-fposmod(t+i,1.6)) if train else 0.,0.,.4 if i==2 and n.night() else 0.,0.,false,false,false,0.,false,false,0.,int(t/1.6)%3)
	if o.field.size()>=7:
		var lead=o.field[5]
		for j in escorts.size():
			var pet=escorts[j]
			pet.position=R.world(Vector2(lead[0],lead[1])+Vector2.from_angle(j*PI+t*.93)*1.1)
			pet.position.y=height_at(pet.position)
			pet.visible=lead[2]>0 and pet.position.distance_squared_to(a.position)<196.
			if pet.visible:pet.animate(t)
	if o.field.size()<2:return
	beacon.position=R.world(A.C+A.SITES[A.event(z,int(o.field[0]/A.CYCLE))])
	beacon.rotation.y=t
	cart.position=beacon.position+Vector3(-1.85,0,0)
	delivery(o,n)
	for i in mobs.size():
		if o.field.size()<7:break
		var mob=mobs[i]
		var info=o.field[i+2]
		mob.position=R.world(Vector2(info[0],info[1]))
		mob.position.y=height_at(mob.position)
		mob.visible=i!=int(o.field[1]) and info[2]>0 and mob.position.distance_squared_to(a.position)<361
		if mob.visible:
			mob.scale=Vector3.ONE*(1.78 if info[3] else 1.38)
			mob.animate(t)

func _exit_tree():
	if is_instance_valid(sc) and sc.env:
		sc.env.fog_depth_end=55.
		sc.env.fog_light_color=Color("ffd3bb").lerp(Color("374c75"),sc.dusk)

var omen
var last_event=-1
func show_event(k,t):
	if k!=last_event:
		last_event=k
		if is_instance_valid(omen):omen.queue_free()
		var art=Geo.new()
		match k:
			0,3:
				for j in 28:
					var r=Vector3(cos(j*TAU/28),sin(j*TAU/28),0)
					var pt=Vector3.UP*1.55+r*1.44
					art.rock(pt,Vector3(.21,.22,.15),"ff6252" if k==0 else "76dcff")
					if j%4==0:art.beam(pt,pt+r*.62,.13,.01,"ffde99")
			1,5,6:
				for d in [-1,1]:
					var foot=Vector3(1.75*d,0,-.5)
					art.beam(foot,foot+Vector3.UP*3.4,.06,.04,"865034")
					art.tile(foot+Vector3.UP*3.16,1.18,.07,.1,"ffc474")
					art.tile(foot+Vector3.UP*2.35,.94,1.48,.08,"a42c43" if d<0 or k==1 else "325e81")
					art.rock(foot+Vector3.UP*2.35,Vector3(.28,.48,.12),"ffdb8a")
			2,4,9:
				art.tile(Vector3.UP*.4,1.35,.78,.83,"793932")
				art.tile(Vector3.UP*.8,1.48,.12,.95,"ffc270")
				for d in [-1,1]:art.tile(Vector3(d*.47,.4,0),.11,.84,.9,"eaa451")
				art.rock(Vector3.UP*1.32,Vector3(.26,.44,.26),"81ffcf")
			7:
				for j in 4:
					var pt=Vector3(1.6,0,0).rotated(Vector3.UP,PI*.5*j)
					var last=pt
					for n in range(1,8):
						var end=pt+Vector3(.28*(-1 if n%2 else 1),.65*n,0)
						art.beam(last,end,.055,.025,"a0eaff")
						last=end
			8,10:
				for j in 9:
					var pt=Vector3(1.55,.8,0).rotated(Vector3.UP,TAU*j/9)
					art.rock(pt,Vector3(.13,.44,.14),"a4efff" if k==8 else "ff895e")
		omen=art.build(self)
		var tag=Label3D.new()
		tag.text=L.EVENTS[k]
		tag.position.y=3.9
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size=.009
		tag.font_size=38
		tag.modulate=Color("ffdc88")
		omen.add_child(tag)
	omen.position=signal_ring.position
	omen.visible=signal_ring.visible
	if k in [7,8,10]:omen.rotation.y=t*.61
	if k==7:omen.scale.y=1.+.2*sin(t*15.)

var caravan=[]
func delivery(o,n):
	var cargo=o.hero.get("guild",{}).get("cargo",[])
	for j in caravan.size():
		var wagon=caravan[j]
		wagon.hide()
		if cargo.size()!=4:continue
		var left=cargo[1]-n.clock
		if (z!=cargo[3] or left<23.) and (z!=cargo[0] or left>22.):continue
		var line=n.town.route(z,1)
		var end=line.size()-1
		var outbound=z==cargo[3]
		var progress=(45.-left)/22. if outbound else left/22.
		var cursor=clampf(progress*end+(1 if not outbound else -1)*j*3.,0.,end)
		var k=mini(end-1,int(cursor))
		var pt=line[k].lerp(line[k+1],cursor-k)
		var dir=(line[k+1]-line[k]).normalized()*(1 if outbound else -1)
		wagon.position=R.world(A.C+pt+Vector2(0,1.7+j*.18))
		wagon.position.y=height_at(wagon.position)
		wagon.rotation.y=atan2(dir.x,dir.y)
		wagon.visible=j==0 or (cursor>0. and cursor<end)
func market_stall():
	var b=Geo.new()
	var accent=["b63040","238270","2a6898","b64b31","6f468b","8d3236","cc652b","8d4b26","337f9c","495996"][z]
	for x in [-1.,1.]:
		for d in [-.45,.45]:
			b.beam(Vector3(x,0,d),Vector3(x,1.88,d),.05,.045,"723e2c")
			b.post(Vector3(x,1.68,d),.11,.075,.075,"efca77")
	b.tile(Vector3(0,.34,.06),2.1,.65,.91,"7e4934")
	b.tile(Vector3(0,.68,.06),2.23,.09,1.03,"ce9051")
	for j in 9:
		var x=(j-4)*.26
		var hue=accent if j%2==0 else "ffe4a5"
		b.tile(Vector3(x,1.88,0),.261,.09,1.32,hue)
		b.tile(Vector3(x,1.74,.63),.26,.23,.05,hue)
		b.rock(Vector3(x,.82,.23),Vector3(.098,.11,.1),["73ce83","ffc159","ed6546"][j%3])
	for x in [-.71,.71]:
		b.post(Vector3(x,.72,-.15),.27,.17,.11,"5cc1ba")
		b.post(Vector3(x,1.,-.15),.08,.09,.09,"e7c482")
	var model=b.build(self)
	model.position=R.world(preload("res://guilds.gd").STALL)+Vector3(-.96,0,-.52)
	model.position.y=height_at(model.position)
	model.rotation.y=.96
	var tag=Label3D.new()
	tag.text="Loja  ·  Pavilhão"
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate=Color("ffda85")
	tag.position.y=2.22
	tag.pixel_size=.006
	tag.font_size=39
	model.add_child(tag)
