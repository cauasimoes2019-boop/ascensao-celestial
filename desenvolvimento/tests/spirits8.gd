extends SceneTree
const Model=preload("res://pilgrim.gd")
func _initialize():
	var p={"root":1,"elements":[1,2,3,4],"level":18,"qi":0,"coin":10,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0]}
	Model.new().run(p,"",0,100)
	p.life.herb=100
	for i in 2:Model.new().run(p,"catch",i,100)
	for step in 10:Model.new().run(p,"feed",1,100)
	Model.new().run(p,"mount",1,101)
	assert(p.mount)
	Model.new().run(p,"breed",1,101)
	assert(p.eggs.size()==1)
	Model.new().run(p,"hatch",1,200)
	assert(p.eggs.size()==1)
	Model.new().run(p,"hatch",1,402)
	assert(p.eggs.size()==0 and p.life.jade.pet==2 and not p.mount)
	for i in 12:
		var pet=preload("res://spirits.gd").new()
		pet.make(root,i,2,true)
		pet.animate(.14)
		pet.free()
	print("SPIRITS PASS")
	quit()
