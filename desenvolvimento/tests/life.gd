extends SceneTree
const Model=preload("res://pilgrim.gd")
func _initialize():
	var p={"root":5,"elements":[2,3],"level":0,"qi":0,"coin":10,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0]}
	Model.new().run(p,"",0,100)
	assert(p.life.soul.gift==1)
	Model.new().run(p,"rest",0,100)
	Model.new().run(p,"gather",0,101)
	assert(p.ore==0)
	Model.new().run(p,"rest",0,50000)
	assert(p.qi==100 and p.rest==0)
	for n in 89:
		p.qi=p.cap
		if n%9==8:
			Model.new().run(p,"advance",0,50001)
			assert(p.level==n)
			p.life.soul.stats.fill(12)
			p.life.paths.fill(5)
			for k in Model.trial_count(p):Model.new().run(p,"advance",p.get("mark",0),50001)
			p.life.soul.stats.fill(0)
		else:Model.new().run(p,"advance",0,50001)
		assert(p.level==n+1)
	for action in "daily gather brew elixir buy sell donate book quest insight path0 path1 path2 style travel art manual blood purify legacy rebuild forge up focus help gift mentor catch feed jbrew use trade mission promote pot hot cold slot black equip look train meditate".split(" "):
		Model.new().run(p,action,0,60000)
	assert(p.level==89 and p.life.soul.gift==1)
	p.qi=0
	p.coin=1000
	Model.new().run(p,"rest",4,60001)
	assert(p.rest==60001 and p.retreat_mode==4 and p.coin==900)
	Model.new().run(p,"rest",0,60006)
	assert(p.rest==0 and p.retreat_mode==0 and p.qi>0)
	print("LIFE PASS")
	quit()
