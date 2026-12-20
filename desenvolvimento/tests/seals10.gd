extends SceneTree
const Trail=preload("res://trail.gd")
func _initialize():
	var p={"rest":0,"coin":10,"ore":0,"life":{},"asc":{"gems":[0,0,0,0,0,0,0,0,0]}}
	Trail.init(p)
	var c={"hero":p,"zone":0,"health":50}
	for i in range(1,10):
		assert(Trail.destination(c,i))
		c.x=9
		c.y=1
		Trail.act(c,p,"shrine",1)
		Trail.act(c,p,"shrine",2)
		assert(p.asc.gems[i-1]==1)
	assert(p.ore==9 and p.coin==100 and p.trail.seals==511)
	c.x=2
	c.y=6
	assert(Trail.act(c,p,"spring",100)=="Vida restaurada")
	assert("recarregando" in Trail.act(c,p,"spring",101))
	p.rest=123
	assert(not Trail.destination(c,1))
	print("NINE SEALS, REWARD, SPRING COOLDOWN, RETREAT LOCK PASS")
	quit()
