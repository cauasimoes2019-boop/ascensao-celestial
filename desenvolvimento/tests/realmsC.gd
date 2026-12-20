extends SceneTree
const Model=preload("res://pilgrim.gd")
const S=preload("res://spirit.gd")
const X=preload("res://expedition.gd")
var now=100000
var actions=0
func run(p,op,i=0,seconds=4):
	now+=seconds
	actions+=1
	return Model.new().run(p,op,i,now)
func start(root):
	var p={"root":root,"elements":[[0,2,3,4,5],[0,1,4,5],[0,1,2],[3,4],[5],[2,1],[0,2,3,4,5]][root],"level":0,"qi":0,"coin":10,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0],"atlas":{"flags":5},"trail":{"zone":0}}
	X.init(p)
	run(p,"")
	var prev=p.duplicate(true)
	S.init(p)
	for k in prev:assert(p[k]==prev[k])
	assert(p.spirit.wisdom==2)
	var same=p.duplicate(true)
	S.init(p)
	assert(same==p)
	return p
func _initialize():
	var p=start(4)
	for way in 3:
		run(p,"attune",way)
		for k in 10:run(p,"meditate")
		run(p,"inheritance")
		assert(p.spirit.blood==way)
	var saved=p.duplicate(true)
	run(p,"attune",59)
	assert(p.spirit==saved.spirit)
	run(p,"advance")
	for j in 4:
		run(p,"distill")
		if p.qi==p.cap and p.spirit.shadow<0:run(p,"advance")
	assert(p.spirit.shadow>=0)
	var lv=p.level
	run(p,"advance")
	assert(p.level==lv)
	run(p,"confront",(p.spirit.shadow+1)%3)
	assert(p.spirit.shadow>=0)
	run(p,"confront",p.spirit.shadow)
	assert(p.spirit.shadow<0)
	for root in 7:
		p=start(root)
		run(p,"rest")
		var before=p.spirit.duplicate(true)
		run(p,"channel")
		assert(before==p.spirit)
		run(p,"rest")
		for level in 107:
			var realm=level/9
			if level%9==8:
				for i in 4:
					for j in 3:run(p,"train",i)
				for j in 2:run(p,"insight")
				if p.life.paths.min()<5:run(p,"path"+str(p.life.paths.find(p.life.paths.min())))
			for j in 100:
				if p.qi>=p.cap:break
				run(p,"meditate")
			if p.spirit.clarity<80:run(p,"cleanse")
			if level%9==8:
				for j in 5:
					if p.spirit.wisdom>=4*(realm+1):break
					run(p,"meditate")
				if level==8:
					run(p,"advance",(p.get("mark",0)+1)%3)
					assert(p.level==8 and p.ritual==0 and p.qi==p.cap and p.spirit.shadow>=0)
					run(p,"confront",p.spirit.shadow)
				for k in Model.trial_count(p):run(p,"advance",p.get("mark",0))
			else:run(p,"advance")
			if p.level!=level+1:
				print("FAILED ",root," ",level," ",S.missing(p)," ",p.life.paths)
				quit(2)
				return
			assert(p.qi==0 and p.spirit.breaks==level+1)
			if level%9==8:assert(S.bonuses(p)[0]>=2*(realm+1))
		for j in 8:run(p,"channel")
		for j in 6:run(p,"temper")
		for j in 2:
			for k in 6:run(p,"polish",j)
		assert(p.spirit.nodes==8 and p.spirit.vessel==6 and p.spirit.core==6 and p.spirit.base==6)
		run(p,"advance",0,50000)
		assert(p.level==107 and p.qi==p.cap)
	print("7 ROOT CLASSES, 749 ADVANCES, 77 CROSSINGS, RETREAT, PATHS, DEMONS, QUALITY AND CAP PASS • ",actions," ACTIONS")
	quit()
