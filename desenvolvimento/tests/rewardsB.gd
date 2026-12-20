extends "res://servidor/server.gd"
# No socket and no filesystem writes. Test authorization for each expedition.
func send(_c,_m):pass
func persist(c,p):
	c.hero=p
	return true
func use(c,op="explore"):
	c.trip=0
	explore_action(c,op,{})
func place(c,v):
	c.x=v.x
	c.y=v.y
func _initialize():
	var hero={"rest":0,"atlas":{"flags":0,"epoch":-1},"coin":0,"ore":0,"life":{"coin":0,"ore":0},"qi":0,"cap":400}
	X.init(hero)
	var c={"site":-1,"zone":0,"hero":hero,"x":5.5,"y":3.5}
	for z in 10:
		c.zone=z
		if z in [1,2,3,4,5,6]:
			place(c,X.point(z,6))
			use(c)
			assert(c.site==-1 and not X.known(c.hero,z,6))
		for i in 17:
			place(c,X.C)
			use(c)
			assert(c.site==-1 and not X.known(c.hero,z,i))
			place(c,X.point(z,i))
			use(c)
			assert(X.known(c.hero,z,i))
			if c.site==-1:
				var saved=c.hero.duplicate(true)
				use(c)
				assert(c.hero==saved)
				continue
			assert(c.site==i)
			var before=c.hero.coin
			place(c,X.goal(z,i,2))
			use(c)
			assert(c.stage==0 and not X.done(c.hero,z,i))
			for k in 3:
				place(c,X.goal(z,i,k))
				use(c)
			if X.battle(z,i):
				assert(not X.done(c.hero,z,i) and c.hero.coin==before)
				c.hero.journeys.won[z]|=1<<i
				use(c)
			assert(X.done(c.hero,z,i))
			use(c)
			assert(c.hero.coin==before+(75 if X.battle(z,i) else 20))
			var cave=i in [3,4]
			use(c,"tunnel" if cave else "return")
			assert(c.site==-1 and Vector2(c.x,c.y)==X.point(z,7-i if cave else i))
	assert(c.hero.ore==60 and c.hero.qi==300)
	print("170 DISTANCE CHECKS, 88 CHESTS, 6 LOCKS, 20 TUNNEL EXITS AND REPLAYS PASS")
	quit()
