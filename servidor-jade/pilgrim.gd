extends RefCounted
# Transação de uma única conta. Somente o servidor cria ou altera a ficha.
var path=preload("res://path.gd").new()
var dao=preload("res://cultivation.gd").new()
var jade=preload("res://jade.gd").new()
var journey=preload("res://jornada.gd").new()
var land={"idx":-1}
var level=0
var choice=0
var qi=0
var scene=""
var audio
func play(_sound):pass
func save_progress():pass
func apply_settings():pass
func dress():pass
func change(next):scene=next
func run(p,op="",i=0,now=int(Time.get_unix_time_from_system())):
	audio=self
	path.bind(self)
	if not p.has("life"):
		p.life=path.data
		p.life.soul=dao.birth()
		var soul=p.life.soul
		soul.kind=p.root
		soul.elements=p.elements.duplicate()
		soul.gift=dao.MIX.find(soul.elements) if p.root>=5 else -1
		soul.stats.fill(p.level/9)
		p.life.paths.fill(mini(5,ceili(p.level/18.)))
		p.talent=randi_range(0,9)
		p.since=p.rest if p.rest>0 else now
		p.carry=0.
		p.cycle=[0,0,0,0]
		p.cool=0
		p.heat=50
		p.slot=0
		p.ritual=0
	path.data=p.life
	var d=p.life
	level=p.level/9
	choice=p.weapon
	d.stage=p.level%9
	d.sect=p.sect
	d.coin=p.coin
	d.ore=p.ore
	d.retreat=p.rest
	dao.bind(self)
	dao.reveal()
	jade.bind(self)
	journey.bind(self)
	journey.s.xp=p.dao
	journey.s.karma=p.karma
	qi=p.qi
	var rate=path.retreat_rate()*(1.0 if p.rest else .25)*(1.1 if p.talent==7 else 1.)
	var gain=clampi(now-p.since,0,43200)*rate+p.carry
	p.carry=gain-floor(gain)
	p.since=now
	qi=maxi(qi,mini(path.cap(),qi+int(gain)))
	if p.rest and op!="rest":path.say("Encerre o retiro para agir")
	elif op=="rest":
		if p.rest:
			d.retired+=1
			p.rest=0
		elif qi<path.cap():p.rest=now
		else:path.say("Qi cheio • faça a travessia")
	elif op=="advance":
		if path.peak():path.say("Imortalidade plena")
		elif qi<path.cap():path.say("Encha o dantian")
		elif d.stage==8 and not dao.ready():path.say("Treine os atributos e canais")
		elif dao.remaining()>0:path.say("Recupere-se da tribulação")
		elif d.stage==8 and p.ritual<3:
			if i!=p.get("mark",0):
				p.ritual=0
				dao.s.hurt=now+45
				path.say("Tribulação falhou • descanse 45 s")
			else:
				p.ritual+=1
				p.mark=randi_range(0,2)
				if p.ritual==3:
					dao.finish()
					p.ritual=0
		else:dao.finish()
	elif op=="meditate" and now>=p.cool:
		p.cool=now+3
		path.add_qi(ceili(4.5*path.speed()))
		dao.experience(1)
	elif op=="gather" and now>=p.cool:
		p.cool=now+8
		d.herb+=2
		d.ore+=1
		d.collected+=2
		dao.gather()
		jade.gather()
	elif op=="train" and i<4 and now>=p.cool:
		p.cool=now+2
		dao.practice=i
		dao.cycles=p.cycle[i]
		dao.train()
		p.cycle[i]=dao.cycles
		d.forms+=1
	elif op in ["daily","brew","elixir","buy","sell","donate","book","quest","insight","path0","path1","path2","style"]:path.activity(op)
	elif op=="travel" and i<6:
		if level>=[0,0,1,3,4,5][i]:
			d.map=i
			d.visited=maxi(i,d.visited)
		else:path.say("Reino insuficiente")
	elif op=="art" and i<12:
		dao.selected=i
		dao.receive("art")
	elif op=="manual" and i<6:dao.receive("manual/"+str(i))
	elif op in ["blood","purify","legacy","rebuild"]:dao.receive(op)
	elif (op in ["forge","up"] and i<10) or (op=="focus" and i<13) or op=="help":
		journey.pick=i
		journey.act(op)
	elif (op in ["gift","mentor"] and i<6) or (op in ["catch","feed"] and i<12) or (op in ["jbrew","use"] and i<3) or (op=="equip" and i<60) or op in ["trade","mission","promote","pot","hot","cold","slot","black"]:
		jade.pick=i
		jade.heat=p.heat
		jade.slot=p.slot
		jade.act("brew" if op=="jbrew" else op)
		p.heat=jade.heat
		p.slot=jade.slot
	elif op=="look" and i<6:d.look[i]=(d.look[i]+1)%[2,3,6,6,4,3][i]
	elif op!="" and now<p.cool:path.say("Aguarde %d s"%(p.cool-now))
	p.level=level*9+d.stage
	p.qi=qi
	p.cap=path.cap()
	p.coin=d.coin
	p.ore=d.ore
	p.karma=journey.s.karma
	p.need=dao.demand()
	p.life.retreat=p.rest
	audio=null
	for part in [dao,path,jade,journey]:part.g=null
	return path.toast

var sim=preload("res://dojo.gd").new()
var beast=false
var opponent=""
func battle(p,kind,index):
	audio=self
	for part in [path,dao,jade,journey]:part.g=self
	opponent=kind
	beast=kind=="boss"
	var wave=p.get("wave",1)
	sim.start(choice,index if kind!="guardian" else wave%6,true,wave,level,0)
	sim.beast=beast
	sim.strength=path.force()+p.forge+int(p.talent==0 and choice==0)*3
	sim.art=dao.s.art
	sim.art_level=dao.lv(sim.art)
	sim.thunder=dao.has(1)
	sim.affinity=sim.art in dao.s.elements
	sim.style=path.data.style
	sim.fighters[0].maxhp+=path.heal()+int(p.talent==3)*15
	if kind=="npc":jade.pending=index
	if beast:
		journey.pick=index
		journey.pending=true
	jade.prepare()
	journey.prepare()
	sim.countdown=1.5
func finish_battle(p,won):
	if won:
		jade.reward()
		journey.win()
		p.wins+=1
		p.coin+=12 if beast else 3+p.get("wave",1)
		if beast:p.boss+=1
		elif opponent=="guardian":p.wave=p.get("wave",1)%9+1
		path.data.mastery[choice]+=2
		if p.sect:path.data.merit+=5
		p.ore=path.data.ore
		p.karma=journey.s.karma
		p.dao=journey.s.xp
		p.life=path.data
		p.life.coin=p.coin
	audio=null
	for part in [path,dao,jade,journey]:part.g=null
