extends RefCounted
const X=preload("res://expedition.gd")
const WEAPONS=["Jian","Lança","Punhos","Dao","Cajado","Adagas","Arco","Espadão","Leque","Correntes","Guqin","Espadas voadoras"]
const FORM=["Corte duplo","Estocada","Rajada","Ruptura","Pulso","Emboscada","Chuva de flechas","Terremoto","Vendaval","Arrasto","Acorde celestial","Constelação"]
const POWER=[14,17,10,21,16,11,13,27,12,16,18,15]
const RANGE=[2.25,2.85,1.95,2.35,2.55,2.05,7.,2.7,3.7,4.2,5.4,6.2]
const DELAY=[.39,.5,.26,.56,.46,.29,.57,.76,.37,.51,.64,.53]
const SCHOOLS=["da Maré","do Vento","das Brasas","da Montanha","do Bosque","do Aço","da Geada","do Trovão","da Aurora","do Vazio"]
const TINT=["59dbff","83ffcd","ff844c","fcbd60","a8ed65","dae7ff","98faff","cc9aff","ffed99","ef7fcf"]
const SIGNS=["Lança","Égide","Passo","Bênção","Lobo","Pacto","Juízo","Domínio","Martelo","Garra"]
const TYPE=["Ofensiva","Defesa","Movimento","Suporte","Invocação","Proibida","Definitiva","Domínio","Ofensiva","Ofensiva"]
const DESC=["Dispara contra o alvo e pode repelir uma técnica.","Ergue uma barreira e prepara um revide.","Avança até o alvo com evasão breve.","Restaura vida sua e de aliados próximos.","Um lobo ataca junto nos próximos três acertos.","Sacrifica 12 de vida por dano elevado.","Golpe máximo que lança o inimigo ao ar.","Por 7 s, amplifica golpes e reduz dano recebido.","Abala a postura e rompe a guarda.","Puxa o alvo para perto e interrompe a guarda."]
const EXTRA=["+8 energia","+1,5 m de alcance","+8 dano","+22 de postura","+6 vida","Perfura guarda","Imobiliza por 0,65 s","Acelera esquiva","Proteção por 2 s","+15 de dano sob 40% de vida"]
const COST=[16,18,15,28,26,12,55,42,22,19]
const CD=[2.,5.,3.,9.,8.,5.,14.,16.,4.,4.]
const REACH=[7.,0.,6.,0.,0.,4.,5.,0.,3.,5.]
const HIT=[27,0,14,0,0,50,70,0,26,18]
const LABEL={"rise":"Projeção","sweep":"Varredura","pursuit":"Investida","aerial":"Golpe aéreo","shatter":"Postura quebrada","counter":"Contra-ataque","break":"Ruptura","clash":"Choque de técnicas","execute":"Execução","block":"Bloqueio","finish":"Finalização","art":"Técnica"}
static func init(p):
	if not p.has("martial"):p.martial={"weapon":p.weapon,"slots":[0,1,2,3],"mastery":[0,0,0,0,0,0,0,0,0,0,0,0]}
static func weapon(p):
	return int(p.martial.weapon) if p.has("martial") else int(p.weapon)
static func title(id):
	return SIGNS[id%10]+" "+SCHOOLS[int(id)/10]
static func unlocked(p,id):
	return int(p.level)/9>=int(id)/10 or int(id) in p.get("guild",{}).get("arts",[])
static func equip(p,op,id,slot):
	if op=="arm" and id>=0 and id<12:
		p.martial.weapon=id
		return true
	if op!="bind" or id<0 or id>=100 or slot<0 or slot>=4 or not unlocked(p,id):return false
	var old=p.martial.slots.find(id)
	if old>=0:p.martial.slots[old]=p.martial.slots[slot]
	p.martial.slots[slot]=id
	return true
static func energy(c,now):
	return minf(100.,c.get("force_left",100.)+maxf(0.,now-c.get("spent",now))*5.)
static func ready(c,id,now):
	return maxf(0.,c.get("recover",{}).get(id,0.)-now)
static func frame(c,a,now):
	var cds=[]
	for id in c.hero.martial.slots:cds.append(ready(c,id,now))
	return [energy(c,now),cds,a.get("posture",0),maxf(0.,a.get("broken",0.)-now),maxf(0.,a.get("air",0.)-now),maxf(0.,c.get("domain",0.)-now),c.get("pack",0),maxf(0.,c.get("ward",0.)-now),c.get("art_id",-1),c.get("target",-1)>=0]
static func move_target(c,a,delta):
	a.pos=X.slide(c.zone,c.site,a.pos,a.pos+delta)
static func cast(c,a,clients,slot,now):
	if slot<0 or slot>=4 or c.get("dash",0.)>0:return 0
	var id=c.hero.martial.slots[slot]
	var k=id%10
	var school=id/10
	var pool=energy(c,now)
	if not unlocked(c.hero,id) or pool<COST[k] or ready(c,id,now)>0:return 0
	var pos=Vector2(c.x,c.y)
	var dir=pos.direction_to(a.pos)
	var dist=pos.distance_to(a.pos)
	if HIT[k] and dist>REACH[k]+(1.5 if school==1 else 0.):return 0
	if k==5 and c.get("health",100)<=12:return 0
	if k==2:
		var step=X.slide(c.zone,c.site,pos,pos+dir*maxf(0.,dist-1.))
		if step.distance_to(a.pos)>1.4:return 0
		c.x=step.x
		c.y=step.y
		c.immune=now+.31
	if not c.has("recover"):c.recover={}
	c.recover[id]=now+CD[k]
	c.force_left=pool-COST[k]+(8 if school==0 else 0)
	if id in c.hero.get("guild",{}).get("arts",[]):c.force_left+=4
	c.spent=now
	c.art_id=id
	c.combo=0
	c.charge=-1.
	c.anim_until=now+.46
	c.style="art"
	c.strike=now+.48
	c.effect="art"
	var hit=HIT[k]
	match k:
		1:
			c.ward=now+3.
			c.guard_until=now+.75
		3:
			for b in clients.values():
				if not b.inside or b.play or b.zone!=c.zone or b.site!=c.site or b.get("health",100)<=0:continue
				if b.id==c.id or (c.team and c.team==b.team and pos.distance_to(Vector2(b.x,b.y))<=5):
					b.health=mini(100,b.get("health",100)+24+school)
		4:c.pack=3
		5:c.health=c.get("health",100)-12
		6:a.air=now+.72
		7:c.domain=now+7.
		8:a.posture=a.get("posture",0)+46
		9:move_target(c,a,-dir*maxf(0.,dist-1.25))
	if school==4:c.health=mini(100,c.get("health",100)+6)
	if school==7:c.cooldown=0.
	if school==8:c.ward=maxf(c.get("ward",0.),now+2.)
	if not hit:
		# The non-damaging forms enhance the caster, never tag a remote enemy.
		if school==1:c.immune=now+.45
		if school==2:c.fury=now+5.
		if school==3:c.ward=now+4.
		if school==5:c.riposte=now+1.6
		if school==6:c.immune=now+.65
		if school==9:c.force_left+=10
		return 0
	if school==2:hit+=8
	if school==3:a.posture=a.get("posture",0)+22
	if school==6:a.stun=maxf(a.stun,now+.65)
	if school==9 and a.hp<a.max*.4:hit+=15
	if k in [0,5,6,8] and a.counter>now and a.counter-now<=.55:
		c.effect="clash"
		hit+=24
		a.counter=now+2.2
		a.stun=now+.8
		a.guard=0.
	elif k in [6,8,9] or school==5:a.guard=0.
	elif a.guard>now:c.effect="block"
	return hit
static func resolve(c,a,op,now,damage):
	var w=weapon(c.hero)
	var dir=Vector2(c.x,c.y).direction_to(a.pos)
	var blocked=c.effect=="block"
	if op=="strike" and not blocked:
		var stick=c.get("walk",Vector2.ZERO)
		if c.get("alt",0.)>.14:
			c.effect="aerial"
			damage+=12 if a.get("air",0.)>now else 6
			a.air=0.
		elif c.combo==5:
			if w==6:damage+=14
			if w==7:a.stun=now+.85
			if w==8:c.guard_until=now+.5
			if w==9:move_target(c,a,-dir*maxf(0.,Vector2(c.x,c.y).distance_to(a.pos)-1.))
			if w==10:c.force_left=minf(100.,energy(c,now)+20.);c.spent=now
			if w==11:damage+=18
		elif c.effect=="strike" and stick.length()>.35:
			if stick.dot(dir)<-.32:
				c.effect="rise"
				a.air=now+.72
				a.stun=maxf(a.stun,now+.6)
			elif absf(stick.cross(dir))>.45:
				c.effect="sweep"
				a.posture=a.get("posture",0)+12
			else:
				c.effect="pursuit"
				damage+=4
	if c.get("pack",0)>0 and op!="art":
		damage+=12
		c.pack-=1
	if c.get("domain",0.)>now:damage=roundi(damage*1.35)
	if c.get("fury",0.)>now:damage+=8
	if a.get("broken",0.)>now:damage=roundi(damage*1.3)
	else:
		a.posture=a.get("posture",0)+(38 if op=="release" else 23 if c.combo==5 else 12)
		if a.posture>=100:
			a.posture=0
			a.broken=now+2.2
			a.guard=0.
			a.stun=a.broken
			a.counter=maxf(a.counter,a.broken+.55)
			if c.effect!="clash":c.effect="shatter"
	if op=="release" and not blocked:
		move_target(c,a,dir*.55)
		if a.hp<=a.max*.2:
			c.effect="execute"
			damage=a.hp
	c.style=c.effect
	return damage+mini(5,c.hero.martial.mastery[w]/10)
