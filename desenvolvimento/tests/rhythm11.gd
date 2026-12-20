extends SceneTree
const R=preload("res://rhythm.gd")
const Model=preload("res://stride.gd")
const Field=preload("res://frontier.gd")
func actor(w):
	return {"fluid":true,"id":1,"hero":{"level":0,"forge":0,"rest":0,"weapon":w},"key":"x","zone":1,"x":5.5,"y":5.2,"inside":true,"play":false,"health":100}
func _initialize():
	for weapon in 6:
		var arena=Field.new()
		var a=arena.area(1)
		a.hp=900
		var c=actor(weapon)
		for i in 5:
			var t=1.+i*(R.DELAY[weapon]+.04)
			arena.act(c,"strike",{1:c},t)
			assert(c.combo==i+1)
			var left=a.hp
			arena.act(c,"strike",{1:c},t+.05)
			assert(a.hp==left)
		assert(c.effect=="finish")
		var prior=a.hp
		arena.act(c,"release",{1:c},5.)
		assert(a.hp==prior)
		R.prep(c,"windup",5.)
		arena.act(c,"release",{1:c},5.2)
		assert(a.hp==prior)
		R.prep(c,"windup",5.4)
		arena.act(c,"release",{1:c},6.35)
		assert(c.effect=="break" and a.hp<prior)
	var f=Field.new()
	var p=actor(0)
	var players={1:p}
	f.act(p,"strike",players,1.)
	p.y=6.5
	f.tick(players,1.2)
	assert(f.area(1).pos.y>3.5)
	p.y=5.
	R.prep(p,"guard",3.8)
	f.tick(players,4.)
	assert(p.health==100 and p.riposte>4.)
	f.act(p,"strike",players,4.1)
	assert(p.effect=="counter")
	var a=f.area(1)
	a.counter=6.
	R.prep(p,"guard",5.4)
	f.tick(players,6.)
	assert(p.health>90 and p.health<100)
	var hp=p.health
	a.counter=8.
	p.dash=.1
	f.tick(players,8.)
	assert(p.health==hp)
	print("6 WEAPONS, COMBO, GUARD, PARRY, DASH, PURSUIT AND CHARGE PASS")
	for fps in [30,60]:
		for lag in [0.,.08,.16]:
			var d=Model.new()
			d.ready=true
			d.recent=lag
			d.point=Vector2(1,3)
			d.target=d.point
			var stalled=0
			var back=0
			var largest=0.
			for i in fps*2:
				var t=float(i)/fps
				if i%(fps/15)==0:
					d.target.x=1.+clampf(t-lag,0.,1.5)*R.SPEED
					d.elapsed=0.
				var old=d.point.x
				d.step(1./fps,Vector2.RIGHT if t<1.5 else Vector2.ZERO,R.SPEED,0.)
				var dx=d.point.x-old
				if t>.1 and t<1.5 and dx<.001:stalled+=1
				if dx<-.005:back+=1
				largest=maxf(largest,absf(dx))
			print("FPS ",fps," LAG ",lag," STALLED ",stalled," BACK ",back," MAX STEP ",largest," FINAL ",d.point.x)
			assert(stalled==0 and back==0 and largest<.22 and absf(d.point.x-6.4)<.12)
	print("STRIDE PASS")
	quit()
