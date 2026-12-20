extends RefCounted
const ARMS=["Espada","Lança","Punhos","Sabre","Cajado","Adagas"]
const TIP=["Cortes precisos","Longo alcance","Pressão e combos","Impacto pesado","Onda espiritual","Golpes velozes"]
const REALMS=preload("res://path.gd").REALMS
const REACH=[2.55,3.35,1.95,2.45,2.95,2.05]
const DELAY=[.42,.65,.26,.70,.55,.3]
const DAMAGE=[17,23,12,29,19,13]
const SKILL=["Lua","Estocar","Rajada","Ruptura","Onda","Sombra"]
const BONUS=[1.7,2.45,1.3,1.1,3.1,1.6]
const POWER_DMG=[34,31,38,44,26,36]
var art=-1
var art_level=1
var thunder=false
var affinity=false
var strength=0
var style=0
var beast=false
const RADIUS=7.65
var fighters=[]
var solo=true
var wave=1
var ended=-1
var clock=0.0
var countdown=0.0
var level=0
var qi=0.0
var burst=0.0
var bot_wait=0.0
var intent=[Vector2.ZERO,Vector2.ZERO]
var pressed=[0,0]
const HIT=1
const DODGE=2
const POWER=4
const GUARD=8

var blade=false
var mobility=0.
func start(a,b,is_solo,stage,rank,energy):
	mobility=0.
	blade=false
	solo=is_solo
	art=-1
	strength=0
	style=0
	beast=false
	wave=stage
	level=rank
	qi=energy
	burst=0
	ended=-1
	clock=0
	countdown=0.0 if solo else 2.3
	bot_wait=1.3
	fighters=[]
	for i in 2:
		var health=120
		if solo: health=(125+level*25) if i==0 else (58+wave*19)
		fighters.append({"p":Vector2(0,3.1 if i==0 else -3.1),"dir":Vector2(0,-1 if i==0 else 1),"hp":health,"maxhp":health,"kind":a if i==0 else b,"cd":0.0,"spin":0.0,"dash":0.0,"evade":0.0,"attack":0.0,"special":false,"drift":Vector2.ZERO,"moving":false,"focus":false,"flash":0.0,"warning":0.0,"combo":0,"chain":0.0,"last":0,"queued":false,"parry":0.0,"revenge":0.0,"stun":0.0,"guard":100.0,"locked":0.0})
		intent[i]=Vector2.ZERO
		pressed[i]=0

func step(dt):
	if ended>=0: return
	if countdown>0:
		countdown=maxf(0,countdown-dt)
		return
	clock+=dt
	burst=maxf(0,burst-dt)
	if solo:
		var ai=fighters[1]
		var delta= fighters[0].p-ai.p
		bot_wait-=dt
		intent[1]=Vector2.ZERO
		if ai.warning>0:
			ai.warning=maxf(0,ai.warning-dt)
			if ai.warning==0:
				pressed[1]=POWER if wave%3==0 and ai.spin<=0 else HIT
				bot_wait=.7
		elif bot_wait<=0:
			if ai.kind in [2,5] and delta.length()>3.5 and ai.dash<=0:
				intent[1]=delta.normalized()
				pressed[1]|=DODGE
			elif ai.kind in [0,3] and fighters[0].attack>0 and ai.guard>25:
				pressed[1]|=GUARD
			elif delta.length()>REACH[ai.kind]-.35:
				intent[1]=delta.normalized()*minf(.87,.44+wave*.04)
			else:
				ai.warning=maxf(.33,.8-wave*.04+.05*(ai.kind%3))
	for i in 2:
		var a= fighters[i]
		for key in ["cd","spin","dash","evade","attack","flash","chain","parry","revenge","stun","locked"]:
			a[key]=maxf(0,a[key]-dt)
		var d=fighters[1-i].p-a.p
		if d.length()>.01: a.dir=d.normalized()
		var mov=intent[i].limit_length()
		var action=pressed[i]
		if a.stun>0:
			action=0
			pressed[i]=0
			mov=Vector2.ZERO
		var protect=action&GUARD!=0 and a.evade<=0 and a.attack<=0 and a.guard>0 and not (action&DODGE)
		if protect and not a.focus and a.locked<=0:
			a.parry=.18
			a.locked=.85
		a.focus=protect
		if a.focus:
			a.guard=maxf(0,a.guard-dt*21)
			mov*=.28
			if a.guard<=0: a.stun=.7
		else: a.guard=minf(100,a.guard+dt*16)
		if action&DODGE and a.dash==0:
			a.drift=mov.normalized() if mov.length()>.1 else -a.dir
			a.evade=.24
			a.dash=1.55
		a.moving=mov.length()>.1
		a.p+=(a.drift*13.5 if a.evade>0 else mov*4.32*(1.+mobility if i==0 else 1.))*dt
		a.p=a.p.limit_length(RADIUS)
	var diff=fighters[1].p-fighters[0].p
	var dist=diff.length()
	if dist<1.06:
		var offset=(diff.normalized() if dist>.01 else Vector2.UP)*(1.06-dist)*.5
		fighters[0].p=(fighters[0].p-offset).limit_length(RADIUS)
		fighters[1].p=(fighters[1].p+offset).limit_length(RADIUS)
	for i in 2:
		var a=fighters[i]
		var b=fighters[1-i]
		if a.stun>0 or a.focus:
			pressed[i]=0
			continue
		if pressed[i]&POWER and a.spin<=0: a.queued=true
		var heavy=a.queued and a.spin<=0
		if (heavy or pressed[i]&HIT) and a.cd<=0 and a.evade<=0:
			a.combo=(a.combo%3+1) if a.chain>0 else 1
			a.chain=1.03
			a.special=heavy
			a.attack=.24
			a.cd=.67 if heavy else DELAY[a.kind]
			if heavy:
				a.spin=3.4 if solo and i==0 and style==0 else 4.5
				a.queued=false
			var reach=REACH[a.kind]+(BONUS[a.kind] if heavy else 0.0)
			if dist<=reach and b.evade<=0:
				var dmg=POWER_DMG[a.kind] if heavy else DAMAGE[a.kind]+([6,8,4,7,10,5][a.kind] if solo and a.combo==3 else 6 if a.combo==3 else 0)
				if solo:
					if i==0:
						if blade and a.kind==0:
							a.cd*=.90
							if a.combo==3:dmg+=9
						if a.combo==3:
							match a.kind:
								1:b.p=(b.p+a.dir*.65).limit_length(RADIUS)
								2:a.guard=minf(100,a.guard+8)
								3:b.guard=maxf(0,b.guard-16)
								4:b.stun=maxf(.18,b.stun)
								5:a.dash=maxf(0,a.dash-.5)
						dmg+=level*3+strength+(6 if style==1 and a.combo==3 else 0)
					else: dmg=roundi(dmg*(.48+.055*wave)*(1.45 if beast else 1.0))
				if not solo and a.combo==3 and not b.focus:
					match a.kind:
						0:dmg+=3
						1:b.p=(b.p+a.dir*.48).limit_length(RADIUS)
						2:a.guard=minf(100,a.guard+7)
						3:b.guard=maxf(0,b.guard-12)
						4:b.stun=maxf(.12,b.stun)
						5:a.dash=maxf(0,a.dash-.35)
				if a.revenge>0:
					dmg+=18
					a.revenge=0
				if b.focus:
					if b.parry>0:
						b.revenge=1.4
						b.parry=0
						a.stun=.56
						dmg=0
					else:
						b.guard=maxf(0,b.guard-23)
						dmg=roundi(dmg*(.10 if solo and i==1 and style==2 else .24))
						if b.guard<=0: b.stun=.7
				if solo and i==0 and heavy and art>=0 and dmg>0:
					var scale=art_level+int(affinity)*2
					dmg+=scale+9*int(thunder)
					match art:
						0:a.guard=minf(100,a.guard+20+scale)
						1:a.spin=maxf(1.,a.spin-1.-scale*.08)
						2:dmg+=6+scale
						3:b.guard=maxf(0,b.guard-40-scale)
						4:a.hp=minf(a.maxhp,a.hp+5+scale)
						5:if b.focus:dmg+=20+scale
						6:b.stun=.65+.04*scale
						7:
							dmg+=9
							b.guard=maxf(0,b.guard-28-scale)
						8:b.stun=.45+.03*scale
						9:a.hp=minf(a.maxhp,a.hp+14+scale)
						10:dmg+=24 if b.focus else 10
						11:
							a.hp=minf(a.maxhp,a.hp+8)
							a.guard=minf(100,a.guard+15)
							dmg+=7
					if b.guard<=0:b.stun=maxf(b.stun,.7)
				b.hp=maxf(0,b.hp-dmg)
				b.last=dmg
				b.flash=.31
				b.p=(b.p+a.dir*(.77 if heavy else .14)).limit_length(RADIUS)
		pressed[i]=0
	if fighters[0].hp<=0 and fighters[1].hp<=0: ended=2
	elif fighters[0].hp<=0: ended=1
	elif fighters[1].hp<=0: ended=0
