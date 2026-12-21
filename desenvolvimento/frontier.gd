extends RefCounted
const M=preload("res://martial.gd")
const X=preload("res://expedition.gd")
const Atlas=preload("res://continent.gd")
const R=preload("res://rhythm.gd")
const LIFE=preload("res://guilds.gd")
const L=preload("res://living.gd")
var areas={}
func behaviour(z,a,now,dt,target,closest):
	var epoch=int(Time.get_unix_time_from_system())/L.CYCLE
	var k=L.kind(z%10,epoch)
	var raid=z>=10 and z<50 and k in L.HUNT and L.camp(z%10,epoch)==z/10
	var phase=1
	if champion(z) or a.elite or (raid and k==10):
		phase=3 if a.hp*3<=a.max else 2 if a.hp*3<=a.max*2 else 1
	if phase>a.get("phase",1):
		a.pattern=phase-1
		a.guard=now+.8 if phase==2 else 0.
		a.counter=now+1.45
	a.phase=phase
	a.intent="Território"
	var home=origin(z)
	if target==null:
		if z>=10 and z<50:
			var orbit=Vector2.from_angle(now*.47+z)
			home+=orbit*1.65
			if raid:a.intent="Invasor" if k!=10 else "Ancestral"
			elif z/10 in [1,2]:
				var other=area(z+10 if z/10==1 else z-10)
				if other.hp>0:
					var hunt=maxf(0.,sin(now*.21))
					home+=Vector2.RIGHT*(10.5 if z/10==1 else -7.)*hunt
					a.intent="Caça" if z/10==1 else "Em alerta"
					if z/10==2 and other.pos.distance_to(a.pos)<10.:
						home+=Vector2.RIGHT*3.
						a.intent="Foge"
			elif z/10==3:a.intent="Matilha"
		a.pos=X.slide(z%10,(z-100)/10 if z>=100 else -1,a.pos,a.pos.move_toward(home,dt*2.45))
		return
	if a.stun>now or a.counter-now<=.58:return
	var foe=Vector2(target.x,target.y)
	var speed=2.6+.55*(phase-1)
	if z/10==3 and a.pattern==1:speed+=1.4
	if raid and k==0:speed+=.7
	var dest=foe
	a.intent="Persegue"
	if z<100 and a.pos.distance_to(home)>6.5:
		dest=home
		a.intent="Recua"
	elif z>=10 and z<50 and not raid and not a.elite and a.hp*4<a.max and closest<3. and a.pos.distance_to(home)<4.:
		dest=a.pos+foe.direction_to(a.pos)*2.
		a.intent="Foge"
	elif closest<=1.18:return
	a.pos=X.slide(target.zone,target.site,a.pos,a.pos.move_toward(dest,dt*speed))

func sector(c):
	if c.get("site",-1)>=0:return 100+c.site*10+c.zone
	if not c.get("continent",false) or not c.zone:return c.zone
	if c.get("target",-1)>=0:
		var pin=c.target
		if pin%10==c.zone and pin<50 and Vector2(c.x,c.y).distance_to(area(pin).pos)<11.:return pin
		c.target=-1
	var best=INF
	var key=c.zone
	for i in 5:
		var idx=c.zone+10*i
		var d=Vector2(c.x,c.y).distance_squared_to(area(idx).pos)
		if d<best:
			best=d
			key=idx
	return key
func field(c):
	if not c.get("continent",false):return []
	var out=[int(Time.get_unix_time_from_system()),sector(c)/10]
	if c.get("site",-1)>=0:return out
	if c.zone:
		for i in 5:
			var a=area(c.zone+10*i)
			out.append([a.pos.x,a.pos.y,a.hp,a.elite])
	return out
func origin(zone):
	return R.CENTER if zone>=100 else L.home(zone)
func champion(zone):
	return zone>=100 and X.kind(zone%10,(zone-100)/10)=="Chefe"
func area(zone):
	if not areas.has(zone):
		var hp=(110+(zone%10)*35)*(2 if champion(zone) else 1)
		areas[zone]={"pos":origin(zone),"stun":0.,"guard":0.,"clock":0.,"pattern":0,"moving":false,"elite":champion(zone),"event":0,"round":0,"hp":hp,"max":hp,"hit":{},"counter":0.,"respawn":0.,"harvest":0.}
	return areas[zone]
func snap(c,now):
	if not c.zone or not X.battle(c.zone,c.get("site",-1)):return []
	var a=area(sector(c))
	var frame=[a.hp,a.max,c.get("health",100),maxf(0.,a.counter-now),maxf(0.,a.respawn-now),maxf(0.,a.harvest-now),maxf(0.,c.get("revive",0.)-now),a.event,a.elite]
	if c.get("fluid",false):
		frame.append_array([a.pos.x,a.pos.y,a.pattern,maxf(0.,a.guard-now),maxf(0.,c.get("guard_until",0.)-now),maxf(0.,c.get("riposte",0.)-now),c.get("impact",[]),maxf(0.,c.get("block_cd",0.)-now),maxf(0.,c.get("strike",0.)-now),maxf(0.,c.get("healing",0.)-now),maxf(0.,a.stun-now)])
	if c.get("duelist",false):frame.append(M.frame(c,a,now))
	return frame
func near(c):
	return Vector2(c.x,c.y).distance_to(area(sector(c)).pos if c.get("fluid",false) else R.CENTER)
func act(c,op,clients,now):
	if not c.zone or c.hero.rest or c.get("revive",0.)>now:return []
	var a=area(sector(c))
	if op=="heal":
		if c.get("healing",0.)>now:return []
		c.healing=now+8
		for b in clients.values():
			if not b.inside or b.play or b.zone!=c.zone or b.get("site",-1)!=c.get("site",-1) or b.get("health",100)<=0:continue
			if b.id==c.id or (c.team and b.team==c.team and Vector2(c.x,c.y).distance_to(Vector2(b.x,b.y))<=3):
				b.health=mini(100,b.get("health",100)+25)
		return []
	if a.hp<=0 or now<c.get("strike",0.) or c.get("fly",false):return []
	var damage=0
	if c.get("fluid",false):
		if op=="art":
			if not c.get("duelist",false):return []
			damage=M.cast(c,a,clients,c.cast_slot,now)
		else:damage=R.hit(c,a,op,now)
		if not damage:return []
	else:
		if op not in ["bolt","strike"] or near(c)>(4. if op=="bolt" else 2.):return []
		c.strike=now+(1.4 if op=="bolt" else .58)
		c.combo=1 if now>c.get("chain",0.) else 1+c.get("combo",0)%3
		c.chain=now+1.8
		damage=10+c.combo*2+int(op=="bolt")*6
	damage+=c.hero.level/3+c.hero.forge
	if c.get("guilds",false) and c.hero.guild.buff>int(Time.get_unix_time_from_system()):damage+=3+LIFE.level(c.hero.guild,3)
	if c.hero.get("trail",{}).get("blessing",false):damage+=3
	damage+=preload("res://ascension.gd").stats(c.hero)[0]
	if c.zone>1+c.hero.level/9:damage=maxi(2,damage/2)
	if c.get("duelist",false):damage=M.resolve(c,a,op,now,damage)
	if c.get("fluid",false):
		if c.effect=="block":damage=maxi(1,damage/4)
		c.serial=c.get("serial",0)+1
		c.impact=[c.serial,mini(a.hp,damage),c.combo,c.effect]
	a.hp=maxi(0,a.hp-damage)
	a.hit[c.key]=now
	if not a.counter:a.counter=now+3
	if a.hp>0:return []
	var awarded=[]
	for peer in clients.values():
		if peer.inside and not peer.play and sector(peer)==sector(c) and a.hit.has(peer.key) and a.hit[peer.key]+15>=now and peer.get("health",100)>0:awarded.append(peer)
	a.hit.clear()
	a.counter=0.
	a.respawn=now+(16 if c.get("fluid",false) else 45)
	return awarded
func tick(clients,now):
	var regions={}
	for peer in clients.values():
		if peer.inside and not peer.play and peer.get("living",false) and peer.site<0:regions[peer.zone]=true
	for z in areas.keys():
		var a=areas[z]
		if a.hp<=0 and now>=a.respawn:
			a.round+=1
			a.phase=1
			a.pos=origin(z)
			a.elite=champion(z) or a.round%3==2
			a.event=randi_range(0,3)
			a.max=(110+(z%10)*35)*(2 if a.elite else 1)
			a.hp=a.max
			a.respawn=0.
			a.aggro=""
			a.posture=0
			a.air=0.
			a.broken=0.
		var dt=clampf(now-a.clock,0.,.12)
		a.clock=now
		if a.hp<=0:continue
		var target=null
		var closest=100.
		var legacy=false
		var living=z>=10 and z<50 and regions.has(z%10)
		for b in clients.values():
			if not b.inside or b.play or sector(b)!=z or b.get("health",100)<=0:continue
			if not b.get("fluid",false):legacy=true
			if b.get("living",false):
				living=true
				if z>=10 and z<50 and z/10!=2 and near(b)<2.8 and not b.hero.rest and not a.counter:
					a.aggro=b.key
					a.counter=now+2.5
			if b.hero.rest:continue
			if a.hit.get(b.key,-100.)+15<now and (a.get("aggro","")!=b.key or near(b)>5.):continue
			var dist=near(b)
			if dist<closest:
				closest=dist
				target=b
		if legacy:a.pos=R.CENTER
		elif living:behaviour(z,a,now,dt,target,closest)
		elif target==null:
			var patrol=origin(z)
			if z>=10 and z<100:patrol+=Vector2.from_angle(now*.55+z)*1.65
			a.pos=a.pos.move_toward(patrol,dt*2.)
		elif a.stun<=now and a.counter-now>.58 and closest>1.18:
			var next=a.pos.move_toward(Vector2(target.x,target.y),minf(closest-1.18,dt*(2.7 if a.pattern==1 else 1.6)))
			a.pos=X.slide(target.zone,target.site,a.pos,next) if z>=100 else next
		if not a.counter or now<a.counter or a.stun>now:continue
		var any=false
		for c in clients.values():
			if not c.inside or c.play or sector(c)!=z or c.hero.rest:continue
			if a.hit.get(c.key,-100.)+15<now and (a.get("aggro","")!=c.key or near(c)>5.):continue
			any=true
			var modern=c.get("fluid",false)
			var radius=[2.4,2.9,3.35][a.pattern] if modern else 3.2
			if c.get("immune",0.)>now or near(c)>radius or c.get("dash",0.)>0 or c.get("alt",0.)>.6 or c.get("health",100)==0:continue
			var amount=18+(z%10)*2+6*int(a.elite)+4*int(a.event==3)
			if modern:
				amount+=a.pattern*2
				if c.get("living",false):
					amount+=3*(a.get("phase",1)-1)+2*L.variant(z,a)
					if z/10==3:amount+=3
					var epoch=int(Time.get_unix_time_from_system())/L.CYCLE
					if z>=10 and z<50 and L.camp(c.zone,epoch)==z/10:
						match L.kind(c.zone,epoch):
							0:amount+=5
							1:amount-=clampi(c.hero.living.rep,0,5)
							6:amount+=4 if a.pattern==1 else 0
							10:amount+=a.get("phase",1)*2
				if c.get("guard_until",0.)>=now:
					if c.guard_until-now>=.47:
						c.riposte=now+1.6
						c.strike=now
						amount=0
					else:amount=maxi(1,amount/5)
				elif a.pattern==1:
					var point=Vector2(c.x,c.y)
					var end=point+a.pos.direction_to(point)*.68
					var pushed=Atlas.bounds(end) if c.get("continent",false) else R.clamp_point(end)
					if c.get("explore",false):pushed=X.slide(c.zone,c.site,point,end)
					c.x=pushed.x
					c.y=pushed.y
			if c.get("ward",0.)>now:amount=roundi(amount*.42)
			if c.get("domain",0.)>now:amount=roundi(amount*.72)
			if amount>0:amount=maxi(1,amount-preload("res://spirit.gd").defense(c.hero))
			c.health=maxi(0,c.get("health",100)-amount)
			if not c.health:
				c.revive=now+8
				a.hit.erase(c.key)
		a.pattern=(a.pattern+1)%3
		a.guard=now+.95 if any and a.pattern==2 else 0.
		a.counter=now+([2.7,2.25,3.2][a.pattern] if not legacy else 3.)/ (1.+.18*(a.get("phase",1)-1)) if any else 0.
		if not any:
			a.hit.clear()
			a.aggro=""
			a.hp=a.max
	for c in clients.values():
		if c.get("health",100)==0 and now>=c.revive:
			c.health=100
			c.x=5.5 if c.get("site",-1)>=0 else 1
			c.y=13.5 if c.get("site",-1)>=0 else 1
