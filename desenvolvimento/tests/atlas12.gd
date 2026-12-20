extends SceneTree
const A=preload("res://continent.gd")
func _initialize():
	var p={"atlas":{"flags":0,"epoch":-1},"coin":0,"life":{"coin":0},"rest":0}
	var c={"hero":p,"zone":0,"x":0,"y":0}
	var edges=0
	for z in 10:
		c.zone=z
		for i in 4:
			var v=A.C+A.HALF*A.DIR[i]
			var next=A.neighbor(z,i)
			if next>=0:
				edges+=1
				assert(A.gate(z,v)==i and A.neighbor(next,(i+2)%4)==z)
				assert(A.gate(next,v-A.DIR[i]*(A.HALF*2.-Vector2.ONE*2.))==-1)
			else:assert(A.gate(z,v)==-1)
			assert(A.gate(z,v+A.DIR[i].orthogonal()*4)==-1)
			var site=A.C+A.SITES[i]
			c.x=site.x
			c.y=site.y
			var gold=p.coin
			c.fly=true
			assert(A.visit(c,p,1800)=="" and p.coin==gold)
			c.fly=false
			A.visit(c,p,1800)
			assert(p.coin>=gold+12)
			gold=p.coin
			A.visit(c,p,1800)
			assert(p.coin==gold)
	assert(edges==26 and p.atlas.flags==(1<<40)-1)
	assert(p.coin==40*12+18 and p.life.coin==p.coin)
	var q=A.C+A.SITES[A.event(c.zone,11)]
	c.x=q.x
	c.y=q.y
	A.visit(c,p,1980)
	assert(p.coin==516)
	print("26 CROSSINGS, 40 DISCOVERIES, FLIGHT, CARAVAN AND REPLAY PASS")
	quit()
