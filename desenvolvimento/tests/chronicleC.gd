extends SceneTree
const S=preload("res://spirit.gd")
const P=preload("res://pilgrim.gd")
const X=preload("res://expedition.gd")
const A=preload("res://ascension.gd")
func _initialize():
	var p={"forge":0,"root":6,"elements":[0,2,3,4,5],"level":89,"qi":664,"coin":220,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":5,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0],"atlas":{"flags":(1<<40)-1},"trail":{"zone":0}}
	A.init(p)
	X.init(p)
	P.new().run(p,"",0,100000)
	var legacy=p.duplicate(true)
	S.init(p)
	for key in legacy:assert(legacy[key]==p[key])
	assert(p.spirit.wisdom==76 and p.spirit.nodes==0)
	for i in 12:
		p.spirit.echo=i
		p.trail.zone=S.ZONES[i]
		assert(S.resonance(p)==10 and S.bonuses(p)[2]>10)
	var coin=p.coin
	P.new().run(p,"claim",0,100010)
	assert(p.coin==coin and p.spirit.chapter==0)
	# Simulate the relevant milestones, then exercise real claim validation and storage.
	p.spirit.practice[0]=3
	p.spirit.nodes=8
	p.spirit.vessel=6
	p.spirit.blood=0
	p.spirit.wisdom=110
	p.spirit.base=6
	p.spirit.core=6
	p.journeys.known[1]|=(1<<16)|(7<<11)
	for z in [1,2,3]:p.journeys.cleared[z]=(1<<5)|(1<<9)
	var before=A.stats(p)[2]
	for i in 12:
		if i==10:
			P.new().run(p,"claim",10,100030)
			assert(p.spirit.chapter==10)
			p.level=107
		P.new().run(p,"claim",i,100031+i)
		coin+=10+2*i
		assert(p.spirit.chapter==i+1 and p.coin==coin and p.life.coin==coin)
		P.new().run(p,"claim",i,100031+i)
		assert(p.coin==coin)
	assert(A.stats(p)[2]==before+24)
	for i in 12:
		var model=P.new()
		model.run(p)
		model.battle(p,"guardian",0)
		assert(model.sim.strength>0 and model.sim.fighters[0].hp>0)
		model.finish_battle(p,false)
	print("89 LEGACY CAP, 40 DISCOVERIES, 12 ECHOES, 12 CHAPTERS, NO DOUBLE CLAIM AND CELESTIAL BATTLE PASS")
	quit()
