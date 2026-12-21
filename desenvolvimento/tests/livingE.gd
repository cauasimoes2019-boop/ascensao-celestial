extends SceneTree
const L=preload("res://living.gd")
const F=preload("res://frontier.gd")
const X=preload("res://expedition.gd")
func hero():
	var p={"life":{"herb":4,"jade":{"pet":5,"pets":{5:[5,29,true]}},"pet":1},"qi":11,"cap":20,"coin":12,"ore":4,"spirit":{"wisdom":0,"essence":0}}
	L.init(p)
	return p
func _initialize():
	var world=L.new()
	var p=hero()
	for z in 10:
		for i in 7:
			assert(world.route(z,i).size()>0)
			for t in range(0,360,3):
				var pt=world.at(z,i,t)
				assert(not X.blocked(z,-1,pt),str([z,i,t,pt]))
				if i==0:assert(pt.distance_to(Vector2(5.5,5.2))<2.85)
	for n in 4:
		for i in [0,1,2,3,4,5,6]:
			var time=10+n*240
			var pt=world.at(0,i,time)
			assert(world.talk(p,0,i,0,time,pt+Vector2(8,8))=="")
			assert(world.talk(p,0,i,0,time,pt)!="",str(i))
			assert(world.talk(p,0,i,1,time,pt)=="")
	assert(p.living.mentor==0 and L.level(L.record(p.living,0,0))==3)
	assert(L.record(p.living,0,5)[0]<0)
	var visits=0
	for z in range(1,10):
		for epoch in 11:
			var k=L.kind(z,epoch)
			var spot=L.spot(z,epoch)
			assert(not X.blocked(z,-1,spot),str([z,k,spot]))
			for choice in 3:
				var h=hero()
				assert(L.resolve(h,z,-1,epoch,spot+Vector2(9,9),choice)=="")
				var note=L.resolve(h,z,-1,epoch,spot,choice)
				if choice==0 and k==4:
					assert(note=="")
					continue
				assert(note!="")
				if choice==0 and k in L.HUNT:
					assert(L.resolve(h,z,-1,epoch,spot,choice)=="")
					for j in (2 if k==5 else 1):
						L.victory(h,z,z+10*L.camp(z,epoch),{"elite":false,"round":0},epoch)
					assert(L.resolve(h,z,-1,epoch,spot,choice)!="")
					assert(L.tame(h,z,epoch)!="" and L.tame(h,z,epoch)=="")
					assert(h.life.jade.pet==5 and h.life.jade.pets[5][0]==5 and h.life.jade.pets[5][2])
				if choice==0 and k==3:
					assert(L.resolve(h,z,3,epoch,X.gate_pos(z,3),choice)=="")
					assert(L.resolve(h,z,3,epoch,X.goal(z,3,2),choice)!="")
				for j in 3:assert(L.resolve(h,z,-1,epoch,spot,j)=="")
				visits+=1
	var f=F.new()
	var b=f.area(191)
	var target={"zone":1,"site":9,"x":5.5,"y":5.2}
	for phase in [1,2,3]:
		b.hp=b.max*(4-phase)/3
		f.behaviour(191,b,10.,.05,target,1.7)
		assert(b.phase==phase)
	var a=f.area(41)
	assert(L.variant(41,a)==1)
	a.round=1
	assert(L.variant(41,a)==2)
	print("70 ROUTES, MEMORY, TAME, ",visits," EVENT CHOICES, BOSS PHASES PASS")
	quit()
