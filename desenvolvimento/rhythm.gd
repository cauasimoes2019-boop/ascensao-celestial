extends RefCounted
const M=preload("res://martial.gd")
const CENTER=Vector2(5.5,3.5)
const DELAY=[.39,.5,.26,.56,.46,.29]
const REACH=[2.25,2.85,1.95,2.35,2.55,2.05]
const BASE=[14,17,10,21,16,11]
const FINISH=["Lua dupla","Avanço","Rajada","Ruptura","Pulso","Emboscada"]
const DASH=.23
const DASH_CD=1.25
const SPEED=3.6
const WEIGHT=.78
static func clamp_point(v):
	return v.clamp(Vector2.ZERO,Vector2(11,7))
static func rate(mount,fly):
	return 5.5 if fly else 4.6 if mount else SPEED
static func world(v):
	return Vector3((v.x-5.5)*.78,0,(v.y-3.5)*.82)
static func clear(c):
	c.target=-1
	c.dash=0.
	c.until=0
	c.combo=0
	c.guard_until=0.
	c.charge=-1.
	c.riposte=0.
	c.impact=[]
	c.anim_until=0.
static func prep(c,op,now):
	if c.get("fly",false) or c.hero.rest or not c.zone or c.get("health",100)<=0:return
	if op=="guard" and c.get("block_cd",0.)<=now and c.get("dash",0.)<=0:
		c.guard_until=now+.75
		c.block_cd=now+1.25
		c.charge=-1.
	elif op=="windup" and now>=c.get("strike",0.) and c.get("guard_until",0.)<=now:
		c.charge=now
	elif op=="cancel":c.charge=-1.
static func hit(c,a,op,now):
	var w=M.weapon(c.hero) if c.get("duelist",false) else c.hero.weapon
	var heavy=op=="release"
	var bolt=op=="bolt"
	var held=now-c.get("charge",-1.)
	var ready=c.get("charge",-1.)>=0
	c.charge=-1.
	if heavy and (not ready or held<.44 or held>4.):return 0
	if c.get("dash",0.)>0:return 0
	if Vector2(c.x,c.y).distance_to(a.pos)>(5.2 if bolt else M.RANGE[w]+(.38 if heavy else 0.)):return 0
	var counter=c.get("riposte",0.)>now
	c.guard_until=0.
	c.riposte=0.
	c.combo=0 if heavy or bolt else (1 if now>c.get("chain",0.) else c.get("combo",0)%5+1)
	c.chain=now+1.32
	c.strike=now+(1.15 if bolt else .69 if heavy else M.DELAY[w])
	c.anim_until=now+minf(c.strike-now,.46)
	c.style=op
	var damage=22 if bolt else roundi(M.POWER[w]*(2.1+minf(1.,held))) if heavy else M.POWER[w]+c.combo*2
	var fin=c.combo==5
	if fin:
		damage+=12
		match w:
			0:damage+=8
			1:c.strike-=.13
			2:c.health=mini(100,c.get("health",100)+5)
			3:a.stun=now+.65
			4:c.healing=maxf(now,c.get("healing",0.)-2.)
			5:c.cooldown=0.
	if counter:damage+=25
	var blocked=a.guard>now and not (heavy or counter or fin)
	if heavy or counter or fin:
		a.guard=0.
		a.stun=maxf(a.stun,now+.29)
		if a.counter>0:a.counter=maxf(a.counter,now+.65)
	c.effect="counter" if counter else "break" if heavy else "finish" if fin else "block" if blocked else op
	return damage
