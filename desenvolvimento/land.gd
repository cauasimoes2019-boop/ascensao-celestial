extends Node3D
const Valley=preload("res://valley.gd")
const NAMES=["Lótus","Cristal","Raposa","Mercador","Pavilhão","Portal","Guardião","Fonte","Lótus","Cristal","Lótus","Fera","Mestre"]
const POINTS=[Vector2(-2,-2),Vector2(5,-4),Vector2(-7,3),Vector2(6,4),Vector2(-8,-7),Vector2(0,-12),Vector2(10,-9),Vector2(0,7),Vector2(4,9),Vector2(-9,9),Vector2(-10,-1),Vector2(10,0),Vector2(2,-5)]
var spots=[]
var who=-1
var pos=Vector2.ZERO
var idx=-1
var guide
var pet
func enter(g,i):
	pos=Vector2.ZERO
	who=-1
	if idx==i: return
	idx=i
	for n in get_children(): n.queue_free()
	spots.clear()
	var geo=Valley.new()
	geo.rng.seed=144+i
	var grass=["4c907a","b87f5b","527692","7367a3","736457","512a48","913c3f","d4a266","217a98","aec7c3"][i]
	var light=["7bb786","d69b6d","7bb5c3","b699c8","baa988","a54155","ed926e","f3cf8d","73ddd3","eafdef"][i]
	var accent=["83fbd6","ffbc56","76ddff","ffd58c","fecc83","ff5a41","ffccb0","75416a","77faff","ffcc62"][i]
	geo.post(Vector3(0,-4,0),3.95,10,16,"344754",48)
	geo.post(Vector3(0,-.08,0),.08,16,16,grass,48)
	for j in 220:
		var pt=Vector3(geo.rng.randf_range(-15,15),.015,geo.rng.randf_range(-15,15))
		if pt.length()>15: continue
		var t=geo.rng.randf_range(.1,.48)
		geo.tri(pt,pt+Vector3(.07,t,.08),pt+Vector3(.18,0,.03),light,false)
	for a in 28:
		var p=Vector3.FORWARD.rotated(Vector3.UP,TAU*a/28)*15.3
		if p.z>9: continue
		if a%4==0 or i==1 and a%2==0: geo.tower(p,1.15,1+(a+i)%3,false)
		elif i==0 or i==3: geo.sakura(p,.78,1)
		else: geo.rock(p,Vector3(1.75,3.8,1.75),light)
	for k in 15:
		var center=Vector3.FORWARD.rotated(Vector3.UP,TAU*k/15)*12.8
		if i==6:
			geo.sakura(center,.55,1)
		if i==7:
			geo.post(center,1.4+k%4,.8,.1,"ca8954",5)
		if i==8:
			geo.ring(center,.3,.12,accent,24)
			geo.rock(center+Vector3.UP*.72,Vector3(.4,.9,.55),light)
		if i==9:
			geo.rock(center+Vector3.UP*(4+k%4),Vector3(1.2,1.9,1.2),"b6deec")
			geo.ring(center+Vector3.UP*(4+k%4),1.4,.06,accent,36)
		if i==1:
			geo.lamp(center)
		if i==2:
			geo.rock(center+Vector3.UP*(2.3+k%3),Vector3(.47,1.15,.47),accent)
		if i==3:
			geo.post(center,2.5,.23,.18,"544573")
			geo.post(center+Vector3.UP*2.5,.2,.4,.39,accent)
			geo.rock(center+Vector3.UP*3.19,Vector3(.3,.74,.3),accent)
		if i==0:
			for a in range(3):
				var base=center+Vector3(.37*a,0,.18*a)
				geo.post(base,1.7+.4*a,.075,.061,"246858")
				for b in 3:
					var tip=base+Vector3.UP*(.67+b*.42+.3*a)
					geo.beam(tip,tip+Vector3(.5*(-1 if b%2 else 1),.47,.22),.14,.01,"a0d56c")
	for j in POINTS.size():
		var target=vec(j)
		var b=target.normalized()
		for k in range(1,int(target.length())):
			geo.post(b*k+Vector3.UP*.022,.018,.51,.51,("97a0a7" if k%2 else "adb3b6") if i in [1,3] else ("b3ac90" if k%2 else "c6b997"),7)
		geo.ring(target+Vector3.UP*.06,.82,.048,accent,28)
		if j==12:continue
		var z=Valley.new()
		match j:
			0,8,10:
				for a in 8:
					var d=Vector3.RIGHT.rotated(Vector3.UP,a*PI/4)
					z.beam(Vector3.UP*.16,d*.42+Vector3.UP*.6,.135,.01,"ff8ca4" if a%2 else "fff4c1")
				z.rock(Vector3.UP*.56,Vector3.ONE*.18,"ffd253")
			1,9:
				for a in [-1,0,1]:
					z.rock(Vector3(.27*a,.39,0),Vector3(.26,.88-abs(a)*.28,.3),"70fbe2")
			2,11: fox(z,"eb7843" if j==2 else "443651",1 if j==2 else 1.6)
			3,4,5:
				z.ring(Vector3.UP*.076,.96,.038,accent,26)
			6:
				z.post(Vector3.ZERO,2,.29,.18,"643549",6)
				z.rock(Vector3.UP*2,Vector3.ONE*.51,"f65e55")
			7:
				z.post(Vector3.ZERO,.29,1,1,"9bdae6",20)
				z.ring(Vector3.UP*.3,.88,.13,"ffe8ac")
		var item=z.build(self)
		item.position=target
		spots.append(item)
	geo.build(self)
	var companion=Valley.new()
	var js=g.jade.s
	var kind=js.pet
	var tone="ffb24b"
	if kind>=0:
		var info=js.pets[kind]
		tone="ffda54" if info[2] else g.dao.TINT[kind%6]
		if info[1]>=10 or kind in [3,4,8,10]:
			for side in [-1,1]:
				companion.beam(Vector3.UP*.5,Vector3(side*.84,1.,-.25),.18,.02,tone,5)
		if kind%2==0:
			for side in [-1,1]:companion.beam(Vector3(.17*side,.8,.2),Vector3(.28*side,1.42,.2),.06,.01,"ffdf96",5)
	fox(companion,tone,.76)
	pet=companion.build(self)
	g.scape.dress(self,i)
	guide=preload("res://warrior.gd").new()
	guide.make(self,false)
	guide.customize(i%2,i%3,i%4,i%6,i%4,0)
	guide.equip(i%6)
	guide.position=vec(12)
	spots.append(guide)
	var gate=preload("res://art/portao.glb").instantiate()
	add_child(gate)
	gate.position=vec(5)
	gate.rotation.y=atan2(-gate.position.x,-gate.position.z)
	if i==4:gate.rotation.z=.21
func fox(z,c,s):
	z.rock(Vector3(0,.46,0)*s,Vector3(.41,.38,.48)*s,c)
	z.rock(Vector3(0,.85,.26)*s,Vector3(.48,.37,.33)*s,c)
	for d in [-1,1]:
		z.beam(Vector3(.26*d,1,.22)*s,Vector3(.37*d,1.47,.14)*s,.175*s,0,c,4)
		z.rock(Vector3(.16*d,.91,.52)*s,Vector3(.052,.075,.05)*s,"212432")
		z.post(Vector3(.22*d,0,.18)*s,.38,.08*s,.12*s,"412937")
	z.beam(Vector3(0,.37,-.28)*s,Vector3(.4,1.07,-.68)*s,.18*s,.25*s,c)
	z.rock(Vector3(.43,1.16,-.72)*s,Vector3(.22,.26,.25)*s,"ffe9bd")
func vec(j):
	var p=POINTS[j].rotated(idx*.47)
	if idx==1: p=Vector2(roundf(p.x/2)*2,roundf(p.y/2)*2)
	if idx==2: p=Vector2(p.y,-p.x)
	if idx==3: p.x=-p.x
	return Vector3(p.x,0,p.y)
func key(j):
	return "%d_%d"%[idx,j]
func tick(g,dt):
	var a=g.stick
	var keys=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if keys.length()>0: a=keys
	a=a.rotated(-g.yaw)
	pos=(pos+a*dt*(6.9 if g.level>=5 else 4.5)).limit_length(13.8)
	for obstacle in [3,4,6]:
		var center=vec(obstacle)
		var diff=pos-Vector2(center.x,center.z)
		var limit=1.03 if obstacle!=6 else .5
		if diff.length()<limit: pos+=diff.normalized()*(limit-diff.length())
	var v=Vector3(pos.x,0,pos.y)
	g.hero.position=v+Vector3.UP*(.52+.07*sin(g.time*2.) if g.level>=5 else 0.0)
	if a.length()>.08: g.hero.rotation.y=lerp_angle(g.hero.rotation.y,atan2(a.x,a.y),minf(1,dt*15))
	g.hero.pose(g.time,0. if g.level>=5 else a.length(),0,0,0)
	g.camera.fov=54
	var dir=Vector3(sin(g.yaw),0,cos(g.yaw))
	var reach=clampf(14.38-v.dot(dir),1.55,6.15)
	g.camera.position=v+dir*reach+Vector3.UP*(5.2+(6.15-reach)*.23)
	g.camera.look_at(v+Vector3(-sin(g.yaw)*1.62,.27,-cos(g.yaw)*1.62))
	if g.jade.s.pet>=0:pet.scale=Vector3.ONE*(.8+.025*g.jade.s.pets[g.jade.s.pet][1])
	guide.pose(g.time,0.,0.,0.,0.)
	guide.rotation.y=atan2(v.x-guide.position.x,v.z-guide.position.z)
	pet.visible=g.path.data.pet>0
	pet.position=v+Vector3(-.94,.08*abs(sin(g.time*5)),.75)
	var best=2.35
	who=-1
	for j in spots.size():
		var dist=vec(j).distance_to(v)
		spots[j].visible=g.path.data.claimed.get(key(j),0)<=g.path.now()
		if spots[j].visible and dist<best:
			who=j
			best=dist
func use(g):
	if who<0: return
	var j=who
	var d=g.path.data
	if d.claimed.get(key(j),0)>g.path.now(): return
	match j:
		0,8,10,1,9:
			var herb=j in [0,8,10]
			if herb: d.herb+=2+idx
			else: d.ore+=1+idx
			g.path.say(("Ervas   +%d"%(2+idx)) if herb else ("Minério   +%d"%(1+idx)))
			if herb:
				d.collected+=2+idx
				g.dao.gather()
				g.jade.gather()
				if idx==4:
					g.jade.train(g.jade.s.book)
					g.path.say("Herança • domínio do manual +1")
			d.claimed[key(j)]=g.path.now()+45
			who=-1
		2:
			if d.pet==0:
				d.pet=1
				g.path.say("Raposa do crepúsculo   •   Novo vínculo")
			else: g.path.activity("pet")
		3: g.change("workshop")
		4: g.change("sect")
		5: g.change("map")
		6: g.start_solo()
		7: g.path.go("sanctuary")
		11: g.start_solo(true)
		12:
			g.jade.act("p1")
			g.jade.pick=idx
	g.save_progress()
