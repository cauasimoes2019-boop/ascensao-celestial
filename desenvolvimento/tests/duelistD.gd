extends SceneTree
const M=preload("res://martial.gd")
const R=preload("res://rhythm.gd")
const F=preload("res://frontier.gd")
func actor():
	var c={"zone":1,"site":-1,"id":1,"key":"test","hero":{"level":90,"forge":0,"rest":0,"weapon":0},"inside":true,"play":false,"continent":true,"fluid":true,"team":1,"duelist":true,"x":5.5,"y":5.,"walk":Vector2.ZERO,"health":70}
	M.init(c.hero)
	return c
func _initialize():
	var titles={}
	for id in 100:
		var c=actor()
		var f=F.new()
		var a=f.area(1)
		assert(M.equip(c.hero,"bind",id,0))
		c.cast_slot=0
		titles[M.title(id)]=true
		f.act(c,"art",{1:c},5.)
		assert(c.art_id==id and c.force_left<100 and M.ready(c,id,5.)>0)
		assert((a.hp<a.max)==(M.HIT[id%10]>0))
		if id%10==3:assert(c.health>=94)
		if id%10==4:assert(c.pack==3)
		if id%10==7:assert(c.domain==12.)
		var hp=a.hp
		f.act(c,"art",{1:c},5.6)
		assert(a.hp==hp and f.snap(c,5.6)[20][1][0]>0)
	assert(titles.size()==100)
	for w in 12:
		var c=actor()
		var f=F.new()
		assert(M.equip(c.hero,"arm",w,0))
		var a=f.area(1)
		a.hp=2000
		a.max=a.hp
		for i in 5:f.act(c,"strike",{1:c},1.+i)
		assert(c.combo==5 and a.hp<2000 and c.effect=="finish")
		assert(c.hero.weapon==0)
	for j in 4:
		var c=actor()
		var f=F.new()
		c.walk=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.ZERO][j]
		if j==3:c.alt=.5
		f.act(c,"strike",{1:c},1.)
		assert(c.effect==["pursuit","sweep","rise","aerial"][j])
	var c=actor()
	var f=F.new()
	var a=f.area(1)
	c.hero.level=0
	assert(not M.equip(c.hero,"arm",12,0) and not M.equip(c.hero,"bind",99,1))
	c.cast_slot=0
	c.force_left=0.
	c.spent=1.
	f.act(c,"art",{1:c},1.)
	assert(a.hp==145)
	a.counter=5.3
	f.act(c,"art",{1:c},5.)
	assert(c.effect=="clash" and a.counter>6.)
	a.posture=99
	f.act(c,"strike",{1:c},6.)
	assert(c.effect=="shatter" and a.broken>7.)
	a.hp=15
	R.prep(c,"windup",7.)
	assert(f.act(c,"release",{1:c},7.6).size()==1 and c.effect=="execute")
	assert(f.act(c,"release",{1:c},7.7).is_empty())
	print("100 FORMS, 12 WEAPONS, DIRECTION, AIR, COST, LOCKS, CLASH, BREAK AND EXECUTION PASS")
	quit()
