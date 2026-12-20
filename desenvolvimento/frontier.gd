extends RefCounted
var areas={}
func area(zone):
	if not areas.has(zone):
		var hp=110+zone*35
		areas[zone]={"elite":false,"event":0,"round":0,"hp":hp,"max":hp,"hit":{},"counter":0.,"respawn":0.,"harvest":0.}
	return areas[zone]
func snap(c,now):
	if not c.zone:return []
	var a=area(c.zone)
	return [a.hp,a.max,c.get("health",100),maxf(0.,a.counter-now),maxf(0.,a.respawn-now),maxf(0.,a.harvest-now),maxf(0.,c.get("revive",0.)-now),a.event,a.elite]
func near(c):
	return Vector2(c.x,c.y).distance_to(Vector2(5.5,3.5))
func act(c,op,clients,now):
	if not c.zone or c.hero.rest or c.get("revive",0.)>now:return []
	var a=area(c.zone)
	if op=="heal":
		if c.get("healing",0.)>now:return []
		c.healing=now+8
		for b in clients.values():
			if not b.inside or b.play or b.zone!=c.zone or b.get("health",100)<=0:continue
			if b.id==c.id or (c.team and b.team==c.team and Vector2(c.x,c.y).distance_to(Vector2(b.x,b.y))<=3):
				b.health=mini(100,b.get("health",100)+25)
		return []
	if a.hp<=0 or now<c.get("strike",0.) or c.get("fly",false):return []
	if near(c)>(4. if op=="bolt" else 2.):return []
	c.strike=now+(1.4 if op=="bolt" else .58)
	var combo=1 if now>c.get("chain",0.) else 1+c.get("combo",0)%3
	c.combo=combo
	c.chain=now+1.8
	var damage=10+combo*2+c.hero.level/3+c.hero.forge+int(op=="bolt")*6
	if c.hero.get("trail",{}).get("blessing",false):damage+=3
	damage+=preload("res://ascension.gd").stats(c.hero)[0]
	if c.zone>1+c.hero.level/9:damage=maxi(2,damage/2)
	a.hp=maxi(0,a.hp-damage)
	a.hit[c.key]=now
	if not a.counter:a.counter=now+3
	if a.hp>0:return []
	var awarded=[]
	for peer in clients.values():
		if peer.inside and not peer.play and peer.zone==c.zone and a.hit.has(peer.key) and a.hit[peer.key]+15>=now and peer.get("health",100)>0:awarded.append(peer)
	a.hit.clear()
	a.counter=0.
	a.respawn=now+45
	return awarded
func tick(clients,now):
	for z in areas:
		var a=areas[z]
		if a.hp<=0 and now>=a.respawn:
			a.round+=1
			a.elite=a.round%3==2
			a.event=randi_range(0,3)
			a.max=(110+z*35)*(2 if a.elite else 1)
			a.hp=a.max
			a.respawn=0.
		if not a.counter or now<a.counter:continue
		var any=false
		for c in clients.values():
			if not c.inside or c.play or c.zone!=z or not a.hit.has(c.key) or a.hit[c.key]+15<now:continue
			any=true
			if near(c)>3.2 or c.get("dash",0.)>0 or c.get("alt",0.)>.6 or c.get("health",100)==0:continue
			c.health=maxi(0,c.get("health",100)-18-z*2-6*int(a.elite)-4*int(a.event==3))
			if not c.health:
				c.revive=now+8
				a.hit.erase(c.key)
		a.counter=now+3 if any else 0.
		if not any:
			a.hit.clear()
			a.hp=a.max
	for c in clients.values():
		if c.get("health",100)==0 and now>=c.revive:
			c.health=100
			c.x=1
			c.y=1
