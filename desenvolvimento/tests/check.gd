extends Node
func run(g,mode):
	if mode=="eight":
		eight(g)
		return
	if mode=="plaza":
		check_plaza(g)
		return
	if mode=="seven":
		seven(g)
		return
	if mode=="six":
		six(g)
		return
	if mode=="dao":
		g.path.data.sun=1
		for page in ["ceremony","roots","sanctuary","training","threshold","stats","books","arts","bag","practice","rite","ascended","world","retreat"]:
			if page=="roots":g.dao.reveal()
			if page=="practice":g.dao.practice=3
			if page=="rite":
				g.level=5
				g.path.data.stage=8
				g.qi=g.path.cap()
			if page=="ascended":g.dao.finish()
			if page=="world":g.land.enter(g,0)
			if page=="retreat":g.path.data.retreat=g.path.now()-35
			g.change(page)
			await get_tree().create_timer(.29).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("../dao-"+page+".png")
		get_tree().quit()
		return
	if mode in ["film","gallery","shots"]:g.dao.reveal()
	if mode=="film":
		film(g)
		return
	if mode in ["host","client","duo1","duo2","raid1","raid2","friend1","friend2"]:
		network(g,mode)
	elif mode in ["fetch","reload","damaged","public","panel"]:
		var tester=load("res://tests/update.gd").new()
		add_child(tester)
		tester.run(g,mode)
	elif mode=="gallery":
		for name in ["choose","breath","looks","zoom","evening","village","world","fight"]:
			g.path.data.sun=1 if name not in ["evening","village"] else 2
			match name:
				"zoom":g.view_zoom()
				"looks":
					g.path.data.look=[1,2,2,4,1,1]
					g.dress()
					g.change("looks")
				"evening": g.menu()
				"village":
					g.path.data.map=1
					g.path.go("world")
				"world":
					g.path.data.map=0
					g.path.go("world")
				"fight":g.start_solo()
				_:g.path.go(name)
			await get_tree().create_timer(.4).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("../aur-"+name+".png")
		get_tree().quit()
	elif mode=="shots":
		await get_tree().create_timer(.35).timeout
		for page in ["choose","sanctuary","breath","forms","arms","world","workshop","stats","online","sect","map","arena","fight","quest","retreat"]:
			if page=="fight": g.start_solo()
			else: g.path.go(page)
			await get_tree().create_timer(.28).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("../view-"+page+".png")
		get_tree().quit()
	elif mode=="full":
		integration(g)
	elif mode=="touch": touches(g)

func network(g,mode):
	g.automated=true
	var remote=mode not in ["host","client"]
	g.choice=4 if mode in ["host","duo1","raid1","friend1"] else 5
	if remote:
		g.online.connect_server("ws://127.0.0.1:8855")
		while g.online.name_tag.is_empty(): await get_tree().process_frame
		if mode.begins_with("raid"): g.online.enqueue("raid")
		elif mode.begins_with("friend"): g.online.enqueue("friend","12345")
		else: g.online.enqueue("rank")
	else:
		g.address="127.0.0.1"
		g.open_room(mode=="host")
	for round_no in (1 if remote else 2):
		while g.scene!="fight": await get_tree().process_frame
		print("DUEL ",round_no," ",g.sim.fighters[0].kind," ",g.sim.fighters[1].kind)
		while g.scene=="fight":
			var a=g.sim.fighters[g.seat]
			var b=g.sim.fighters[1-g.seat]
			g.stick=(b.p-a.p).normalized() if a.p.distance_to(b.p)>1.45 else Vector2.ZERO
			if g.seat==round_no: g.buttons=5 if a.spin<=0 else 1
			if mode.begins_with("raid") and b.warning>0 and b.warning<.26: g.buttons=8
			await get_tree().physics_frame
		print("RESULT ",g.sim.ended," ",g.sim.fighters[0].hp," ",g.sim.fighters[1].hp)
		assert(g.sim.ended==round_no)
		if not remote and round_no==0: g.replay()
	if remote:
		assert(g.path.data.coin==10)
		if mode.begins_with("raid"):assert(g.online.hero.coin==35)
	print("NET PASS ",mode," ",g.online.score)
	await get_tree().create_timer(.35).timeout
	g.menu()
	get_tree().quit()

func tap(g,id):
	await RenderingServer.frame_post_draw
	for item in g.hud.zones:
		if item[1]==id:
			g.hud.touch(9,item[0].get_center(),true)
			g.hud.touch(9,item[0].get_center(),false)
			return
	assert(false,id)
func touches(g):
	await tap(g,"go/looks")
	for i in 6: await tap(g,"pick+"+str(i))
	assert(g.path.data.look==[1,1,1,1,1,1] and g.hero.locks[1].visible)
	await tap(g,"zoom")
	assert(g.zoom)
	g.hud.touch(62,Vector2(839,427),true)
	g.hud.drag(62,Vector2(932,427))
	g.hud.touch(62,Vector2(932,427),false)
	assert(g.preview_turn>.45)
	await tap(g,"back")
	await tap(g,"go/settings")
	await tap(g,"day")
	assert(g.path.data.sun==1)
	await tap(g,"back")
	await tap(g,"go/world")
	g.hud.touch(60,Vector2(875,364),true)
	g.hud.drag(60,Vector2(998,364))
	g.hud.touch(60,Vector2(998,364),false)
	assert(abs(g.yaw)>.7)
	await tap(g,"back")
	print("APPEARANCE + ROTATION PASS")
	await tap(g,"go/sanctuary")
	assert(g.scene=="ceremony")
	await tap(g,"dao/stone")
	assert(g.scene=="roots" and g.dao.s.seen)
	await tap(g,"go/sanctuary")
	for id in ["training","books","bag","log","arts","stats","threshold","roots"]:
		await tap(g,"go/"+id)
		assert(g.scene==id)
		if id=="arts":
			await tap(g,"dao/branch")
			await tap(g,"dao/chooseart/9")
			assert(g.dao.selected==9)
		if id=="training":
			await tap(g,"dao/practice/3")
			assert(g.scene=="practice")
			for k in 3:
				await get_tree().create_timer(.21).timeout
				await tap(g,"dao/mark/"+str(g.dao.marks.find(k)))
			assert(g.dao.s.stats[3]==1)
			await tap(g,"go/training")
		await tap(g,"go/sanctuary")
	await tap(g,"go/breath")
	assert(g.scene=="breath" and not g.rival.visible)
	await tap(g,"go/sanctuary")
	await tap(g,"go/retreat")
	g.path.data.retreat-=200
	await tap(g,"release")
	assert(g.qi==100)
	await tap(g,"go/rite")
	for i in 2:
		g.path.elapsed=1.63
		g.path.pulse=0
		await tap(g,"tap")
	assert(g.scene=="ascended")
	await tap(g,"go/sanctuary")
	await tap(g,"back")
	await tap(g,"go/arms")
	for i in 6: await tap(g,"weapon"+str(i))
	assert(g.choice==5)
	await tap(g,"back")
	await tap(g,"go/arena")
	await tap(g,"solo")
	await RenderingServer.frame_post_draw
	g.hud.touch(1,Vector2(172,g.hud.h-216),true)
	g.hud.touch(2,Vector2(g.hud.w-152,g.hud.h-141),true)
	assert(g.stick.y<-.9 and g.hud.held==1)
	print("TOUCH PASS ",g.hud.size)
	await get_tree().create_timer(.9).timeout
	get_tree().quit()
func integration(g):
	var p=g.path
	var d=p.data
	var a=g.dao
	var counts=[0,0,0,0,0,0,0]
	for i in 10000:counts[a.band(i)]+=1
	assert(counts==[3500,2800,2000,1200,400,90,10])
	for i in 2000:
		var b=a.birth()
		assert(b.elements.size()==[5,4,3,2,1,2,5][b.kind])
		assert(not b.seen and not b.awake)
	var first=a.s.duplicate(true)
	p.go("sanctuary")
	assert(g.scene=="ceremony")
	a.receive("stone")
	a.reveal()
	assert(first.elements==a.s.elements and first.kind==a.s.kind)
	print("BIRTH PASS")
	p.go("breath")
	for i in 60: p.tick(.15)
	assert(g.qi>10 and g.wave==1)
	for i in 89:
		p.go("retreat")
		d.retreat-=3000
		p.activity("release")
		assert(g.qi==p.cap())
		if d.stage==8:
			p.go("rite")
			assert(g.scene=="threshold")
			for j in 4:
				a.receive("practice/"+str(j))
				for cycle in 3:
					if j!=0:
						p.flash=0
						a.mark(a.target if j==1 else a.marks.find(cycle if j==3 else 0))
						continue
					p.flow=.65
					p.pulse=0.
					p.tap()
				if j==1:p.activity("insight")
			while a.channels()<a.demand():
				p.activity("path"+str(d.paths.find(d.paths.min())))
			if i==8:
				p.go("rite")
				for k in 3:p.tap()
				assert(g.scene=="threshold" and a.remaining()>0 and g.qi==p.cap())
				a.s.hurt=p.now()-1
		p.go("rite")
		assert(g.scene=="rite")
		for k in p.need():
			p.pulse=0
			p.flow=.65
			p.tap()
		assert(g.scene=="ascended")
	assert(p.peak() and g.wave==1 and d.wins==0)
	for j in 4:
		p.activity("travel"+str(j))
		g.land.tick(g,.05)
		for i in [0,1,2,8,9,10]:
			g.land.who=i
			g.land.use(g)
		await get_tree().process_frame
	assert(d.pet>0 and d.ore==20)
	p.activity("brew")
	p.activity("elixir")
	var before=d.paths[0]
	p.activity("path0")
	p.activity("sect2")
	p.activity("donate")
	p.activity("forge")
	assert(d.paths[0]==mini(5,before+1) and d.gear==1 and d.merit==10)
	assert(a.s.awake and a.s.fruit>=9 and a.s.stats.min()>=9)
	a.receive("purify")
	a.receive("rebuild")
	a.receive("manual/5")
	assert(a.s.refine==1 and a.s.rebuilt and a.s.book==5)
	var old=a.s.elements
	for i in 6:
		a.s.elements=a.MIX[i].duplicate()
		a.receive("chooseart/"+str(6+i))
		a.receive("art")
		assert(a.s.art==6+i)
	a.s.elements=old
	print("89 ADVANCES WITHOUT COMBAT + FUSION PASS")
	var q=g.qi
	for arm in 6:
		g.choice=arm
		g.start_solo()
		for f in 1300:
			g.sim.intent[0]=(g.sim.fighters[1].p-g.sim.fighters[0].p).normalized()
			g.sim.pressed[0]=5
			g.sim.step(1.0/60)
			if g.sim.ended>=0: break
		g._process(.01)
		assert(g.sim.ended==0 and g.qi==q and g.level==9)
		g.menu()
	assert(d.wins==6)
	print("CAMPAIGN PASS")
	await get_tree().create_timer(.9).timeout
	get_tree().quit()

func film(g):
	for i in 264:
		match i:
			0:g.menu()
			42:
				g.path.data.look=[1,2,2,4,1,1]
				g.dress()
				g.change("looks")
				g.view_zoom()
			75:
				g.path.data.sun=2
				g.path.data.map=1
				g.path.go("world")
			115:
				g.path.data.sun=1
				g.path.data.map=0
				g.path.go("world")
			148:
				g.menu()
				g.path.data.look=[0,0,0,0,0,0]
				g.dress()
				g.automated=true
				g.wave=5
				g.start_solo()
			206:
				g.menu()
				g.path.go("breath")
		if i<42:g.preview_turn=-.5+.021*i
		if i>=42 and i<75:g.preview_turn=.36*sin((i-42)*.17)
		if i>=75 and i<148:
			g.stick=Vector2(.34,-.61)
			g.yaw+=.013
		if i>=148 and i<206:
			var a=g.sim.fighters[0]
			var b=g.sim.fighters[1]
			g.stick=(b.p-a.p).normalized() if a.p.distance_to(b.p)>1.74 else Vector2.ZERO
			if i>=163:g.buttons=1 if i!=179 else 4
		if i==239:g.path.tap()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("../reel/%04d.jpg"%i,.96)
	get_tree().quit()

func six(g):
	var j=g.jade
	var d=g.path.data
	await tap(g,"j/p0")
	for i in 7:
		await tap(g,"j/p"+str(i))
		await RenderingServer.frame_post_draw
		assert(j.page==i)
		g.get_viewport().get_texture().get_image().save_png("../panel%d.png"%i)
	d.herb=200
	d.coin=200
	g.level=9
	g.path.activity("sect1")
	d.merit=200
	j.s.trials=5
	d.ore=50
	for r in 5:j.act("mission")
	j.s.rep[0]=20
	for r in 5:j.act("promote")
	assert(j.s.rank==5)
	j.pick=0
	for i in 4:j.act("gift")
	j.act("mentor")
	assert(j.s.mentor==0)
	for i in 60:
		j.pick=i
		j.act("equip")
		assert(j.title(i).length()>0 and j.grade(i)<=6)
		assert(i in j.s.skills or i in [j.s.ult,j.s.step,j.s.book])
	for i in 6:
		g.path.activity("travel"+str(i))
		await RenderingServer.frame_post_draw
		assert(g.land.idx==i and g.scene=="world")
		assert(g.land.spots.size()==13)
		g.land.who=0
		g.land.use(g)
		for k in 2:
			j.pick=2*i+k
			j.act("catch")
			j.act("feed")
			assert(j.s.pet==j.pick)
		g.menu()
	j.s.rare=10
	for i in 3:
		j.pick=i
		j.heat=40+i*20
		j.act("brew")
		assert(j.s.doses[i]>0)
		j.act("use")
	assert(j.s.tox==0)
	for a in ["buy","sell","trade","bid"]:j.act(a)
	j.s.end=j.now()-1
	j.act("bid")
	assert(j.s.bid==0)
	for k in 6:
		j.pick=k
		j.act("fight")
		assert(j.trial==k)
		g.menu()
	g.start_solo(true)
	g.sim.fighters[1].p=Vector2(0,1)
	for i in 5:
		g.sim.fighters[0].cd=0.
		j.cast(i)
		assert(j.cd[i]>0)
	g.sim.fighters[1].hp=10
	j.tick(.1)
	assert(j.phase)
	await RenderingServer.frame_post_draw
	assert(j.decode(j.transfer()).size()==5)
	j.act("copy")
	j.act("paste")
	assert(j.token.length()>0)
	assert(j.decode(j.transfer()+"X").is_empty())
	print("JADE PASS")
	get_tree().quit()
func seven(g):
	await tap(g,"r/tab0")
	var a=g.journey
	var d=g.path.data
	d.ore=500
	d.coin=500
	g.level=9
	for i in 13:
		a.pick=i
		a.act("focus")
		a.learn(i,150)
		assert(a.level(i)==5)
	await tap(g,"r/tab1")
	for i in 10:
		a.pick=i
		a.act("forge")
		a.act("up")
		assert(a.value(i)>0)
	assert(g.jade.decode(g.jade.transfer()).size()==5)
	await tap(g,"r/tab2")
	for i in 6:
		a.pick=i
		a.act("fight")
		assert(g.sim.fighters[1].kind==i)
		g.sim.ended=0
		await get_tree().process_frame
		await get_tree().process_frame
		assert(a.s.wins[i]==1)
		g.menu()
	print("SEVEN PASS")
	get_tree().quit()

func check_plaza(g):
	g.change("online")
	g.online.connect_server("ws://127.0.0.1:8855")
	while g.online.name_tag=="":await get_tree().process_frame
	await tap(g,"social/enter")
	while g.online.avatars.size()<1:await get_tree().process_frame
	await tap(g,"social/shop")
	await tap(g,"social/mine")
	while g.online.hero.ore!=1:await get_tree().process_frame
	await get_tree().create_timer(.4).timeout
	await tap(g,"social/offer")
	while g.online.hero.offer=="":await get_tree().process_frame
	await tap(g,"social/right")
	await RenderingServer.frame_post_draw
	g.get_viewport().get_texture().get_image().save_png("../city.png")
	await tap(g,"social/view")
	await tap(g,"social/shop")
	await tap(g,"social/wild")
	while not g.online.wild:await get_tree().process_frame
	await tap(g,"social/mute")
	assert(g.online.muted)
	for i in 10:
		await tap(g,"social/travel")
		while g.online.zone!=(i+1)%10:await get_tree().process_frame
		assert(g.land.visible==(g.online.zone!=0))
	await tap(g,"social/leave")
	assert(g.online.avatars.is_empty() and g.hero.visible)
	await tap(g,"net/life")
	await tap(g,"net/profile")
	await tap(g,"net/ranks")
	while g.online.ranks.size()!=6:await get_tree().process_frame
	await tap(g,"net/lobby")
	g.menu()
	await get_tree().process_frame
	await get_tree().process_frame
	print("PLAZA PASS")
	get_tree().quit()
func eight(g):
	await get_tree().create_timer(.4).timeout
	assert(g.scene=="title")
	get_viewport().get_texture().get_image().save_png("../title8.png")
	await tap(g,"gate/legacy")
	assert(g.scene=="choose")
	await tap(g,"gate/title")
	assert(g.scene=="title")
	var original=g.path.data.duplicate(true)
	await tap(g,"gate/account")
	g.hud.input_box.text="ws://127.0.0.1:8855"
	await tap(g,"connect")
	for k in 120:
		if g.online.hero.has("life") and g.online.name_tag!="":break
		await get_tree().process_frame
	await tap(g,"account")
	assert(g.scene=="account")
	await tap(g,"net/lobby")
	await tap(g,"net/life")
	await tap(g,"gate/index")
	await tap(g,"gate/tab0")
	await tap(g,"gate/daily")
	for k in 60:
		if g.online.hero.ore:break
		await get_tree().process_frame
	assert(g.online.hero.ore==1)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("../life8.png")
	for k in g.gate.TABS.size():
		await tap(g,"gate/next")
		if g.gate.COUNT[g.gate.page]>1:await tap(g,"gate/more")
	await tap(g,"net/lobby")
	await tap(g,"social/enter")
	await tap(g,"social/roam")
	await tap(g,"social/jump")
	await tap(g,"social/roll")
	await tap(g,"social/roam")
	await tap(g,"social/leave")
	await tap(g,"back")
	assert(g.scene=="title" and g.path.data==original)
	await get_tree().process_frame
	await get_tree().process_frame
	await tap(g,"gate/plaza")
	for k in 90:
		if g.scene=="plaza" and g.online.avatars.size()>0:break
		await get_tree().process_frame
	assert(g.scene=="plaza" and g.online.roam)
	await tap(g,"social/travel")
	while g.online.zone!=1:await get_tree().process_frame
	await tap(g,"social/strike")
	await tap(g,"social/bolt")
	await tap(g,"social/heal")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("../roam8.png")
	await tap(g,"social/cultivate")
	assert(g.scene=="life" and g.path.data==original)
	g.menu()
	await get_tree().process_frame
	await get_tree().process_frame
	print("EIGHT PASS")
	get_tree().quit()
