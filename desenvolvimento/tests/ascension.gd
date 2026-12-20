extends SceneTree
const Asc=preload("res://ascension.gd")
const Model=preload("res://pilgrim.gd")
func _initialize():
	var p={"root":5,"elements":[2,3],"level":18,"qi":0,"coin":100,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":12,"wins":0,"boss":0,"forge":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0]}
	Asc.init(p)
	Model.new().run(p)
	var a=p.asc
	a.gems[0]=1
	Asc.craft(p,0)
	var it=a.bag[0]
	assert(it.grade>=1 and p.ore==9 and not a.gems[0])
	for op in ["wear","rune","learn"]:Asc.change(p,op,2,it.id,1,"",{})
	assert(Asc.stats(p)==[it.atk,it.hp,9])
	Asc.change(p,"sell",0,it.id,1,"",{})
	assert(not a.has("sale"))
	Asc.change(p,"skill",0,"",0,"",{"active":true,"build":[0,0,0,0,0,1]})
	assert(Asc.stats(p)[0]==it.atk+4)
	for i in 3:
		for j in 3:
			a.depth[i]=j
			var m=Model.new()
			m.run(p)
			m.battle(p,"vault",i)
			assert(m.sim.wave==1+i*3+j and m.beast==(j==2))
			m.finish_battle(p,true)
	assert(p.wins==9 and p.boss==3)
	print("AFFINITY, RELIC, CLAN SKILL, NINE DUNGEON FIGHTS PASS")
	quit()
